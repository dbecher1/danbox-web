defmodule DboxWeb.HomeLive.Index do
  use DboxWeb, :live_view
  #use DboxWeb.RoomChannel

  require Logger

  @char_limit 12
  @code_limit 4

  def mount(_params, _session, socket) do

    socket =
      socket
      |> assign(:user_name, "")
      |> assign(:room_code, "")
      |> assign(:char_count, @char_limit)
      |> assign(:max_char_count, @char_limit)
      |> assign(:code_length, @code_limit)
      |> assign(:submit_disabled, true)
    {:ok, socket}
  end

  def handle_event("update_form", %{"user_name" => name, "room_code" => code}, socket) do
    disabled = (String.length(name) == 0) || (String.length(code) != 4)

    socket = socket
    |> assign(:user_name, name)
    |> assign(:room_code, code)
    |> assign(:char_count, @char_limit - String.length(name))
    |> assign(:submit_disabled, disabled)
    {:noreply, socket}
  end

  def handle_event("submit_form", _params, socket) do
    # IO.inspect(socket.assigns)
    Logger.info("SUBMIT")
    {:noreply, socket}
  end

end
