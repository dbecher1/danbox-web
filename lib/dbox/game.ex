defmodule Dbox.Game do
  use Ash.Domain

  resources do
    resource Dbox.Game.Session
    resource Dbox.Game.Player
  end

  def clean_db() do
    Ash.read!(Dbox.Game.Player) |> Enum.each(&Ash.destroy!/1)
    Ash.read!(Dbox.Game.Session) |> Enum.each(&Ash.destroy!/1)
  end

  def players(), do: Ash.read!(Dbox.Game.Player)
  def sessions(), do: Ash.read!(Dbox.Game.Session)

end
