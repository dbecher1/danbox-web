defmodule DboxWeb.SessionLive.Index do
  use DboxWeb, :live_view

  alias Dbox.Game

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        Listing Sessions
        <:actions>
          <.button variant="primary" navigate={~p"/sessions/new"}>
            <.icon name="hero-plus" /> New Session
          </.button>
        </:actions>
      </.header>

      <.table
        id="sessions"
        rows={@streams.sessions}
        row_click={fn {_id, session} -> JS.navigate(~p"/sessions/#{session}") end}
      >
        <:col :let={{_id, session}} label="Code">{session.code}</:col>
        <:col :let={{_id, session}} label="Client">{session.client_id}</:col>
        <:action :let={{_id, session}}>
          <div class="sr-only">
            <.link navigate={~p"/sessions/#{session}"}>Show</.link>
          </div>
          <.link navigate={~p"/sessions/#{session}/edit"}>Edit</.link>
        </:action>
        <:action :let={{id, session}}>
          <.link
            phx-click={JS.push("delete", value: %{id: session.id}) |> hide("##{id}")}
            data-confirm="Are you sure?"
          >
            Delete
          </.link>
        </:action>
      </.table>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Listing Sessions")
     |> stream(:sessions, Game.list_sessions())}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    session = Game.get_session!(id)
    {:ok, _} = Game.delete_session(session)

    {:noreply, stream_delete(socket, :sessions, session)}
  end
end
