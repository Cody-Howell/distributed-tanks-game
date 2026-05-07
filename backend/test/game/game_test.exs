defmodule Game.GameTests do
  use ExUnit.Case

  alias Game.Floor
  alias Game.Game

  defp new_game do
    floor = Floor.new(:init, [10, 10], 10)
    Game.new(floor, [], [])
  end

  test "attach_session creates a player and reuses the same player id on reconnect" do
    {game, player_id} = Game.attach_session(new_game(), "alice", "session-1")

    assert length(game.players) == 1

    [player] = game.players
    assert player.id == player_id
    assert player.username == "alice"
    assert player.session_token == "session-1"

    {game, second_player_id} = Game.attach_session(game, "alice-updated", "session-1")

    assert second_player_id == player_id
    assert length(game.players) == 1

    [player] = game.players
    assert player.id == player_id
    assert player.username == "alice-updated"
    assert player.session_token == "session-1"
  end

  # test "player_take_action uses the session token to update state" do
  #   {game, player_id} = Game.attach_session(new_game(), "alice", "session-1")

  #   updated_game = Game.player_take_action(game, "session-1", 0, 1, 0, 0)
  #   [player] = updated_game.players

  #   assert player.id == player_id
  #   assert player.pos > 20
  # end

  test "remove_player removes by session token" do
    {game, _player_id} = Game.attach_session(new_game(), "alice", "session-1")

    updated_game = Game.remove_player(game, "session-1")

    assert updated_game.players == []
  end
end
