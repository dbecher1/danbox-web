defmodule DboxWeb.BeeLive.Index do
  use DboxWeb, :live_view
  use DboxWeb, :html
  alias DboxWeb.PlayerTracker

  def mount(_params, _session, socket) do
    {:ok, socket}
  end

  def handle_params(params, _uri, socket) do
    room_code = params["room_code"]
    user_name = params["user_name"]

    topic = "room:#{room_code}"
    DboxWeb.Endpoint.subscribe(topic)
    PlayerTracker.track(self(), topic, user_name)

    socket = socket
      |> assign(:user_name, user_name)
      |> assign(:room_code, room_code)
      |> assign(:test_value, "no value")
    {:noreply, socket}
  end

  def handle_info(%{event: "disconnect", payload: %{reason: reason}}, socket) do
    # The user session is cleaned up by the controller, so we just have to take care of redirecting here
    socket = socket |> assign(:internal_nav, true)
    {:noreply, push_navigate(socket, to: ~p"/?disconnect=#{true}&reason=#{reason}")}
  end

  def handle_info(%{event: "turnstart", payload: %{player: player}}, socket) do
    if socket.assigns.user_name == player do
      IO.puts("This is my turn!")
    else
      IO.puts("This is not my turn")
    end
    {:noreply, socket}
  end

  def handle_info({:join, _username, _meta}, socket) do
    {:noreply, socket}
  end

  def handle_info({:leave, _username, %{phx_ref: _phx_ref}}, socket) do
    {:noreply, socket}
  end

end
