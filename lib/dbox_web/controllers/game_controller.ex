defmodule DboxWeb.GameController do
  use DboxWeb, :controller
  alias Dbox.Game.Session

  def handle_session_create({:ok, session}, conn) do
    conn
      |> put_status(201)
      |> json(%{code: session.code})
  end

  def handle_session_create({:error, _}, conn) do
    conn
      |> put_status(500)
      |> json(%{error: "Something went wrong..."})
  end

  def generate(conn, params) do
    id = params["id"]

    Session
      |> Ash.Changeset.for_create(:new, %{client_id: id})
      |> Ash.create()
      |> handle_session_create(conn)
  end
end
