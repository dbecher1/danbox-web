defmodule DboxWeb.PlayerLive.Index do
  use DboxWeb, :live_view

  alias Dbox.Game

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        Listing Players
        <:actions>
          <.button variant="primary" navigate={~p"/players/new"}>
            <.icon name="hero-plus" /> New Player
          </.button>
        </:actions>
      </.header>

      <.table
        id="players"
        rows={@streams.players}
        row_click={fn {_id, player} -> JS.navigate(~p"/players/#{player}") end}
      >
        <:col :let={{_id, player}} label="Display name">{player.display_name}</:col>
        <:action :let={{_id, player}}>
          <div class="sr-only">
            <.link navigate={~p"/players/#{player}"}>Show</.link>
          </div>
          <.link navigate={~p"/players/#{player}/edit"}>Edit</.link>
        </:action>
        <:action :let={{id, player}}>
          <.link
            phx-click={JS.push("delete", value: %{id: player.id}) |> hide("##{id}")}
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
     |> assign(:page_title, "Listing Players")
     |> stream(:players, Game.list_players())}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    player = Game.get_player!(id)
    {:ok, _} = Game.delete_player(player)

    {:noreply, stream_delete(socket, :players, player)}
  end
end
