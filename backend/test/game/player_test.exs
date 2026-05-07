defmodule Geometry.PlayerTests do
  use ExUnit.Case

  alias Game.Player

  test "new creates a player with the correct angle and position" do
    player = Player.new("test_player", 45, 100)

    assert player.pos == 100
    assert player.angle.angle == 45
  end

  test "new normalizes angles outside 0-360 range" do
    player = Player.new("test_player", 450, 50)

    assert player.angle.angle == 90
  end

  test "tilt right decreases angle" do
    player = Player.new("test_player", 90, 50)
    {tilted, _bullet} = Player.take_action(player, 1, 0, 0, 0, 500, nil)

    assert tilted.angle.angle > player.angle.angle
    assert tilted.pos == player.pos
  end

  test "tilt left increases angle" do
    player = Player.new("test_player", 90, 50)
    {tilted, _bullet} = Player.take_action(player, -1, 0, 0, 0, 500, nil)

    assert tilted.angle.angle < player.angle.angle
    assert tilted.pos == player.pos
  end

  test "tilt right is clamped at minimum angle 10" do
    player = Player.new("test_player", 15, 50)
    {tilted, _bullet} = Player.take_action(player, 1, 0, 0, 0, 500, nil)

    assert tilted.angle.angle >= 10
  end

  test "tilt left is clamped at maximum angle 170" do
    player = Player.new("test_player", 165, 50)
    {tilted, _bullet} = Player.take_action(player, -1, 0, 0, 0, 500, nil)

    assert tilted.angle.angle <= 170
  end

  test "move left decreases position" do
    player = Player.new("test_player", 90, 250)
    {moved, _bullet} = Player.take_action(player, 0, -1, 0, 0, 500, nil)

    assert moved.pos < player.pos
    assert moved.angle == player.angle
  end

  test "move right increases position" do
    player = Player.new("test_player", 90, 250)
    {moved, _bullet} = Player.take_action(player, 0, 1, 0, 0, 500, nil)

    assert moved.pos > player.pos
    assert moved.angle == player.angle
  end

  test "move left is clamped at minimum position 0" do
    player = Player.new("test_player", 90, 0)
    {moved, _bullet} = Player.take_action(player, 0, -1, 0, 0, 500, nil)

    assert moved.pos >= 0
  end

  test "move right is clamped at maximum position (max_right)" do
    player = Player.new("test_player", 90, 500)
    {moved, _bullet} = Player.take_action(player, 0, 1, 0, 0, 500, nil)

    assert moved.pos <= 500
  end

  test "no action keeps angle and position unchanged" do
    player = Player.new("test_player", 90, 250)
    {unchanged, _bullet} = Player.take_action(player, 0, 0, 0, 0, 500, nil)

    assert unchanged.angle == player.angle
    assert unchanged.pos == player.pos
  end

  test "simultaneous tilt and move works correctly" do
    player = Player.new("test_player", 90, 250)
    {changed, _bullet} = Player.take_action(player, 1, 1, 0, 0, 500, nil)

    assert changed.angle.angle > player.angle.angle
    assert changed.pos > player.pos
  end
end
