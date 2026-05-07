defmodule Geometry.RotationConstructor do
  use ExUnit.Case
  alias Geometry.Rotation

  test "rotation can be a float" do
    initial = Rotation.new(12.4)

    assert initial.angle == 12.4
  end

  test "rotation over becomes normalized" do
    initial = Rotation.new(365)

    assert initial.angle == 5
  end

  test "rotation negative becomes normalized" do
    initial = Rotation.new(-12)

    assert initial.angle == 348
  end
end

defmodule Geometry.RotationAdjustAngle do
  use ExUnit.Case
  alias Geometry.Rotation

  test "adjust_angle wraps around 360 degrees positive" do
    initial = Rotation.new(350.0)

    result = Rotation.adjust_angle(initial, 20)
    assert result.angle == 10.0
  end

  test "adjust_angle wraps around 360 degrees negative" do
    initial = Rotation.new(10.0)

    result = Rotation.adjust_angle(initial, -20)
    assert result.angle == 350.0
  end

  test "exactly 360 degrees is set to 0" do
    initial = Rotation.new(350.0)

    result = Rotation.adjust_angle(initial, 10)
    assert result.angle == 0
  end

  test "adjust_angle internal movement 1" do
    initial = Rotation.new(12.5)

    result = Rotation.adjust_angle(initial, 100)
    assert result.angle == 112.5
  end

  test "adjust_angle internal movement 2" do
    initial = Rotation.new(100)

    result = Rotation.adjust_angle(initial, -23.5)
    assert result.angle == 76.5
  end
end

defmodule Geometry.RotationCoordinates do
  use ExUnit.Case
  alias Geometry.Rotation

  test "get_coordinates returns correct values for 0 degrees" do
    rotation = Rotation.new(0.0)

    assert %Geometry.Point{x: 1.0, y: 0.0} == Rotation.get_coordinates(rotation)
  end

  test "get_coordinates returns correct values for 90 degrees" do
    rotation = Rotation.new(90.0)

    assert %Geometry.Point{x: 0.0, y: 1.0} == Rotation.get_coordinates(rotation)
  end

  test "get_coordinates returns correct values for 180 degrees" do
    rotation = Rotation.new(180.0)

    assert %Geometry.Point{x: -1.0, y: 0.0} == Rotation.get_coordinates(rotation)
  end

  test "get_coordinates returns correct values for 270 degrees" do
    rotation = Rotation.new(270.0)

    assert %Geometry.Point{x: 0.0, y: -1.0} == Rotation.get_coordinates(rotation)
  end

  test "get_coordinates returns correct values for 45 degrees" do
    rotation = Rotation.new(45.0)

    assert %Geometry.Point{x: 0.7071, y: 0.7071} == Rotation.get_coordinates(rotation)
  end

  test "get_coordinates returns correct values for 135 degrees" do
    rotation = Rotation.new(135.0)

    assert %Geometry.Point{x: -0.7071, y: 0.7071} == Rotation.get_coordinates(rotation)
  end

  test "get_coordinates returns correct values for 225 degrees" do
    rotation = Rotation.new(225.0)

    assert %Geometry.Point{x: -0.7071, y: -0.7071} == Rotation.get_coordinates(rotation)
  end

  test "get_coordinates returns correct values for 315 degrees" do
    rotation = Rotation.new(315.0)

    assert %Geometry.Point{x: 0.7071, y: -0.7071} == Rotation.get_coordinates(rotation)
  end
end

defmodule Geometry.RotationPointTo do
  use ExUnit.Case
  alias Geometry.Rotation
  alias Geometry.Point

  test "can point to 0" do
    point = %Point{x: 1, y: 0}
    rotation = Rotation.point_to(point)

    assert rotation.angle == 0
  end

  test "can point to 45" do
    point = %Point{x: 1, y: 1}
    rotation = Rotation.point_to(point)

    assert rotation.angle == 45
  end

  test "can point to 90" do
    point = %Point{x: 0, y: 1}
    rotation = Rotation.point_to(point)

    assert rotation.angle == 90
  end

  test "can point to 135" do
    point = %Point{x: -1, y: 1}
    rotation = Rotation.point_to(point)

    assert rotation.angle == 135
  end

  test "can point to 180" do
    point = %Point{x: -1, y: 0}
    rotation = Rotation.point_to(point)

    assert rotation.angle == 180
  end

  test "can point to 225" do
    point = %Point{x: -1, y: -1}
    rotation = Rotation.point_to(point)

    assert rotation.angle == 225
  end

  test "can point to 270" do
    point = %Point{x: 0, y: -1}
    rotation = Rotation.point_to(point)

    assert rotation.angle == 270
  end
end

defmodule Geometry.RotationFlipX do
  use ExUnit.Case
  alias Geometry.Rotation
  alias Geometry.Point

  test "can flip at 0" do
    rotation = Rotation.new(0)
    result = Rotation.flip_x(rotation)

    assert result.angle == 0
  end

  test "can flip at 30" do
    rotation = Rotation.new(30)
    result = Rotation.flip_x(rotation)

    assert result.angle == 330
  end

  test "can flip at 110" do
    rotation = Rotation.new(110)
    result = Rotation.flip_x(rotation)

    assert result.angle == 250
  end

  test "can flip at 271" do
    rotation = Rotation.new(271)
    result = Rotation.flip_x(rotation)

    assert result.angle == 89
  end

  test "can flip at 325" do
    rotation = Rotation.new(325)
    result = Rotation.flip_x(rotation)

    assert result.angle == 35
  end

  test "flipping twice is similar" do
    rotation = Rotation.new(15)
    result1 = Rotation.flip_x(rotation)
    result2 = Rotation.flip_x(result1)

    assert result2.angle == 15
  end
end

defmodule Geometry.RotationFlipY do
  use ExUnit.Case
  alias Geometry.Rotation
  alias Geometry.Point

  test "can flip at 0" do
    rotation = Rotation.new(0)
    result = Rotation.flip_y(rotation)

    assert result.angle == 180
  end

  test "can flip at 30" do
    rotation = Rotation.new(30)
    result = Rotation.flip_y(rotation)

    assert result.angle == 150
  end

  test "can flip at 110" do
    rotation = Rotation.new(110)
    result = Rotation.flip_y(rotation)

    assert result.angle == 70
  end

  test "can flip at 271" do
    rotation = Rotation.new(271)
    result = Rotation.flip_y(rotation)

    assert result.angle == 269
  end

  test "can flip at 325" do
    rotation = Rotation.new(325)
    result = Rotation.flip_y(rotation)

    assert result.angle == 215
  end

  test "flipping twice is similar" do
    rotation = Rotation.new(15)
    result1 = Rotation.flip_y(rotation)
    result2 = Rotation.flip_y(result1)

    assert result2.angle == 15
  end
end
