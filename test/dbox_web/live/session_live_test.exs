defmodule DboxWeb.SessionLiveTest do
  use DboxWeb.ConnCase

  import Phoenix.LiveViewTest
  import Dbox.GameFixtures

  @create_attrs %{code: "some code", client_id: "some client_id"}
  @update_attrs %{code: "some updated code", client_id: "some updated client_id"}
  @invalid_attrs %{code: nil, client_id: nil}
  defp create_session(_) do
    session = session_fixture()

    %{session: session}
  end

  describe "Index" do
    setup [:create_session]

    test "lists all sessions", %{conn: conn, session: session} do
      {:ok, _index_live, html} = live(conn, ~p"/sessions")

      assert html =~ "Listing Sessions"
      assert html =~ session.code
    end

    test "saves new session", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/sessions")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Session")
               |> render_click()
               |> follow_redirect(conn, ~p"/sessions/new")

      assert render(form_live) =~ "New Session"

      assert form_live
             |> form("#session-form", session: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#session-form", session: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/sessions")

      html = render(index_live)
      assert html =~ "Session created successfully"
      assert html =~ "some code"
    end

    test "updates session in listing", %{conn: conn, session: session} do
      {:ok, index_live, _html} = live(conn, ~p"/sessions")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#sessions-#{session.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/sessions/#{session}/edit")

      assert render(form_live) =~ "Edit Session"

      assert form_live
             |> form("#session-form", session: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#session-form", session: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/sessions")

      html = render(index_live)
      assert html =~ "Session updated successfully"
      assert html =~ "some updated code"
    end

    test "deletes session in listing", %{conn: conn, session: session} do
      {:ok, index_live, _html} = live(conn, ~p"/sessions")

      assert index_live |> element("#sessions-#{session.id} a", "Delete") |> render_click()
      refute has_element?(index_live, "#sessions-#{session.id}")
    end
  end

  describe "Show" do
    setup [:create_session]

    test "displays session", %{conn: conn, session: session} do
      {:ok, _show_live, html} = live(conn, ~p"/sessions/#{session}")

      assert html =~ "Show Session"
      assert html =~ session.code
    end

    test "updates session and returns to show", %{conn: conn, session: session} do
      {:ok, show_live, _html} = live(conn, ~p"/sessions/#{session}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/sessions/#{session}/edit?return_to=show")

      assert render(form_live) =~ "Edit Session"

      assert form_live
             |> form("#session-form", session: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#session-form", session: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/sessions/#{session}")

      html = render(show_live)
      assert html =~ "Session updated successfully"
      assert html =~ "some updated code"
    end
  end
end
