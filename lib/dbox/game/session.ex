defmodule Dbox.Game.Session do
  alias Dbox.Game.Session
  alias Dbox.Game.Player
  require Ash.Query
  use Ash.Resource,
    domain: Dbox.Game,
    data_layer: AshSqlite.DataLayer

  def generate_code() do
    Enum.to_list(?A..?Z)
      |> Enum.take_random(4)
      |> to_string()
  end

  sqlite do
    table "sessions"
    repo Dbox.Repo
  end

  actions do
    defaults [:read, :destroy]

    create :new do
      accept [:client_id]
      change set_attribute(:code, &Session.generate_code/0)
    end

  end

  identities do
    identity :unique_code, [:code]
    identity :unique_client, [:client_id]
  end

  attributes do
    uuid_primary_key :id
    attribute :client_id, :string do
      allow_nil? false
      public? true
    end
    attribute :code, :string do
      allow_nil? false
      public? true
    end
    timestamps(type: :utc_datetime)
  end

  relationships do
    has_many :players, Player
  end


end
