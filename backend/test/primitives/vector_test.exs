defmodule Geometry.VectorConstructor do
  use ExUnit.Case
  alias Geometry.Rotation
  alias Geometry.Vector

  test "vector can initialize" do
    rot = Rotation.new(5)
    initial = Vector.new(rot, 1)

    assert initial.rot.angle == 5
    assert initial.velocity == 1
  end
end

defmodule Geometry.VectorGetPoint do
  use ExUnit.Case
  alias Geometry.Rotation
  alias Geometry.Vector

  test "vector can get +/+ point small" do
    rot = Rotation.new(45)
    initial = Vector.new(rot, 1)
    point = Vector.get_point(initial)

    assert point.x == 0.7071
    assert point.y == 0.7071
  end

  test "vector can get +/+ point large" do
    rot = Rotation.new(45)
    initial = Vector.new(rot, 5)
    point = Vector.get_point(initial)

    assert point.x == 3.5355
    assert point.y == 3.5355
  end

  test "vector can get -/- point small" do
    rot = Rotation.new(225)
    initial = Vector.new(rot, 1)
    point = Vector.get_point(initial)

    assert point.x == -0.7071
    assert point.y == -0.7071
  end

  test "vector can get -/- point large" do
    rot = Rotation.new(225)
    initial = Vector.new(rot, 5)
    point = Vector.get_point(initial)

    assert point.x == -3.5355
    assert point.y == -3.5355
  end
end

defmodule Geometry.VectorFromPoint do
  use ExUnit.Case
  alias Geometry.Rotation
  alias Geometry.Vector

  test "vector can be gotten from point 1" do
    point = Geometry.Point.new(1, 0)
    initial = Vector.from_point(point)

    assert initial.rot.angle == 0
    assert initial.velocity == 1
  end

  test "vector can be gotten from point 2" do
    point = Geometry.Point.new(0, 1)
    initial = Vector.from_point(point)

    assert initial.rot.angle == 90
    assert initial.velocity == 1
  end

  test "vector can be gotten from point 3" do
    point = Geometry.Point.new(-3, 0)
    initial = Vector.from_point(point)

    assert initial.rot.angle == 180
    assert initial.velocity == 3
  end

  test "vector can be gotten from point 4" do
    point = Geometry.Point.new(0, -5)
    initial = Vector.from_point(point)

    assert initial.rot.angle == 270
    assert initial.velocity == 5
  end

  test "vector can be gotten from point 5" do
    point = Geometry.Point.new(1, 1)
    initial = Vector.from_point(point)

    assert initial.rot.angle == 45
  end
end

defmodule Geometry.VectorAdd do
  use ExUnit.Case
  alias Geometry.Rotation
  alias Geometry.Vector

  test "vector can add opposing points 1" do
    rot1 = Rotation.new(0)
    initial1 = Vector.new(rot1, 1)
    rot2 = Rotation.new(180)
    initial2 = Vector.new(rot2, 1)
    vec = Vector.add(initial1, initial2)

    assert vec.velocity == 0
  end

  test "vector can add opposing points 2" do
    rot1 = Rotation.new(0)
    initial1 = Vector.new(rot1, 1)
    rot2 = Rotation.new(180)
    initial2 = Vector.new(rot2, 2)
    vec = Vector.add(initial1, initial2)

    assert vec.velocity == 1
    assert vec.rot.angle == 180
  end

  test "vector can add opposing points 3" do
    rot1 = Rotation.new(0)
    initial1 = Vector.new(rot1, 2)
    rot2 = Rotation.new(180)
    initial2 = Vector.new(rot2, 1)
    vec = Vector.add(initial1, initial2)

    assert vec.velocity == 1
    assert vec.rot.angle == 0
  end

  test "vector can add 1" do
    rot1 = Rotation.new(0)
    initial1 = Vector.new(rot1, 1)
    rot2 = Rotation.new(0)
    initial2 = Vector.new(rot2, 1)
    vec = Vector.add(initial1, initial2)

    assert vec.velocity == 2
    assert vec.rot.angle == 0
  end

  test "vector can add 2" do
    rot1 = Rotation.new(0)
    initial1 = Vector.new(rot1, 5)
    rot2 = Rotation.new(90)
    initial2 = Vector.new(rot2, 5)
    vec = Vector.add(initial1, initial2)

    assert vec.velocity == 7.0710678118654755 # sigh
    assert vec.rot.angle == 45
  end

  test "vector can add 3" do
    rot1 = Rotation.new(0)
    initial1 = Vector.new(rot1, 1)
    rot2 = Rotation.new(90)
    initial2 = Vector.new(rot2, :math.sqrt(3))
    vec = Vector.add(initial1, initial2)

    assert vec.velocity - 2 < 0.01 # workaround
    assert vec.rot.angle == 60
  end
end
