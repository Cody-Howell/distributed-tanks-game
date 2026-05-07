defmodule Geometry.EquationTests do
  use ExUnit.Case
  alias Geometry.Point
  alias Geometry.Equation

  test "equation can initialize 1" do
    initial = Equation.new(5.5, 3.2)

    assert initial.slope == 5.5
    assert initial.intercept == 3.2
  end

  test "equation can initialize with points 1" do
    p1 = Point.new(0, 0)
    p2 = Point.new(5, 5)
    initial = Equation.new(p1, p2)

    assert initial.slope == 1
    assert initial.intercept == 0
  end

  test "equation can initialize with points 2" do
    p1 = Point.new(0, -3)
    p2 = Point.new(-2, -2)
    initial = Equation.new(p1, p2)

    assert initial.slope == -0.5
    assert initial.intercept == -3
  end

  test "equation can initialize with points 3" do
    p1 = Point.new(-1.23, -0.63)
    p2 = Point.new(-3.5, -3.44)
    initial = Equation.new(p1, p2)

    assert initial.slope - 1.23 <= 0.01
    assert initial.intercept - 0.89 <= 0.01
  end

  test "value_at 1" do
    initial = Equation.new(5, 3)

    assert Equation.value_at(initial, 2) == 13
  end

  test "value_at 2" do
    initial = Equation.new(0, 20)

    assert Equation.value_at(initial, 1500) == 20
  end

  test "value_at 3" do
    initial = Equation.new(-4, 3)

    assert Equation.value_at(initial, 5) == -17
  end
end
