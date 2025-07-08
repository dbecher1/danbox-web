defmodule Dbox.WordBank.Word do
  use Ash.Resource,
  domain: Dbox.WordBank,
  data_layer: AshSqlite.DataLayer

  require Ash.Sort

  sqlite do
    table "word_bank"
    repo Dbox.Repo
  end

  code_interface do
    define :random, args: [:count, :grade]
  end

  actions do
    defaults [:read, :destroy]

    create :create do
      accept [:spelling, :grade_level]
    end

    read :random do

      argument :count, :integer do
        allow_nil? false
      end

      argument :grade, :atom do
        allow_nil? false
      end

      prepare fn query, _ ->
        Ash.Query.sort(query, Ash.Sort.expr_sort(fragment("RANDOM()")))
      end

      prepare build(limit: arg(:count))

      filter expr(grade_level == ^arg(:grade))
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :spelling, :string do
      allow_nil? false
      public? true
    end

    attribute :grade_level, :atom do
      allow_nil? false
      public? true
      constraints [
        one_of: [
          :first,
          :second,
          :third,
          :fourth,
          :fifth,
          :sixth,
          :seventh,
          :eighth,
          :ninth,
          :tenth,
          :eleventh,
          :twelfth,
        ]
      ]
    end
  end
end
