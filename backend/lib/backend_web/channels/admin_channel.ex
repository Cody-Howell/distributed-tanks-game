defmodule BackendWeb.AdminChannel do
  use Phoenix.Channel

  @impl true
  def join("admin:status", _payload, socket) do
    {:ok, socket}
  end

  @impl true
  def handle_in("request_status", _payload, socket) do
    current_node = Node.self()
    all_nodes = [current_node | Node.list()]

    cluster_status = %{
      current_node: to_string(current_node),
      all_nodes: Enum.map(all_nodes, &to_string/1),
      node_count: length(all_nodes),
      clustered: Node.list() != [],
      is_distributed: Node.list() != []
    }

    lobbies = Backend.LobbyTracker.get_all_lobbies()

    {:reply, {:ok, %{"cluster_status" => cluster_status, "lobbies" => lobbies}}, socket}
  end

  @impl true
  def handle_in("request_cluster_status", _payload, socket) do
    current_node = Node.self()
    all_nodes = [current_node | Node.list()]

    cluster_status = %{
      current_node: to_string(current_node),
      all_nodes: Enum.map(all_nodes, &to_string/1),
      node_count: length(all_nodes),
      clustered: Node.list() != [],
      is_distributed: Node.list() != []
    }

    {:reply, {:ok, cluster_status}, socket}
  end

  @impl true
  def handle_in("request_lobbies", _payload, socket) do
    lobbies = Backend.LobbyTracker.get_all_lobbies()
    {:reply, {:ok, %{"lobbies" => lobbies}}, socket}
  end
end
