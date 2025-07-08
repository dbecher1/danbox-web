defmodule DboxWeb.RoomChannel do
  use DboxWeb, :channel
  alias Dbox.Game.Session
  alias Dbox.Game.Player
  alias Dbox.WordBank
  require Ash.Query
  require Logger

  intercept ["to-client"]

  @impl true
  def join("room:" <> room_id, %{}, socket) do
    socket = socket
      |> assign(:code, room_id)
      |> assign(:players, %{})
    Logger.info("Client ID " <> socket.join_ref <> " has created " <> socket.topic)
    send(self(), :after_join)
    {:ok, socket}
  end

  @impl true
  def handle_info(:after_join, socket) do
    {:noreply, socket}
  end

  def handle_info({:join, username, _meta}, socket) do
    push(socket, "player_join", %{username: username})
    {:noreply, socket}
  end

  def handle_info({:leave, username, _meta}, socket) do
    push(socket, "player_leave", %{username: username})
    {:noreply, socket}
  end

  @impl true
  def handle_out("to-client", %{event: "guess", guess: guess}, socket) do
    push(socket, "guess", %{guess: guess})
    {:noreply, socket}
  end

  @impl true
  def terminate(reason, socket) do
    IO.inspect(reason, label: "Client disconnected")
    room_code = socket.assigns.code
    dc_info = case reason do
      :normal -> 1
      _ -> 2
    end
    broadcast_from!(socket, "disconnect", %{reason: dc_info})
    case Ash.get(Session, %{code: room_code}) do
      {:ok, session} ->
        # manually delete the player sessions... try to roll this together in a more concise way
        Player
          |> Ash.Query.filter(session_id: session.id)
          |> Ash.read!()
          |> Enum.each(&Ash.destroy!/1)
        Ash.destroy!(session)
      _ -> :ok
    end
  end

  @impl true
  def handle_in("leave", payload, socket) do
    IO.inspect(payload, label: "Received leave event")
    {:stop, :normal, socket}
  end

  @impl true
  def handle_in("to-client", _payload, socket) do
    IO.puts("YAY!!!!!")
    {:noreply, socket}
  end

  @impl true
  def handle_in("getwords", %{"player_count" => players, "grade" => grade} = payload, socket) do
    IO.inspect(payload, label: "Getwords received: ")
    words = WordBank.get_random_from(players, grade)
    push(socket, "words", %{words: words})
    {:noreply, socket}
  end

  @impl true
  def handle_in("gamestart", _payload, socket) do
    broadcast_from!(socket, "gamestart", %{})
    {:noreply, socket}
  end

  @impl true
  def handle_in("turnstart", %{"player" => player}, socket) do
    broadcast_from!(socket, "turnstart", %{player: player})
    {:noreply, socket}
  end

end
