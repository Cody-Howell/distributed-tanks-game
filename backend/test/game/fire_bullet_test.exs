defmodule Geometry.FireBulletTests do
  use ExUnit.Case

  alias Game.Player
  alias Game.Floor
  alias Geometry.Point
  alias Geometry.Vector
  alias Geometry.Rotation

  setup do
    # Create a simple flat floor for testing
    floor = Floor.new(:init, [0, 500, 1000], [100, 100, 100])
    {:ok, floor: floor}
  end

  test "fire_bullet spawns at correct position for flat angle (90 degrees)", %{floor: floor} do
    player = Player.new("test", 90, 250, 10)
    bullet = Player.fire_bullet(player, floor)

    # At 90 degrees (straight up), barrel offset should be mostly vertical
    # So x should stay close to player pos, y should be ~15 units higher than floor height
    assert_in_delta(bullet.pos.x, 250.0, 0.1)
    assert_in_delta(bullet.pos.y, 115.0, 0.1)  # floor height (100) + 15 units up
  end

  test "fire_bullet spawns at correct position for low angle (45 degrees)", %{floor: floor} do
    player = Player.new("test", 45, 250, 10)
    bullet = Player.fire_bullet(player, floor)

    # At 45 degrees, the offset should be at 45 degrees from player center
    # x offset should be ~10.6 (15 * cos(45°))
    # y offset should be ~10.6 (15 * sin(45°))
    assert_in_delta(bullet.pos.x, 260.6, 0.5)
    assert_in_delta(bullet.pos.y, 110.6, 0.5)  # floor height (100) + ~10.6
  end

  test "fire_bullet spawns at correct position for very low angle (10 degrees)", %{floor: floor} do
    player = Player.new("test", 10, 250, 10)
    bullet = Player.fire_bullet(player, floor)

    # At 10 degrees, mostly horizontal with slight upward tilt
    # x offset should be ~14.8 (15 * cos(10°))
    # y offset should be ~2.6 (15 * sin(10°))
    assert_in_delta(bullet.pos.x, 264.8, 0.5)
    assert_in_delta(bullet.pos.y, 102.6, 0.5)  # floor height (100) + ~2.6
  end

  test "fire_bullet has correct velocity angle", %{floor: floor} do
    player = Player.new("test", 45, 250, 15)
    bullet = Player.fire_bullet(player, floor)

    # Bullet velocity should have the same angle as the player
    assert_in_delta(bullet.vec.rot.angle, 45.0, 0.1)
    assert_in_delta(bullet.vec.velocity, 15.0, 0.1)
  end

  test "fire_bullet velocity matches player power", %{floor: floor} do
    player1 = Player.new("test", 90, 250, 10)
    bullet1 = Player.fire_bullet(player1, floor)
    assert_in_delta(bullet1.vec.velocity, 10.0, 0.1)

    player2 = Player.new("test", 90, 250, 25)
    bullet2 = Player.fire_bullet(player2, floor)
    assert_in_delta(bullet2.vec.velocity, 25.0, 0.1)
  end

  test "fire_bullet position is consistent at same angle regardless of player x position", %{floor: floor} do
    player1 = Player.new("test", 60, 100, 10)
    bullet1 = Player.fire_bullet(player1, floor)

    player2 = Player.new("test", 60, 900, 10)
    bullet2 = Player.fire_bullet(player2, floor)

    # Y positions should be identical (same angle, same floor height)
    assert_in_delta(bullet1.pos.y, bullet2.pos.y, 0.1)

    # X offset from player should be identical
    offset1_x = bullet1.pos.x - player1.pos
    offset2_x = bullet2.pos.x - player2.pos
    assert_in_delta(offset1_x, offset2_x, 0.1)
  end

  test "fire_bullet height doesn't depend on angle for same floor height", %{floor: floor} do
    # Create a different test floor that's also flat
    flat_floor = Floor.new(:init, [0, 500, 1000], [200, 200, 200])

    player1 = Player.new("test", 30, 250, 10)
    bullet1 = Player.fire_bullet(player1, flat_floor)

    player2 = Player.new("test", 150, 250, 10)
    bullet2 = Player.fire_bullet(player2, flat_floor)

    # The absolute height should differ only by the sin component of the 15-unit offset
    # For low angles (30°), y offset = 15 * sin(30°) = 7.5
    # For high angles (150°), y offset = 15 * sin(150°) = 7.5
    # So they should be roughly the same height!
    assert_in_delta(bullet1.pos.y, bullet2.pos.y, 0.1)
  end

  test "fire_bullet at 170 degrees (nearly pointing straight down)", %{floor: floor} do
    player = Player.new("test", 170, 250, 10)
    bullet = Player.fire_bullet(player, floor)

    # At 170 degrees, it's nearly pointing down and slightly backwards
    # x offset should be negative: -15 * cos(170°) ≈ -14.8
    # y offset should be small and positive: 15 * sin(170°) ≈ 2.6
    assert_in_delta(bullet.pos.x, 235.2, 0.5)  # 250 - 14.8
    assert_in_delta(bullet.pos.y, 102.6, 0.5)  # 100 + 2.6
  end
end
