defmodule DboxWeb.RoomChannel do
  use DboxWeb, :channel

  require Logger

  @impl true
  def join("room:lobby", _payload, socket) do
    Logger.warning("JOINED!!")
    {:ok, socket}
    #if authorized?(payload) do
    #
    #  {:ok, socket}
    #else
    #  {:error, %{reason: "unauthorized"}}
    #end
  end

  def join("room:" <> _room_id, %{}, socket) do
    Logger.info("Client ID " <> socket.join_ref <> "has created room " <> socket.topic)
    {:ok, socket}
  end

  def leave() do
    Logger.info("it worked!")
  end

  # Channels can be used in a request/response fashion
  # by sending replies to requests from the client
  @impl true
  def handle_in("ping", payload, socket) do
    {:reply, {:ok, payload}, socket}
  end

  # It is also common to receive messages from the client and
  # broadcast to everyone in the current topic (room:lobby).
  @impl true
  def handle_in("shout", payload, socket) do
    broadcast(socket, "shout", payload)
    {:noreply, socket}
  end

  # Add authorization logic here as required.
  # defp authorized?(_payload) do true end
end
