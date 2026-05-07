defmodule Game.Server do
  @moduledoc """
  GenServer for managing a single game instance.
  There is one Game.Server per game_id.

  This server:
  - Owns the authoritative game state
  - Runs the game loop/tick
  - Broadcasts state to all connected players
  - Processes commands from player channels
  """

  use GenServer
  require Logger

  @tick_interval 100  # milliseconds

  # Client API

  def start_link(opts) do
    game_id = opts[:game_id]
    GenServer.start_link(__MODULE__, opts, name: via_tuple(game_id))
  end

  def get_or_create(game_id) do
    Backend.GameTracker.start_game_server(game_id)
  end

  def get_state(game_id) do
    GenServer.call(via_tuple(game_id), :get_state)
  rescue
    _ -> nil
  end

  @doc "Attach a socket session to a player"
  def attach_session(game_id, username, session_token, pid) do
    GenServer.cast(via_tuple(game_id), {:attach_session, username, session_token, pid})
  end

  @doc "Legacy player join helper"
  def join_player(game_id, username, pid) do
    attach_session(game_id, username, username, pid)
  end

  @doc "Player leaves the game"
  def leave_player(game_id, session_token) do
    GenServer.cast(via_tuple(game_id), {:leave_player, session_token})
  end

  @doc "Player sends input action"
  def player_action(game_id, session_token, tilt_action, move_action, power_action) do
    GenServer.cast(via_tuple(game_id), {:player_action, session_token, tilt_action, move_action, power_action})
  end

  @doc "Player shoots"
  def player_shoot(game_id, session_token) do
    GenServer.cast(via_tuple(game_id), {:player_shoot, session_token})
  end

  # Server Callbacks

  @impl true
  def init(opts) do
    game_id = opts[:game_id]

    state = %{
      game_id: game_id,
      game: Backend.GameTracker.get_or_create_game(game_id),
      connected_players: %{},  # session_token => {pid, monitor_ref}
      pending_actions: %{}     # session_token => {tilt, move, power, shoot}
    }

    # Schedule first tick
    schedule_tick()

    Logger.info("Game.Server started for game_id: #{game_id}")
    {:ok, state}
  end

  @impl true
  def handle_call(:get_state, _from, state) do
    game_state = Game.Game.get_game_state(state.game)
    {:reply, game_state, state}
  end

  @impl true
  def handle_cast({:attach_session, username, session_token, pid}, state) do
    monitor_ref = Process.monitor(pid)
    connected_players =
      case Map.get(state.connected_players, session_token) do
        {existing_pid, existing_monitor_ref} when existing_pid != pid ->
          Process.demonitor(existing_monitor_ref, [:flush])
          Map.put(state.connected_players, session_token, {pid, monitor_ref})

        _ ->
          Map.put(state.connected_players, session_token, {pid, monitor_ref})
      end

    # Always start from the latest tracker snapshot to avoid clobbering
    # other players when this process state is stale during reconnects.
    latest_game = Backend.GameTracker.get_game(state.game_id) || state.game

    {game, player_id} = Game.Game.attach_session(latest_game, username, session_token)

    Backend.GameTracker.update_game(state.game_id, game)

    Logger.info("Session #{session_token} attached to player #{player_id} in game #{state.game_id}")

    {:noreply, %{state | game: game, connected_players: connected_players}}
  end

  @impl true
  def handle_cast({:leave_player, session_token}, state) do
    {_, connected_players} =
      case Map.pop(state.connected_players, session_token) do
        {nil, connected_players} -> {nil, connected_players}
        {{_pid, monitor_ref}, connected_players} ->
          Process.demonitor(monitor_ref, [:flush])
          {nil, connected_players}
      end

    # Don't remove the player from the game - just disconnect the session.
    # When they rejoin, attach_session will find them by session_token and resume.
    Logger.info("Session #{session_token} left game #{state.game_id} (player kept in game for rejoin)")

    {:noreply, %{state | connected_players: connected_players}}
  end

  @impl true
  def handle_cast({:player_action, session_token, tilt_action, move_action, power_action}, state) do
    pending = Map.put(state.pending_actions, session_token, {tilt_action, move_action, power_action, 0})
    {:noreply, %{state | pending_actions: pending}}
  end

  @impl true
  def handle_cast({:player_shoot, session_token}, state) do
    pending = state.pending_actions
    case Map.get(pending, session_token) do
      {tilt, move, power, _} ->
        pending = Map.put(pending, session_token, {tilt, move, power, 1})
        {:noreply, %{state | pending_actions: pending}}
      nil ->
        pending = Map.put(pending, session_token, {0, 0, 0, 1})
        {:noreply, %{state | pending_actions: pending}}
    end
  end

  @impl true
  def handle_info(:tick, state) do
    # Process all pending actions
    updated_game =
      Enum.reduce(state.pending_actions, state.game, fn {session_token, {tilt, move, power, shoot}}, acc_game ->
        Game.Game.player_take_action(acc_game, session_token, tilt, move, power, shoot)
      end)
      |> Game.Game.tick_all_players()
      |> Game.Game.tick_all_player_timeouts()
      |> Game.Game.tick_bullets()

    # Update and broadcast the new state
    Backend.GameTracker.update_game(state.game_id, updated_game)

    game_state = Game.Game.get_game_state(updated_game)
    broadcast_state(state.game_id, state.connected_players, game_state)

    # Check if any player has reached 10 points
    winner = Enum.find(updated_game.players, fn player -> player.points >= 300 end)

    if winner do
      # Game over - update game state with winner info and don't schedule next tick
      winner_summary = %{id: winner.id, username: winner.username}
      final_game = %{updated_game | game_over: true, winner: winner_summary}
      Backend.GameTracker.update_game(state.game_id, final_game)
      Backend.GameTracker.mark_game_over(state.game_id, winner_summary)

      final_game_state = Game.Game.get_game_state(final_game)
      broadcast_state(state.game_id, state.connected_players, final_game_state)
      Logger.info("Game #{state.game_id} ended - winner: #{winner.username} with #{winner.points} points")
      {:noreply, %{state | game: final_game, pending_actions: %{}}}
    else
      # Schedule next tick
      schedule_tick()
      {:noreply, %{state | game: updated_game, pending_actions: %{}}}
    end
  end

  @impl true
  def handle_info({:DOWN, _ref, :process, pid, _reason}, state) do
    # Find which player disconnected and only detach the connection.
    # The player remains in-game so page refresh can resume from the same state.
    {session_token, _} = Enum.find(state.connected_players, {nil, nil}, fn {_, {p, _}} -> p == pid end)

    if session_token do
      connected_players = Map.delete(state.connected_players, session_token)

      Logger.info("Session #{session_token} disconnected from game #{state.game_id}")
      {:noreply, %{state | connected_players: connected_players}}
    else
      {:noreply, state}
    end
  end

  # Private Helpers

  defp via_tuple(game_id) do
    {:global, {:game_server, game_id}}
  end

  defp schedule_tick() do
    Process.send_after(self(), :tick, @tick_interval)
  end

  defp broadcast_state(_game_id, connected_players, game_state) do
    Enum.each(connected_players, fn {_session_token, {pid, _}} ->
      send(pid, {:game_state_update, game_state})
    end)
  end
end
