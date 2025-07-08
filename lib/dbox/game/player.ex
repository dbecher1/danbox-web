defmodule Dbox.Game.Player do
  use Ash.Resource,
    domain: Dbox.Game,
    data_layer: AshSqlite.DataLayer

  sqlite do
    table "players"
    repo Dbox.Repo
  end

  actions do
    defaults [:read, :destroy]

    create :connect do
      accept [:user_name, :token, :session_id]
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :user_name, :string do
      allow_nil? false
      public? true
    end

    attribute :token, :string do
      allow_nil? false
      public? true
    end

    attribute :game_type, :atom do
      constraints [one_of: [:bee, :other]]
      default :bee
      allow_nil? false
      public? true
    end

    timestamps(type: :utc_datetime)
  end

  relationships do
    belongs_to :session, Dbox.Game.Session
  end

  identities do
    identity :unique_player, [:token]
  end

end
