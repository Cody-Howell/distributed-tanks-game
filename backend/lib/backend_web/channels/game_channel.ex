defmodule BackendWeb.GameChannel do
  use Phoenix.Channel
  require Logger

  @impl true
  def join("game:" <> game_id, payload, socket) do
    Logger.info("Player joining game: #{game_id}")
    username = payload["username"]
    session_token = payload["session_token"]

    # Start or get the game server
    case Game.Server.get_or_create(game_id) do
      {:ok, game_server_pid} ->
        if is_binary(username) and is_binary(session_token) do
          # Notify the game server that this player's session attached
          Game.Server.attach_session(game_id, username, session_token, self())
        end

        socket =
          socket
          |> assign(:game_id, game_id)
          |> assign(:username, username)
          |> assign(:session_token, session_token)
          |> assign(:is_player, not is_nil(username))
          |> assign(:game_server, game_server_pid)

        {
          :ok,
          socket
        }

      {:error, reason} ->
        Logger.error("Failed to start game server for #{game_id}: #{inspect(reason)}")
        {:error, reason}
    end
  end

  @impl true
  def terminate(reason, socket) do
    game_id = socket.assigns[:game_id]
    session_token = socket.assigns[:session_token]

    if game_id && session_token do
      Logger.info("Session #{session_token} disconnected from game #{game_id}: #{inspect(reason)}")
    end

    :ok
  end

  @impl true
  def handle_in("leave_game", _payload, socket) do
    game_id = socket.assigns.game_id
    session_token = socket.assigns.session_token

    if session_token do
      Game.Server.leave_player(game_id, session_token)
    end

    {:reply, :ok, socket}
  end

  @impl true
  def handle_in("request_floor", _payload, socket) do
    game_id = socket.assigns.game_id

    # Get the current game state from the server
    game_state = Game.Server.get_state(game_id)

    if game_state do
      response = %{
        "floor" => Enum.map(game_state.floor.points, fn point -> %{"x" => point.x, "y" => point.y} end),
        "players" => game_state.players,
        "bullets" => game_state.bullets,
        "game_over" => Map.get(game_state, :game_over),
        "winner" => Map.get(game_state, :winner)
      }

      {:reply, {:ok, response}, socket}
    else
      {:reply, {:error, "Game not found"}, socket}
    end
  end

  @impl true
  def handle_in("player_move", %{"move_action" => move_action, "tilt_action" => tilt_action, "power_action" => power_action}, socket) do
    game_id = socket.assigns.game_id
    session_token = socket.assigns.session_token

    if session_token do
      # Send the action to the game server
      Game.Server.player_action(game_id, session_token, tilt_action, move_action, power_action)
    end

    {:noreply, socket}
  end

  @impl true
  def handle_in("player_shoot", _payload, socket) do
    game_id = socket.assigns.game_id
    session_token = socket.assigns.session_token

    if session_token do
      # Send shoot action to the game server
      Game.Server.player_shoot(game_id, session_token)
    end

    {:noreply, socket}
  end

  @impl true
  def handle_in(event, payload, socket) do
    Logger.warn("Unhandled event: #{event}, payload: #{inspect(payload)}")
    {:noreply, socket}
  end

  @impl true
  def handle_info({:game_state_update, game_state}, socket) do
    # Broadcast the updated game state to the client
    push(socket, "game_state_update", %{
      "floor" => Enum.map(game_state.floor.points, fn point -> %{"x" => point.x, "y" => point.y} end),
      "players" => game_state.players,
      "bullets" => game_state.bullets,
      "game_over" => Map.get(game_state, :game_over),
      "winner" => Map.get(game_state, :winner)
    })

    {:noreply, socket}
  end
end
