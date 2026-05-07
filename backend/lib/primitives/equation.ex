defmodule Geometry.Equation do
  @moduledoc """
  A module for running calculations.
  """
  defstruct slope: 0.0, intercept: 0.0

  @doc """
  Creates a new Equation.
  """
  def new(%Geometry.Point{x: x1, y: y1}, %Geometry.Point{x: x2, y: y2}) do
    slope = (y2 - y1) / (x2 - x1)
    %__MODULE__{slope: slope, intercept: y1 - x1 * slope}
  end

  def new(slope, intercept) do
    %__MODULE__{slope: slope, intercept: intercept}
  end

  @doc """
  Evaluates at a given X coordinate.
  """
  def value_at(%__MODULE__{slope: slope, intercept: intercept}, x) do
    x * slope + intercept
  end
end
