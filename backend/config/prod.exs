import Config

# Configure libcluster with gossip strategy for automatic node discovery
config :libcluster,
  topologies: [
    backend_cluster: [
      strategy: Cluster.Strategy.Gossip,
      config: [
        port: 43210,
        # Nodes in the cluster
        nodes: [:backend1@backend1, :backend2@backend2],
        # Gossip interval in milliseconds
        gossip_interval: 1_000,
        # How many nodes to gossip to each round
        gossip_nodes: 3
      ]
    ]
  ]

# Configure Swoosh API Client
config :swoosh, api_client: Swoosh.ApiClient.Req

# Disable Swoosh Local Memory Storage
config :swoosh, local: false

# Do not print debug messages in production
config :logger, level: :info

# Runtime production configuration, including reading
# of environment variables, is done on config/runtime.exs.
