defmodule Backend.LobbyTracker do
  @moduledoc """
  Tracks active players in each lobby for real-time querying.
  Implemented as a GenServer to ensure the ETS table is properly managed.
  """

  require Logger
  use GenServer

  @sync_timeout 5_000

  def start_link(_opts) do
    GenServer.start_link(__MODULE__, :ok, name: __MODULE__)
  end

  @impl true
  def init(:ok) do
    # Create the ETS table in the GenServer process
    :ets.new(:lobby_players, [:set, :public, :named_table, {:write_concurrency, true}])
    :net_kernel.monitor_nodes(true)
    sync_from_cluster()
    {:ok, :no_state}
  end

  @impl true
  def handle_info({:nodeup, _node}, state) do
    sync_from_cluster()
    {:noreply, state}
  end

  @impl true
  def handle_info({:nodedown, _node}, state) do
    {:noreply, state}
  end

  def add_player(room_id, socket_id, username) do
    add_player_local(room_id, socket_id, username)
    replicate_to_cluster(:add_player_local, [room_id, socket_id, username])
  end

  def add_player_local(room_id, socket_id, username) do
    try do
      key = {room_id, socket_id}
      :ets.insert(:lobby_players, {key, username})
    rescue
      ArgumentError ->
        # Table was lost, log error but don't crash
        Logger.error("Failed to add player: lobby_players table not found")
        :error
    end
  end

  def remove_player(room_id, socket_id) do
    remove_player_local(room_id, socket_id)
    replicate_to_cluster(:remove_player_local, [room_id, socket_id])
  end

  def remove_player_local(room_id, socket_id) do
    # Safe removal - gracefully handle missing table
    try do
      if :ets.whereis(:lobby_players) != :undefined do
        key = {room_id, socket_id}
        :ets.delete(:lobby_players, key)
      end
    rescue
      ArgumentError ->
        # Table was destroyed or doesn't exist, silently ignore
        :ok
    end
  end

  def get_all_players_raw do
    try do
      :ets.tab2list(:lobby_players)
    rescue
      ArgumentError ->
        []
    end
  end

  def get_players(room_id) do
    try do
      :ets.match_object(:lobby_players, {{room_id, :_}, :_})
      |> Enum.map(fn {{_room, socket_id}, username} ->
        %{"id" => socket_id, "username" => username}
      end)
    rescue
      ArgumentError ->
        # Table doesn't exist, return empty list
        []
    end
  end

  def get_all_lobbies do
    try do
      # Get all unique room IDs
      room_ids =
        :ets.match(:lobby_players, {{:"$1", :_}, :_})
        |> List.flatten()
        |> Enum.uniq()

      # Build lobby list with players
      Enum.map(room_ids, fn room_id ->
        %{
          id: room_id,
          players: get_players(room_id)
        }
      end)
    rescue
      ArgumentError ->
        # Table doesn't exist, return empty list
        []
    end
  end

  @doc """
  Find all socket_ids for a given username in a specific room.
  Returns list of socket_ids.
  """
  def find_player_sockets_by_username(room_id, username) do
    try do
      :ets.match_object(:lobby_players, {{room_id, :_}, :_})
      |> Enum.filter(fn {_key, stored_username} -> stored_username == username end)
      |> Enum.map(fn {{_room, socket_id}, _username} -> socket_id end)
    rescue
      ArgumentError ->
        []
    end
  end

  @doc """
  Remove all players with a given username from a specific room.
  Returns list of removed socket_ids.
  """
  def remove_player_by_username(room_id, username) do
    socket_ids = find_player_sockets_by_username(room_id, username)

    Enum.each(socket_ids, fn socket_id ->
      remove_player(room_id, socket_id)
    end)

    socket_ids
  end

  @doc """
  Remove all players with a given username from a specific room (local only).
  """
  def remove_player_by_username_local(room_id, username) do
    socket_ids = find_player_sockets_by_username(room_id, username)

    Enum.each(socket_ids, fn socket_id ->
      remove_player_local(room_id, socket_id)
    end)

    socket_ids
  end

  defp replicate_to_cluster(fun, args) do
    nodes = Node.list()

    if nodes != [] do
      :rpc.multicall(nodes, __MODULE__, fun, args, @sync_timeout)
    end

    :ok
  end

  defp sync_from_cluster do
    nodes = Node.list()

    Enum.each(nodes, fn node ->
      case :rpc.call(node, __MODULE__, :get_all_players_raw, [], @sync_timeout) do
        players when is_list(players) ->
          Enum.each(players, fn {{room_id, socket_id}, username} ->
            add_player_local(room_id, socket_id, username)
          end)

        _ ->
          :ok
      end
    end)
  end
end
