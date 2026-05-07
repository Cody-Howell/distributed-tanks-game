defmodule Geometry.FloorTests do
  use ExUnit.Case
  alias Game.Floor
  alias Geometry.Point

  test "can initialize floor 1" do
    initial = Floor.new(:init, [1, 3, 5], [10, 13, 12])

    assert length(initial.x) == 3
    assert length(initial.y) == 3
    assert Enum.at(initial.x, 0) == 1
    assert Enum.at(initial.x, 1) == 3
    assert Enum.at(initial.x, 2) == 5
    assert Enum.at(initial.y, 0) == 10
    assert Enum.at(initial.y, 1) == 13
    assert Enum.at(initial.y, 2) == 12
  end

  test "can initialize floor 2" do
    initial = Floor.new(3, 1000)

    assert length(initial.x) == 3
    assert length(initial.y) == 3
    assert Enum.at(initial.x, 0) == 0
    assert Enum.at(initial.x, 1) == 500
    assert Enum.at(initial.x, 2) == 1000
  end

  test "can initialize floor 3" do
    initial = Floor.new(:init, [10, 13, 12], 10)

    assert length(initial.x) == 3
    assert length(initial.y) == 3
    assert Enum.at(initial.x, 0) == 0
    assert Enum.at(initial.x, 1) == 5
    assert Enum.at(initial.x, 2) == 10
    assert Enum.at(initial.y, 0) == 10
    assert Enum.at(initial.y, 1) == 13
    assert Enum.at(initial.y, 2) == 12
  end

  test "can throw error with invalid floor" do
    initial = Floor.new(:init, [1, 3, 5], [10, 13, 12, 100])

    assert initial == {:error, "Length must be the same"}
  end

  test "can get floor heights" do
    initial = Floor.new(:init, [10, 20, 10], 10)

    assert Floor.get_height_at(initial, 0) == 10
    assert Floor.get_height_at(initial, 2.5) == 15
    assert Floor.get_height_at(initial, 5) == 20
    assert Floor.get_height_at(initial, 7.5) == 15
    assert Floor.get_height_at(initial, 10) == 10
  end

  test "can check if beneath" do
    initial = Floor.new(:init, [10, 20, 10], 10)

    assert Floor.is_beneath(initial, Point.new(0, 8)) == true
    assert Floor.is_beneath(initial, Point.new(0, 12)) == false
    assert Floor.is_beneath(initial, Point.new(2.5, 13)) == true
    assert Floor.is_beneath(initial, Point.new(2.5, 15.2)) == false
    assert Floor.is_beneath(initial, Point.new(5, 19)) == true
    assert Floor.is_beneath(initial, Point.new(5, 21)) == false
    assert Floor.is_beneath(initial, Point.new(7.5, 13)) == true
    assert Floor.is_beneath(initial, Point.new(7.5, 15.2)) == false
    assert Floor.is_beneath(initial, Point.new(10, 9)) == true
    assert Floor.is_beneath(initial, Point.new(10, 11)) == false
  end

  test "can get slopes" do
    initial = Floor.new(:init, [10, 20, 10], 10)

    assert Floor.get_slope_at(initial, 0.1) == 2
    assert Floor.get_slope_at(initial, 2.5) == 2
    assert Floor.get_slope_at(initial, 4.9) == 2
    assert Floor.get_slope_at(initial, 5.1) == -2
    assert Floor.get_slope_at(initial, 7.5) == -2
    assert Floor.get_slope_at(initial, 9.9) == -2
  end

  test "can get points from explicit x and y arrays" do
    initial = Floor.new(:init, [1, 3, 5], [10, 13, 12])

    points = Floor.get_points(initial)

    assert length(points) == 3
    assert Enum.at(points, 0) == Point.new(1, 10)
    assert Enum.at(points, 1) == Point.new(3, 13)
    assert Enum.at(points, 2) == Point.new(5, 12)
  end

  test "can get points from generated x array and y array" do
    initial = Floor.new(:init, [10, 13, 12], 10)

    points = Floor.get_points(initial)

    assert length(points) == 3
    assert Enum.at(points, 0) == Point.new(0, 10)
    assert Enum.at(points, 1) == Point.new(5, 13)
    assert Enum.at(points, 2) == Point.new(10, 12)
  end
end
defmodule Geometry.FloorDestructionTests do
  use ExUnit.Case
  alias Game.Floor
  alias Geometry.Point

  test "floor can be destructed 1" do
    floor = Floor.new(:init, [70, 65, 80, 70, 60, 50], 100)
    updated = Floor.calculate_explosion(floor, Point.new(40, 80), 10, 50)

    assert Enum.at(Floor.get_points(updated), 2).y == 70
  end

  test "floor can be destructed 2" do
    floor = Floor.new(:init, [70, 65, 80, 70, 60, 50], 100)
    updated = Floor.calculate_explosion(floor, Point.new(40, 70), 10, 50)

    assert Enum.at(Floor.get_points(updated), 2).y == 60
  end

  test "floor can be destructed 3" do
    floor = Floor.new(:init, [70, 65, 80, 70, 60, 50], 100)
    updated = Floor.calculate_explosion(floor, Point.new(40, 75), 10, 50)

    assert Enum.at(Floor.get_points(updated), 2).y == 65
  end

  test "floor can be destructed 4" do
    floor = Floor.new(:init, [70, 65, 80, 70, 60, 50], 100)
    updated = Floor.calculate_explosion(floor, Point.new(40, 85), 10, 50)

    assert Enum.at(Floor.get_points(updated), 2).y == 75
  end

  test "floor can be destructed 5" do
    floor = Floor.new(:init, [70, 65, 80, 70, 60, 50], 100)
    updated = Floor.calculate_explosion(floor, Point.new(40, 90), 10, 50)

    assert Enum.at(Floor.get_points(updated), 2).y == 80
  end

  test "floor can be destructed 6" do
    floor = Floor.new(:init, [70, 65, 80, 70, 60, 50], 10)
    updated = Floor.calculate_explosion(floor, Point.new(5, 70), 5, 50)
    points = Floor.get_points(updated)

    assert Enum.at(points, 1).y == 65
    assert Enum.at(points, 2).y < 80
    assert Enum.at(points, 3).y < 70
    assert Enum.at(points, 4).y == 60
    assert Enum.at(points, 5).y == 50
  end
end
