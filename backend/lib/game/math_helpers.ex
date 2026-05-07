defmodule Game.MathHelpers do
  @doc """
  Get spaced out X values across a given section. Count is the number of points and
  Max is the max X value.
  """
  def get_spaced_values(count, max) do
    spacing = max / (count - 1)
    localSum = spacing
    get_spaced_values(spacing, localSum, [0], max)
  end

  defp get_spaced_values(_, localSum, array, max) when localSum > max do
    Enum.reverse(array)
  end

  defp get_spaced_values(spacing, localSum, array, count) do
    get_spaced_values(spacing, localSum + spacing, [trunc(:math.floor(localSum)) | array], count)
  end

  # break
  @doc """
  Get a number of Y-values (count many) with a global minimum and maximum and get random nearby values
  for a smooth curve.
  """
  def get_random_nearby_values(count, min, max) do
    average = min + max / 2
    start = average + Enum.random(min..max) / 3
    get_random_nearby_values(min, max, start, 0.0, [start], 1, count)
  end


  defp get_random_nearby_values(_, _, _, _, array, count, maxCount) when count >= maxCount do
    Enum.reverse(array)
  end

  defp get_random_nearby_values(min, max, currentHeight, currentDirection, array, count, maxCount) do
    # hardcoded values
    currentDirection = clamp(currentDirection + (:rand.uniform_real() - 0.5) * 12, -20, 20)
    currentDirection = if currentHeight == max, do: -1, else: currentDirection
    currentDirection = if currentHeight == min, do: 1, else: currentDirection
    currentHeight = clamp(currentHeight + currentDirection, min, max)

    get_random_nearby_values(
      min,
      max,
      currentHeight,
      currentDirection,
      [trunc(:math.floor(currentHeight)) | array],
      count + 1,
      maxCount
    )
  end

  def clamp(value, min, max) do
    cond do
      value < min -> min
      value > max -> max
      true -> value
    end
  end
end
