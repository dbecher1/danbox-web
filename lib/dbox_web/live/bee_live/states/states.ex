defmodule DboxWeb.BeeLive.States do
  use DboxWeb, :html
  embed_templates "/*"

  @states [
    :lobby_waiting,
    :lobby_ready,
    :game_waiting,
    :game_turn,
  ]

  def lobby_waiting(assigns)
  def lobby_ready(assigns)
  def game_waiting(assigns)
  def game_turn(assigns)

  def render_state(%{state: state} = assigns) when state in @states, do: apply(__MODULE__, state, [assigns])

  def render_state(assigns) do
    ~H"""
      AN ERROR HAS OCCURRED
    """
  end
end
