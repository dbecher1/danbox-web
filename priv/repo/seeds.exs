# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     Dbox.Repo.insert!(%Dbox.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.

# contents = File.read!("priv/repo/seeds.txt")

require Ash.Query

Dbox.WordBank.Word
|> Ash.read!()
|> Enum.each(&Ash.destroy!/1)

{data, _} = Code.eval_file("priv/repo/seeds.txt")

for entry <- data do
  Dbox.WordBank.Word
  |> Ash.Changeset.for_create(:create, entry)
  |> Ash.create!()
end
