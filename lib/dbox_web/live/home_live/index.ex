defmodule DboxWeb.HomeLive.Index do
  use DboxWeb, :live_view
  use DboxWeb, :html

  alias Dbox.Game.Session
  alias Dbox.Game.Player
  require Ash.Query
  import DboxWeb.Components

  @char_limit 12
  @code_limit 4

  def mount(_params, session, socket) do
    socket =
      socket
      |> assign(:user_name, "")
      |> assign(:room_code, "")
      |> assign(:char_count, @char_limit)
      |> assign(:max_char_count, @char_limit)
      |> assign(:code_length, @code_limit)
      |> assign(:submit_disabled, true)
      |> assign(:csrf_token, session["_csrf_token"])
      |> assign(:show_disconnect_popup, false)
      |> assign(:disconnect_text, nil)
      |> assign(:reconnect, false)
    {:ok, socket}
  end

  def handle_params(%{"reason" => reason, "disconnect" => "true"}, _uri, socket) do
    dc_message = disconnect_message(reason)
    socket =
      if dc_message do
        socket
        |> assign(:show_disconnect_popup, true)
        |> assign(:disconnect_text, dc_message)
      else
        socket
      end
    {:noreply, push_patch(socket, to: ~p"/")}
  end

  def handle_params(_params, _ui, socket) do
    socket
        |> assign(:show_disconnect_popup, false)
        |> assign(:disconnect_text, nil)
    {:noreply, socket}
  end

  defp handle_session(nil, socket) do
    IO.puts("Room code invalid!")
    {:noreply, socket}
  end

  defp handle_session(session, socket) do
    # IO.inspect(session)
    IO.puts("Room code match: " <> session.code)

    # Create the new player object and insert it into the db
    if !socket.assigns.reconnect do
      Player
      |> Ash.Changeset.for_create(:connect, %{
        user_name: socket.assigns.user_name,
        token: socket.assigns.csrf_token,
        session_id: session.id
      })
      |> Ash.create!()
    end

    {:noreply, push_navigate(socket, to: ~p"/bee?room_code=#{socket.assigns.room_code}&user_name=#{socket.assigns.user_name}")}
  end

  def handle_event("close", _params, socket) do
    socket = socket
      |> assign(:show_disconnect_popup, false)
    {:noreply, socket}
  end

  def handle_event("update_form", %{"user_name" => name, "room_code" => code}, socket) do
    disabled = (String.length(name) == 0) || (String.length(code) != 4)
    reconnect =
    if String.length(code) == 4 do
      result =
        case Ash.get(Session, %{code: code}) do
          {:ok, session} ->
            Player
              |> Ash.Query.filter([session_id: session.id, token: socket.assigns.csrf_token])
              |> Ash.read!()
              |> List.first()
          _ -> nil
        end
      if result do
        true
      else
        false
      end
    end

    socket = socket
    |> assign(:reconnect, reconnect)
    |> assign(:user_name, name)
    |> assign(:room_code, code)
    |> assign(:char_count, @char_limit - String.length(name))
    |> assign(:submit_disabled, disabled)
    {:noreply, socket}
  end

  def handle_event("submit_form", %{"room_code" => room_code}, socket) do
    Session
      |>Ash.Query.filter(code: room_code)
      |> Ash.read!()
      |> List.first()
      |> handle_session(socket)
  end

end
