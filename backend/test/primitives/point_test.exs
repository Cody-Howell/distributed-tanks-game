defmodule Geometry.PointDistance do
  use ExUnit.Case
  alias Geometry.Point

  test "point can initialize" do
    initial = Point.new(5.5, 3.2)

    assert initial.x == 5.5
    assert initial.y == 3.2
  end

  test "point can calculate distance 1" do
    p1 = Point.new(0.0, 0.0)
    p2 = Point.new(3.0, 4.0)

    assert Point.distance(p1, p2) == 5.0
  end

  test "point can calculate distance 2" do
    p1 = Point.new(0.0, 0.0)
    p2 = Point.new(-3.0, -4.0)

    assert Point.distance(p1, p2) == 5.0
  end

  test "point can calculate distance 3" do
    p1 = Point.new(0.0, 0.0)
    p2 = Point.new(10.0, 0.0)

    assert Point.distance(p1, p2) == 10.0
  end

  test "point can calculate distance 4" do
    p1 = Point.new(10.0, 10.0)
    p2 = Point.new(7.0, 14.0)

    assert Point.distance(p1, p2) == 5.0
  end

  test "point can calculate distance 5" do
    p1 = Point.new(0.0, 0.0)
    p2 = Point.new(6.0, 8.0)

    assert Point.distance(p1, p2) == 10.0
  end
end

defmodule Geometry.PointAdd do
  use ExUnit.Case
  alias Geometry.Point

  test "point can add 1" do
    p1 = Point.new(5.5, 3.2)
    p2 = Point.new(1.0, 1.0)
    p3 = Point.add(p1, p2)

    assert p3.x == 6.5
    assert p3.y == 4.2
  end

  test "point can add 2" do
    p1 = Point.new(5.5, 3.2)
    p2 = Point.new(-15.5, 3.2)
    p3 = Point.add(p1, p2)

    assert p3.x == -10
    assert p3.y == 6.4
  end
end

defmodule Geometry.PointMult do
  use ExUnit.Case
  alias Geometry.Point

  test "point can mult 1" do
    p1 = Point.new(1, 3)
    p2 = Point.mult(p1, 3)

    assert p2.x == 3
    assert p2.y == 9
  end

  test "point can mult 2" do
    p1 = Point.new(-3.1, 6.2)
    p2 = Point.mult(p1, 1.5)

    assert p2.x == -4.65
    assert p2.y == 9.3
  end
end
