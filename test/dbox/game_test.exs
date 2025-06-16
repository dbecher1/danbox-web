defmodule Dbox.GameTest do
  use Dbox.DataCase

  alias Dbox.Game

  describe "sessions" do
    alias Dbox.Game.Session

    import Dbox.GameFixtures

    @invalid_attrs %{code: nil, client_id: nil}

    test "list_sessions/0 returns all sessions" do
      session = session_fixture()
      assert Game.list_sessions() == [session]
    end

    test "get_session!/1 returns the session with given id" do
      session = session_fixture()
      assert Game.get_session!(session.id) == session
    end

    test "create_session/1 with valid data creates a session" do
      valid_attrs = %{code: "some code", client_id: "some client_id"}

      assert {:ok, %Session{} = session} = Game.create_session(valid_attrs)
      assert session.code == "some code"
      assert session.client_id == "some client_id"
    end

    test "create_session/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Game.create_session(@invalid_attrs)
    end

    test "update_session/2 with valid data updates the session" do
      session = session_fixture()
      update_attrs = %{code: "some updated code", client_id: "some updated client_id"}

      assert {:ok, %Session{} = session} = Game.update_session(session, update_attrs)
      assert session.code == "some updated code"
      assert session.client_id == "some updated client_id"
    end

    test "update_session/2 with invalid data returns error changeset" do
      session = session_fixture()
      assert {:error, %Ecto.Changeset{}} = Game.update_session(session, @invalid_attrs)
      assert session == Game.get_session!(session.id)
    end

    test "delete_session/1 deletes the session" do
      session = session_fixture()
      assert {:ok, %Session{}} = Game.delete_session(session)
      assert_raise Ecto.NoResultsError, fn -> Game.get_session!(session.id) end
    end

    test "change_session/1 returns a session changeset" do
      session = session_fixture()
      assert %Ecto.Changeset{} = Game.change_session(session)
    end
  end

  describe "players" do
    alias Dbox.Game.Player

    import Dbox.GameFixtures

    @invalid_attrs %{display_name: nil}

    test "list_players/0 returns all players" do
      player = player_fixture()
      assert Game.list_players() == [player]
    end

    test "get_player!/1 returns the player with given id" do
      player = player_fixture()
      assert Game.get_player!(player.id) == player
    end

    test "create_player/1 with valid data creates a player" do
      valid_attrs = %{display_name: "some display_name"}

      assert {:ok, %Player{} = player} = Game.create_player(valid_attrs)
      assert player.display_name == "some display_name"
    end

    test "create_player/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Game.create_player(@invalid_attrs)
    end

    test "update_player/2 with valid data updates the player" do
      player = player_fixture()
      update_attrs = %{display_name: "some updated display_name"}

      assert {:ok, %Player{} = player} = Game.update_player(player, update_attrs)
      assert player.display_name == "some updated display_name"
    end

    test "update_player/2 with invalid data returns error changeset" do
      player = player_fixture()
      assert {:error, %Ecto.Changeset{}} = Game.update_player(player, @invalid_attrs)
      assert player == Game.get_player!(player.id)
    end

    test "delete_player/1 deletes the player" do
      player = player_fixture()
      assert {:ok, %Player{}} = Game.delete_player(player)
      assert_raise Ecto.NoResultsError, fn -> Game.get_player!(player.id) end
    end

    test "change_player/1 returns a player changeset" do
      player = player_fixture()
      assert %Ecto.Changeset{} = Game.change_player(player)
    end
  end
end
