defmodule DboxWeb.BeeLive.Index do
  # live view is used in live_common
  use DboxWeb, :live_common
  alias DboxWeb.BeeLive.States

  def mount(_params, _session, socket) do
    socket = socket
      |> assign(:state, :lobby_waiting)
    #  |> assign(:state, :game_turn)
      |> assign(:guess, "")
      |> assign(:submit_disabled, true)
    {:ok, socket}
  end

  def render(assigns), do: States.render_state(assigns)

  def handle_info(%{event: "gamestart", payload: %{}}, socket) do
    socket = socket
      |> assign(:state, :game_waiting)
      {:noreply, socket}
  end

  def handle_info(%{event: "turnstart", payload: %{player: player}}, %{assigns: %{user_name: user_name}} = socket) when player == user_name do
    socket = socket
      |> assign(:state, :game_turn)
      |> assign(:guess, "")
    {:noreply, socket}
  end

  def handle_info(%{event: "turnstart", payload: %{player: _player}}, socket), do: {:noreply, socket}

  def handle_event("update_form", %{"guess" => guess}, socket) do
    disabled = String.length(guess) == 0
    socket = socket
      |> assign(:guess, guess)
      |> assign(:submit_disabled, disabled)
    {:noreply, socket}
  end

  def handle_event("submit_form", %{"guess" => guess}, socket) do
    topic = "room:#{socket.assigns.room_code}"
    IO.puts(topic)
    DboxWeb.Endpoint.broadcast_from!(self(), topic, "to-client", %{event: "guess", guess: guess})
    socket = socket
      |> assign(:guess, "")
      |> assign(:submit_disabled, true)
      |> assign(:state, :game_turn)
    {:noreply, socket}
  end

end
