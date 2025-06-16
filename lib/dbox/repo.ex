defmodule Dbox.Repo do
  use Ecto.Repo,
    otp_app: :dbox,
    adapter: Ecto.Adapters.SQLite3
end
