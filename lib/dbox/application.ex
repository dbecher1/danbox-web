defmodule Dbox.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      DboxWeb.Telemetry,
      Dbox.Repo,
      {Ecto.Migrator,
       repos: Application.fetch_env!(:dbox, :ecto_repos), skip: skip_migrations?()},
      {DNSCluster, query: Application.get_env(:dbox, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: Dbox.PubSub},
      {Registry, keys: :unique, name: Dbox.PlayerRegistry},
      # Start a worker by calling: Dbox.Worker.start_link(arg)
      # {Dbox.Worker, arg},
      # Start to serve requests, typically the last entry
      {DboxWeb.PlayerTracker, [name: DboxWeb.PlayerTracker, pubsub_server: Dbox.PubSub]},
      DboxWeb.Endpoint,
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Dbox.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    DboxWeb.Endpoint.config_change(changed, removed)
    :ok
  end

  defp skip_migrations?() do
    # By default, sqlite migrations are run when using a release
    System.get_env("RELEASE_NAME") == nil
  end
end
