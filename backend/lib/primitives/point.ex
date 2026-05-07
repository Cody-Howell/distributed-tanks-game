defmodule Geometry.Point do
  @moduledoc """
  A module for handling 2D floating points.
  """
  defstruct x: 0.0, y: 0.0


  @doc """
  Creates a new Point.
  """
  def new(x, y) do
    %__MODULE__{x: x, y: y}
  end

  @doc """
  Calculates the distance between points.
  """
  def distance(%__MODULE__{x: x1, y: y1}, %__MODULE__{x: x2, y: y2}) do
    distance(x1, y1, x2, y2)
  end

  @doc """
  Calculates the distance between points.
  """
  def distance(x1, y1, x2, y2) do
    :math.sqrt(:math.pow(x1 - x2, 2) + :math.pow(y1 - y2, 2))
  end

  @doc """
  Adds the two points together pointwise.
  """
  def add(%__MODULE__{x: x1, y: y1}, %__MODULE__{x: x2, y: y2}) do
    %__MODULE__{x: x1 + x2, y: y1 + y2}
  end

  @doc """
  Multiples each coordinate with a number.
  """
  def mult(%__MODULE__{x: x1, y: y1}, scalar) do
    %__MODULE__{x: x1 * scalar, y: y1 * scalar}
  end
end
