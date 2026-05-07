defmodule Geometry.Rotation do
  @moduledoc """
  A module for handling 2D coordinate rotations.
  """
  defstruct angle: 0.0

  @doc """
  Creates a new Rotation with a normalized angle.
  """
  def new(angle) do
    normalize(angle)
  end

  @doc """
  Adjusts the angle, ensuring it stays within 0-359.999... degrees.
  """
  def adjust_angle(%__MODULE__{angle: current_angle}, degrees) do
    internal = current_angle + degrees

    normalize(internal)
  end

  @doc """
  Returns the unit-circle coordinates of the provided circle.
  """
  def get_coordinates(%__MODULE__{angle: angle}) do
    radians = angle * (:math.pi() / 180)

    x = :math.cos(radians)
    y = :math.sin(radians)

    %Geometry.Point{x: Float.round(x, 4), y: Float.round(y, 4)}
  end

  @doc """
  Returns the unit-circle coordinates of the provided circle.
  """
  def flip_x(%__MODULE__{angle: angle}) do
    cond do
      angle < 90  -> normalize(360 - angle)
      angle < 180  -> normalize(180 + (180 - angle))
      angle < 270  -> normalize(180 - (angle - 180))
      true  -> normalize(360 - angle)
    end
  end

  @doc """
  Returns the unit-circle coordinates of the provided circle.
  """
  def flip_y(%__MODULE__{angle: angle}) do
    cond do
      angle < 90  -> normalize(90 + (90 - angle))
      angle < 180  -> normalize(180 - angle)
      angle < 270  -> normalize(270 + (270 - angle))
      true  -> normalize(270 - (angle - 270))
    end
  end

  @doc """
  Returns a Rotation that points to the provided point.
  """
  def point_to(%Geometry.Point{x: x, y: y}) do
    point_to(x, y)
  end

  @doc """
  Returns a Rotation that points to the provided point.
  """
  def point_to(x, y) do
    radian = :math.atan2(y, x)
    angle = radian / :math.pi() * 180

    normalize(angle)
  end

  defp normalize(angle) do
    # This presumes the angle calculated is never absurdly large in either direction
    cond do
      angle < 0 -> %__MODULE__{angle: angle + 360 / 1}
      angle >= 360 -> %__MODULE__{angle: angle - 360 / 1}
      true -> %__MODULE__{angle: angle / 1}
    end
  end
end
