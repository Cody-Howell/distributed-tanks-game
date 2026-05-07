defmodule Game.Floor do
  alias Game.MathHelpers
  alias Geometry.Equation
  alias Geometry.Point
  defstruct x: [], y: []

  # Call the first if you want to set heights but not the spacing
  def new(:init, yarray, width) when is_number(width) do
    %__MODULE__{x: MathHelpers.get_spaced_values(length(yarray), width), y: yarray}
  end

  # Call the second to initialize both values to something you know
  def new(:init, xarray, yarray) do
    if length(xarray) != length(yarray) do
      {:error, "Length must be the same"}
    else
      %__MODULE__{x: xarray, y: yarray}
    end
  end

  # Call the third to randomly generate something.
  def new(count, width) do
    %__MODULE__{
      x: MathHelpers.get_spaced_values(count, width),
      # Hardcoded values
      y: MathHelpers.get_random_nearby_values(count, 20, 600)
    }
  end

  def is_beneath(%__MODULE__{x: f1, y: f2}, %Geometry.Point{x: x, y: y}) do
    height = get_height_at(%__MODULE__{x: f1, y: f2}, x)
    y <= height
  end

  def get_points(%__MODULE__{x: f1, y: f2}) do
    Enum.map(Enum.zip(f1, f2), fn {x, y} -> Point.new(x, y) end)
  end

  def calculate_explosion(%__MODULE__{x: f1, y: f2}, %Point{x: x1, y: y1}, radius, minHeight) do
    new(
      :init,
      f1,
      Enum.map(Enum.zip(f1, f2), fn {x, y} ->
        cond do
          abs(x - x1) > radius ->
            y

          true ->
            xDis = abs(x - x1)
            yDis = :math.sqrt(:math.pow(radius, 2) - :math.pow(xDis, 2))
            removalHeight = yDis + min(yDis, y - y1)
            removalHeight = max(0, removalHeight)
            max(minHeight, y - removalHeight)
        end
      end)
    )
  end

  def get_height_at(%__MODULE__{x: x, y: y}, x_coord) do
    index = get_index_just_after_x_coord(x, x_coord)

    cond do
      is_nil(index) ->
        # Out of bounds on the right - return last height
        List.last(y)
      true ->
        # Normal interpolation (or clamp to first if x_coord < x[0])
        just_before_x = Enum.at(x, index - 1)
        just_before_y = Enum.at(y, index - 1)
        just_after_x = Enum.at(x, index)
        just_after_y = Enum.at(y, index)

        eq =
          Equation.new(Point.new(just_before_x, just_before_y), Point.new(just_after_x, just_after_y))

        Equation.value_at(eq, x_coord)
    end
  end

  def get_slope_at(%__MODULE__{x: x, y: y}, x_coord) do
    index = get_index_just_after_x_coord(x, x_coord)
    just_before_x = Enum.at(x, index - 1)
    just_before_y = Enum.at(y, index - 1)
    just_after_x = Enum.at(x, index)
    just_after_y = Enum.at(y, index)

    eq =
      Equation.new(Point.new(just_before_x, just_before_y), Point.new(just_after_x, just_after_y))

    eq.slope
  end

  defp get_index_just_after_x_coord(x, find) do
    get_index_just_after_x_coord(x, 1, find)
  end

  defp get_index_just_after_x_coord(x, index, find) do
    cond do
      index >= length(x) ->
        nil

      find <= Enum.at(x, index) ->
        index

      true ->
        get_index_just_after_x_coord(x, index + 1, find)
    end
  end
end
