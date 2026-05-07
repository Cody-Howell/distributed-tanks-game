defmodule BackendWeb.LobbiesChannel do
  use Phoenix.Channel
  @games_topic "games:list"

  @impl true
  def join("lobbies:all", _payload, socket) do
    Phoenix.PubSub.subscribe(Backend.PubSub, @games_topic)
    {:ok, socket}
  end

  @impl true
  def terminate(_reason, _socket) do
    Phoenix.PubSub.unsubscribe(Backend.PubSub, @games_topic)
    :ok
  end

  @impl true
  def handle_in("request_lobbies", _payload, socket) do
    lobbies = Backend.LobbyTracker.get_all_lobbies()
    {:reply, {:ok, %{"lobbies" => lobbies}}, socket}
  end

  @impl true
  def handle_in("request_games", _payload, socket) do
    games = Backend.GameTracker.list_games()
    {:reply, {:ok, %{"games" => games}}, socket}
  end

  @impl true
  def handle_info({:games_updated, games}, socket) do
    push(socket, "games_updated", %{"games" => games})
    {:noreply, socket}
  end
end
