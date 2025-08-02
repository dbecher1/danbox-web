defmodule DboxWeb.Components do
  use DboxWeb, :html
  use Phoenix.Component
  embed_templates "/*"

  def disconnect_message(reason) do
    case reason do
      "1" -> "The host has closed the room"
      "2" -> "Disconnected from server"
      _ -> nil
    end
  end

  attr :title, :string, required: true
  attr :b1_text, :string, required: true
  attr :b2_text, :string, default: nil
  attr :show, :boolean, default: false
  attr :update, :string, default: "ignore"
  def popup(assigns)
end
