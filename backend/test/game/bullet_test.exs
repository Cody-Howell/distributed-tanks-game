defmodule Geometry.BulletTests do
  use ExUnit.Case

  alias Game.Bullet
  alias Geometry.Point
  alias Geometry.Rotation
  alias Geometry.Vector

  test "new stores the provided vector and position" do
    vec = Vector.new(Rotation.new(30), 4)
    pos = Point.new(10, 20)

    bullet = Bullet.new(vec, pos)

    assert bullet.vec == vec
    assert bullet.pos == pos
  end

  test "angled bullets drift downward under downward gravity" do
    bullet = Bullet.new(Vector.new(Rotation.new(45), 10), Point.new(0, 0))
    gravity = Vector.from_point(Point.new(0, -1))

    tick1 = Bullet.tick(bullet, gravity)
    tick2 = Bullet.tick(tick1, gravity)

    delta_y_1 = tick1.pos.y - bullet.pos.y
    delta_y_2 = tick2.pos.y - tick1.pos.y

    assert delta_y_2 < delta_y_1
    assert tick2.pos.x > tick1.pos.x
  end

  test "gravity can move a bullet straight up" do
    bullet = Bullet.new(Vector.new(Rotation.new(0), 0), Point.new(5, 5))
    gravity = Vector.from_point(Point.new(0, 2))

    ticked = Bullet.tick(bullet, gravity)

    assert_in_delta ticked.pos.x, 5.0, 0.0001
    assert_in_delta ticked.pos.y, 7.0, 0.0001
  end

  test "gravity can move a bullet to the left" do
    bullet = Bullet.new(Vector.new(Rotation.new(0), 0), Point.new(5, 5))
    gravity = Vector.from_point(Point.new(-2, 0))

    ticked = Bullet.tick(bullet, gravity)

    assert ticked.pos.x < bullet.pos.x
    assert_in_delta ticked.pos.y, 5.0, 0.0001
  end

  test "gravity can move a bullet to the right" do
    bullet = Bullet.new(Vector.new(Rotation.new(0), 0), Point.new(5, 5))
    gravity = Vector.from_point(Point.new(2, 0))

    ticked = Bullet.tick(bullet, gravity)

    assert ticked.pos.x > bullet.pos.x
    assert_in_delta ticked.pos.y, 5.0, 0.0001
  end
end
