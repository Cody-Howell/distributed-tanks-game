defmodule Backend.GameTracker do
  @moduledoc """
  Tracks active games and supervises their servers.
  - Uses DynamicSupervisor to start Game.Server instances
  - Uses Registry to look up game servers by game_id
  - Maintains ETS tables for game state (for compatibility)
  """

  require Logger
  use GenServer

  @sync_timeout 5_000
  @games_topic "games:list"

  def start_link(_opts) do
    GenServer.start_link(__MODULE__, :ok, name: __MODULE__)
  end

  @impl true
  def init(:ok) do
    # Create the ETS table in the GenServer process for game state
    :ets.new(:game_states, [:set, :public, :named_table, {:write_concurrency, true}])

    :net_kernel.monitor_nodes(true)
    sync_from_cluster()

    Logger.info("Backend.GameTracker initialized")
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

  @doc """
  Create a game entry if it does not exist, then return the current game.
  """
  def create_game(game_id) do
    case get_game(game_id) do
      nil ->
        floor = Game.Floor.new(60, 1200)
        game = Game.Game.new(floor, [], [])
        store_game(game_id, game)
        broadcast_games_updated()
        {:ok, game}

      game ->
        {:ok, game}
    end
  end

  @doc """
  Start a new game server for a game_id.
  If one already exists, returns its pid.
  """
  def start_game_server(game_id) do
    case :global.whereis_name({:game_server, game_id}) do
      pid when is_pid(pid) ->
        {:ok, pid}

      :undefined ->
        _ = create_game(game_id)

        case DynamicSupervisor.start_child(
          Game.ServerSupervisor,
          {Game.Server, [game_id: game_id]}
        ) do
          {:ok, pid} ->
            Logger.info("Started Game.Server for game_id: #{game_id}")
            {:ok, pid}

          {:error, {:already_started, pid}} ->
            {:ok, pid}

          {:error, reason} ->
            Logger.error("Failed to start Game.Server for game_id: #{game_id}, reason: #{inspect(reason)}")
            {:error, reason}
        end
    end
  end

  @doc """
  Get or create a game for a game_id.
  If the game doesn't exist, a new one is created with a generated floor.
  """
  def get_or_create_game(game_id) do
    {:ok, game} = create_game(game_id)
    game
  end

  @doc """
  Get the game state for a specific game.
  Returns nil if the game doesn't exist.
  """
  def get_game(game_id) do
    try do
      case :ets.lookup(:game_states, game_id) do
        [{^game_id, game}] -> game
        [] -> nil
      end
    rescue
      ArgumentError ->
        Logger.error("Failed to get game: game_states table not found")
        nil
    end
  end

  def get_all_games_with_state do
    try do
      :ets.tab2list(:game_states)
    rescue
      ArgumentError ->
        []
    end
  end

  @doc """
  Store a game state.
  """
  def store_game(game_id, game) do
    store_game_local(game_id, game)
    replicate_to_cluster(:store_game_local, [game_id, game])
  end

  @doc """
  Update a game state.
  """
  def update_game(game_id, game) do
    store_game(game_id, game)
  end

  @doc """
  Remove a game when it ends.
  """
  def remove_game(game_id) do
    _ = stop_game_server(game_id)
    remove_game_local(game_id)
    replicate_to_cluster(:remove_game_local, [game_id])
    broadcast_games_updated()
  end

  @doc """
  Mark game as ended and publish an updated game list.
  """
  def mark_game_over(game_id, winner) do
    case get_game(game_id) do
      nil ->
        :error

      game ->
        ended_game = %{game | game_over: true, winner: winner}
        store_game(game_id, ended_game)
        broadcast_games_updated()
        :ok
    end
  end

  @doc """
  Get all active games.
  """
  def get_all_games do
    get_all_games_with_state()
    |> Enum.map(fn {game_id, _game} -> game_id end)
  end

  @doc """
  Return a UI-friendly list of tracked games.
  """
  def list_games do
    get_all_games_with_state()
    |> Enum.map(fn {game_id, game} ->
      %{
        id: game_id,
        status: if(game.game_over, do: "ended", else: "running"),
        players: length(game.players),
        winner: game.winner
      }
    end)
    |> Enum.sort_by(& &1.id)
  end

  @doc """
  Stop a running game server process for game_id.
  """
  def stop_game_server(game_id) do
    case :global.whereis_name({:game_server, game_id}) do
      pid when is_pid(pid) ->
        DynamicSupervisor.terminate_child(Game.ServerSupervisor, pid)

      :undefined ->
        :ok
    end
  end

  def store_game_local(game_id, game) do
    try do
      :ets.insert(:game_states, {game_id, game})
      :ok
    rescue
      ArgumentError ->
        Logger.error("Failed to store game: game_states table not found")
        :error
    end
  end

  def remove_game_local(game_id) do
    try do
      if :ets.whereis(:game_states) != :undefined do
        :ets.delete(:game_states, game_id)
      end

      :ok
    rescue
      ArgumentError ->
        :ok
    end
  end

  defp broadcast_games_updated do
    Phoenix.PubSub.broadcast(Backend.PubSub, @games_topic, {:games_updated, list_games()})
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
      case :rpc.call(node, __MODULE__, :get_all_games_with_state, [], @sync_timeout) do
        games when is_list(games) ->
          Enum.each(games, fn {game_id, game} ->
            store_game_local(game_id, game)
          end)

        _ ->
          :ok
      end
    end)
  end
end
