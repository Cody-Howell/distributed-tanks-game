defmodule BackendWeb.ClusterController do
  use BackendWeb, :controller

  def status(conn, _params) do
    current_node = Node.self()
    all_nodes = [current_node | Node.list()]

    json(conn, %{
      current_node: to_string(current_node),
      all_nodes: Enum.map(all_nodes, &to_string/1),
      node_count: length(all_nodes),
      clustered: Node.list() != [],
      is_distributed: Node.list() != []
    })
  end

  def broadcast_test(conn, %{"topic" => topic, "message" => message}) do
    Backend.Distributed.broadcast(topic, "test_event", %{
      message: message,
      from_node: to_string(Node.self()),
      timestamp: DateTime.utc_now()
    })

    json(conn, %{
      success: true,
      broadcast_from: to_string(Node.self()),
      topic: topic,
      message: message
    })
  end

  def broadcast_test(conn, _params) do
    conn
    |> put_status(400)
    |> json(%{error: "Missing required parameters: topic, message"})
  end
end
