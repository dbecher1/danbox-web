defmodule Dbox.Repo.Migrations.CreateSessions do
  use Ecto.Migration

  def change do
    create table(:sessions, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :code, :string
      add :client_id, :string

      timestamps(type: :utc_datetime)
    end
  end
end
