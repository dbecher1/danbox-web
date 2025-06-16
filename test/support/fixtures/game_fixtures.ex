defmodule Dbox.GameFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Dbox.Game` context.
  """

  @doc """
  Generate a session.
  """
  def session_fixture(attrs \\ %{}) do
    {:ok, session} =
      attrs
      |> Enum.into(%{
        client_id: "some client_id",
        code: "some code"
      })
      |> Dbox.Game.create_session()

    session
  end

  @doc """
  Generate a player.
  """
  def player_fixture(attrs \\ %{}) do
    {:ok, player} =
      attrs
      |> Enum.into(%{
        display_name: "some display_name"
      })
      |> Dbox.Game.create_player()

    player
  end
end
