defmodule BackendWeb.UserSocket do
  use Phoenix.Socket

  channel "room:*", BackendWeb.RoomChannel
  channel "game:*", BackendWeb.GameChannel
  channel "lobbies:all", BackendWeb.LobbiesChannel
  channel "admin:status", BackendWeb.AdminChannel

  @impl true
  def connect(params, socket) do
    session_token = params["session_token"] || params["userId"] || "anonymous"
    {:ok, assign(socket, :session_token, session_token)}
  end

  @impl true
  def id(socket), do: "user:#{socket.assigns.session_token}"
end

defmodule BackendWeb.RoomChannel do
  use Phoenix.Channel
  require Logger

  @countdown_seconds 3
  @countdown_interval_ms 1_000

  @impl true
  def join("room:" <> room_id, payload, socket) do
    username = payload["username"]

    if is_binary(username) and String.trim(username) != "" do
      member_id = "#{socket.id}:#{System.unique_integer([:positive, :monotonic])}"
      send(self(), {:after_join, room_id, member_id, username})

      {:ok,
       socket
       |> assign(:username, username)
       |> assign(:room_id, room_id)
       |> assign(:member_id, member_id)}
    else
      {:error, %{reason: "username required"}}
    end
  end

  @impl true
  def handle_info({:after_join, room_id, member_id, username}, socket) do
    # Check for duplicate username and remove old connections
    old_member_ids = Backend.LobbyTracker.find_player_sockets_by_username(room_id, username)

    if old_member_ids != [] do
      Logger.info("Duplicate login detected for username '#{username}' in room '#{room_id}'. Removing old connections: #{inspect(old_member_ids)}")

      # Remove old players from tracker
      Enum.each(old_member_ids, fn old_member_id ->
        Backend.LobbyTracker.remove_player(room_id, old_member_id)
      end)

      # Notify all clients in the room about the duplicate login
      # Using broadcast_from! to include all clients including new ones
      broadcast_from!(socket, "duplicate_login", %{
        "username" => username,
        "old_member_ids" => old_member_ids
      })
    end

    # Add the new player to tracker
    Backend.LobbyTracker.add_player(room_id, member_id, username)

    # Broadcast complete player list to ALL players in this room
    players = Backend.LobbyTracker.get_players(room_id)
    broadcast(socket, "players_updated", %{"players" => players})

    # Broadcast updated lobbies to all connected clients
    lobbies = Backend.LobbyTracker.get_all_lobbies()
    BackendWeb.Endpoint.broadcast("lobbies:all", "lobbies_updated", %{"lobbies" => lobbies})
    {:noreply, socket}
  end

  @impl true
  def handle_info({:duplicate_login, old_member_ids}, socket) do
    # If this is an old connection that's being replaced, gracefully close it
    member_id = socket.assigns[:member_id]

    if Enum.member?(old_member_ids, member_id) do
      Logger.info("Old connection #{member_id} detected duplicate login, closing socket")
      # Push the duplicate_login message to the client so it knows to close
      push(socket, "duplicate_login", %{
        "username" => socket.assigns[:username],
        "old_member_ids" => old_member_ids
      })
      # Close this channel
      {:stop, :shutdown, socket}
    else
      {:noreply, socket}
    end
  end

  @impl true
  def handle_info({:countdown_tick, game_id, second}, socket) do
    broadcast!(socket, "game_countdown", %{
      "game_id" => game_id,
      "seconds_remaining" => second
    })

    {:noreply, socket}
  end

  @impl true
  def handle_info({:countdown_complete, game_id}, socket) do
    broadcast!(socket, "game_started", %{"game_id" => game_id})
    {:noreply, socket}
  end

  @impl true
  def handle_in("duplicate_login_ack", %{"old_member_ids" => old_member_ids}, socket) do
    # If this socket's member_id is in the list, disconnect it
    member_id = socket.assigns[:member_id]

    if Enum.member?(old_member_ids, member_id) do
      Logger.info("Disconnecting old connection for member_id: #{member_id}")
      {:stop, :shutdown, socket}
    else
      {:noreply, socket}
    end
  end

  @impl true
  def handle_in("new_message", %{"body" => body, "username" => username}, socket) do
    broadcast(socket, "new_message", %{"body" => body, "username" => username})
    {:noreply, socket}
  end

  @impl true
  def handle_in("game_state", %{"state" => game_state}, socket) do
    broadcast!(socket, "game_state_updated", %{"state" => game_state})
    {:noreply, socket}
  end

  @impl true
  def handle_in("start_game", %{"game_id" => game_id}, socket) do
    with {:ok, _game} <- Backend.GameTracker.create_game(game_id),
         {:ok, _pid} <- Backend.GameTracker.start_game_server(game_id) do
      Enum.each(@countdown_seconds..1//-1, fn second ->
        delay_ms = (@countdown_seconds - second) * @countdown_interval_ms
        Process.send_after(self(), {:countdown_tick, game_id, second}, delay_ms)
      end)

      Process.send_after(
        self(),
        {:countdown_complete, game_id},
        @countdown_seconds * @countdown_interval_ms
      )

      {:reply, :ok, socket}
    else
      {:error, reason} ->
        {:reply, {:error, %{reason: inspect(reason)}}, socket}
    end
  end

  @impl true
  def terminate(_reason, socket) do
    # Remove player from tracker when they disconnect
    room_id = socket.assigns[:room_id]
    member_id = socket.assigns[:member_id]

    if room_id do
      if member_id do
        Backend.LobbyTracker.remove_player(room_id, member_id)
      end

      # Broadcast updated player list after removal
      players = Backend.LobbyTracker.get_players(room_id)
      broadcast!(socket, "players_updated", %{"players" => players})
      # Broadcast updated lobbies to all connected clients
      lobbies = Backend.LobbyTracker.get_all_lobbies()
      BackendWeb.Endpoint.broadcast("lobbies:all", "lobbies_updated", %{"lobbies" => lobbies})
    end
    :ok
  end

end
