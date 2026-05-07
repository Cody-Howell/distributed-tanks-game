defmodule Geometry.MathHelpersTests do
  use ExUnit.Case
  alias Game.MathHelpers

  test "can initialize array 1" do
    initial = MathHelpers.get_spaced_values(3, 10)

    assert length(initial) == 3
    assert Enum.at(initial, 0) == 0
    assert Enum.at(initial, 1) == 5
    assert Enum.at(initial, 2) == 10
  end

  test "can initialize array 2" do
    initial = MathHelpers.get_spaced_values(4, 10)

    assert length(initial) == 4
    assert Enum.at(initial, 0) == 0
    assert Enum.at(initial, 1) == 3
    assert Enum.at(initial, 2) == 6
    assert Enum.at(initial, 3) == 10
  end

  test "can initialize array 3" do
    initial = MathHelpers.get_spaced_values(5, 10)

    assert length(initial) == 5
    assert Enum.at(initial, 0) == 0
    assert Enum.at(initial, 1) == 2
    assert Enum.at(initial, 2) == 5
    assert Enum.at(initial, 3) == 7
    assert Enum.at(initial, 4) == 10
  end

  test "can clamp" do
    assert MathHelpers.clamp(3, 1, 5) == 3
    assert MathHelpers.clamp(3, 4, 5) == 4
    assert MathHelpers.clamp(3, 1, 2.3) == 2.3
  end

  test "can initialize heights 1" do
    initial = MathHelpers.get_random_nearby_values(3, 10, 1000)

    assert length(initial) == 3
    assert Enum.at(initial, 0) >= 10 == true
    assert Enum.at(initial, 0) <= 1000 == true
    assert Enum.at(initial, 1) >= 10 == true
    assert Enum.at(initial, 1) <= 1000 == true
    assert Enum.at(initial, 2) >= 10 == true
    assert Enum.at(initial, 2) <= 1000 == true
  end

  test "can initialize heights 2" do
    initial = MathHelpers.get_random_nearby_values(5, 10, 1000)

    assert length(initial) == 5
    assert Enum.at(initial, 0) >= 10 == true
    assert Enum.at(initial, 0) <= 1000 == true
    assert Enum.at(initial, 1) >= 10 == true
    assert Enum.at(initial, 1) <= 1000 == true
    assert Enum.at(initial, 2) >= 10 == true
    assert Enum.at(initial, 2) <= 1000 == true
    assert Enum.at(initial, 3) >= 10 == true
    assert Enum.at(initial, 3) <= 1000 == true
    assert Enum.at(initial, 4) >= 10 == true
    assert Enum.at(initial, 4) <= 1000 == true
  end
end
