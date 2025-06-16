defmodule DboxWeb.SessionLive.Show do
  use DboxWeb, :live_view

  alias Dbox.Game

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        Session {@session.id}
        <:subtitle>This is a session record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/sessions"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/sessions/#{@session}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit session
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Code">{@session.code}</:item>
        <:item title="Client">{@session.client_id}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Show Session")
     |> assign(:session, Game.get_session!(id))}
  end
end
