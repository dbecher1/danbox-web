defmodule DboxWeb.BeeLive.Index do
  # live view is used in live_common
  use DboxWeb, :live_common
  use DboxWeb, :html
  import DboxWeb.Components, only: [popup: 1]
  embed_templates "states/*"

  @states [
    :lobby_waiting,
    :lobby_ready,
    :game_waiting_before,
    :game_turn,
    :game_waiting_after,
  ]

   # possible values for the "e" field received from the app channel
  @info_enum [
    "ready",
    "notready",
    "gamestart",
    "roundstart",
    "turnstart"
  ]

  def mount(_params, _session, socket) do
    socket = socket
      |> assign(:state, :lobby_waiting)
      |> assign(:guess, "")
      |> assign(:submit_disabled, true)
      |> assign(:current_grade, nil)
      |> assign(:guessing_player, nil)
      |> assign(:show_confirm, false)
    {:ok, socket, layout: {DboxWeb.Layouts, :bee}}
  end

  def render(%{state: state} = assigns) when state in @states, do: apply(__MODULE__, state, [assigns])

  def render(assigns) do
    ~H"""
      AN ERROR HAS OCCURRED
    """
  end

  def handle_info(%{event: e, payload: payload}, socket) when e in @info_enum  do
    socket = do_handle_info(e, payload, socket)
    {:noreply, socket}
  end

  def handle_info(e, socket) do
    IO.inspect(e, label: "Unhandled event for client:")
    {:noreply, socket}
  end

  defp do_handle_info("ready", _payload, socket), do: socket |> assign(:state, :lobby_ready)

  defp do_handle_info("notready", _payload, socket), do: socket |> assign(:state, :lobby_waiting)

  defp do_handle_info("gamestart", _payload, socket), do: socket |> assign(:state, :game_waiting_before)

  defp do_handle_info("roundstart", %{"grade" => grade}, socket) do
    socket
      |> assign(:current_grade, grade)
      |> assign(:state, :game_waiting_before)
      |> assign(:guessing_player, nil)
  end

  defp do_handle_info("turnstart", %{"player" => player}, %{assigns: %{user_name: user_name}} = socket) when player == user_name do
    socket
      |> assign(:state, :game_turn)
      |> assign(:guess, "")
  end

  defp do_handle_info("turnstart", %{"player" => player}, socket), do: socket |> assign(:guessing_player, player)

  # page events

  def handle_event("update_form", %{"guess" => guess}, %{assigns: %{state: state}} = socket) when state == :game_turn do
    disabled = String.length(guess) == 0
    socket = socket
      |> assign(:guess, guess)
      |> assign(:submit_disabled, disabled)
    {:noreply, socket}
  end

  def _handle_event("submit_form", %{"guess" => _guess}, %{assigns: %{state: state}} = socket) when state == :game_turn do
    socket = socket
      |> assign(:show_confirm, true)
    {:noreply, socket}
  end

  def handle_event("handle_click", %{"confirm" => "true"}, %{assigns: %{room_code: room_code, guess: guess}} = socket) do
    topic = "room:#{room_code}"
    # IO.puts(topic)
    DboxWeb.Endpoint.broadcast_from!(self(), topic, "to-client", %{event: "guess", guess: guess})
    socket = socket
      |> assign(:guess, "")
      |> assign(:submit_disabled, true)
      |> assign(:state, :game_waiting_after)
      |> assign(:guessing_player, nil)
      {:noreply, socket}
  end

  def handle_event("handle_click", %{"confirm" => "false"}, socket), do: {:noreply, socket}

  def handle_event("submit_form", %{"guess" => guess}, %{assigns: %{state: state}} = socket) when state == :game_turn do
    topic = "room:#{socket.assigns.room_code}"
    # IO.puts(topic)
    DboxWeb.Endpoint.broadcast_from!(self(), topic, "to-client", %{event: "guess", guess: guess})
    socket = socket
      |> assign(:guess, "")
      |> assign(:submit_disabled, true)
      |> assign(:state, :game_waiting_after)
      |> assign(:guessing_player, nil)
    {:noreply, socket}
  end

end
