defmodule Geometry.Vector do
  @moduledoc """
  A module for handling 2D vectors.
  """
  defstruct rot: Geometry.Rotation, velocity: 0.0

  @doc """
  Creates a new Vector.
  """
  def new(rot, velocity) do
    %__MODULE__{rot: rot, velocity: velocity}
  end

  @doc """
  Gets the current vector as a point from the origin.
  """
  def get_point(%__MODULE__{rot: rot, velocity: vel}) do
    point = Geometry.Rotation.get_coordinates(rot)
    Geometry.Point.new(point.x * vel, point.y * vel)
  end

  @doc """
  Gets a new vector from a point from the origin.
  """
  def from_point(%Geometry.Point{x: x, y: y}) do
    rot = Geometry.Rotation.point_to(x, y)
    vel = Geometry.Point.distance(0, 0, x, y)

    new(rot, vel)
  end

  @doc """
  Adds vectors by their points and returns a new vector
  """
  def add(%__MODULE__{rot: rot1, velocity: vel1}, %__MODULE__{rot: rot2, velocity: vel2}) do
    point1 = Geometry.Rotation.get_coordinates(rot1)
    point2 = Geometry.Rotation.get_coordinates(rot2)
    mulPoint1 = Geometry.Point.mult(point1, vel1)
    mulPoint2 = Geometry.Point.mult(point2, vel2)
    finalPoint = Geometry.Point.add(mulPoint1, mulPoint2)

    from_point(finalPoint)
  end
end
