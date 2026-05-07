defmodule Game.Bullet do
  defstruct vec: Geometry.Vector, pos: Geometry.Point, player_id: nil

  def new(vec, point, player_id \\ nil) do
    %__MODULE__{vec: vec, pos: point, player_id: player_id}
  end

  def tick(%__MODULE__{vec: vec, pos: pos, player_id: player_id}, gravity) do
    newVec = Geometry.Vector.add(vec, gravity)
    vecPoint = Geometry.Vector.get_point(newVec)
    new(newVec, Geometry.Point.add(vecPoint, pos), player_id)
  end
end
