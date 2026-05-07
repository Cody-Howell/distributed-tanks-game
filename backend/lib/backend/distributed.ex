defmodule Backend.Distributed do
  @moduledoc """
  Utility functions for distributed messaging and coordination across nodes.
  """

  alias Phoenix.PubSub

  @doc """
  Broadcast a message to all subscribers of a topic on all connected nodes.

  Example:
    Backend.Distributed.broadcast("users:123", "status_updated", %{status: "online"})
  """
  def broadcast(topic, event, payload) do
    PubSub.broadcast(Backend.PubSub, topic, {event, payload})
  end

  @doc """
  Broadcast a message to all subscribers except the sender.
  """
  def broadcast_from(sender, topic, event, payload) do
    PubSub.broadcast_from(Backend.PubSub, sender, topic, {event, payload})
  end

  @doc """
  Subscribe to a topic to receive broadcasted messages.

  Example:
    Backend.Distributed.subscribe("users:123")
  """
  def subscribe(topic) do
    PubSub.subscribe(Backend.PubSub, topic)
  end

  @doc """
  Unsubscribe from a topic.
  """
  def unsubscribe(topic) do
    PubSub.unsubscribe(Backend.PubSub, topic)
  end

  @doc """
  Get the name of the current node.
  """
  def current_node do
    Node.self()
  end

  @doc """
  Get all nodes in the cluster.
  """
  def connected_nodes do
    [Node.self() | Node.list()]
  end

  @doc """
  Check if the current node is clustered (multiple nodes).
  """
  def clustered? do
    Node.list() != []
  end

  @doc """
  Get the number of nodes in the cluster.
  """
  def node_count do
    length(connected_nodes())
  end
end
