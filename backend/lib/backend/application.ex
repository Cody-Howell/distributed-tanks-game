defmodule Backend.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      BackendWeb.Telemetry,
      {Cluster.Supervisor, [Application.get_env(:libcluster, :topologies), [name: Backend.ClusterSupervisor]]},
      {Phoenix.PubSub, name: Backend.PubSub},
      {DynamicSupervisor, strategy: :one_for_one, name: Game.ServerSupervisor},
      Backend.LobbyTracker,
      Backend.GameTracker,
      BackendWeb.Endpoint
    ]

    opts = [strategy: :one_for_one, name: Backend.Supervisor]
    Supervisor.start_link(children, opts)
  end

  @impl true
  def config_change(changed, _new, removed) do
    BackendWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
