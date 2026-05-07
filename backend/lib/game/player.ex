defmodule Game.Player do
  defstruct id: nil, username: "", session_token: "", angle: Geometry.Rotation.new(90), pos: 20, power: 10, shoot_timeout: 0, points: 0

  def new(username, angle, pos, power \\ 10, session_token \\ nil) do
    %__MODULE__{
      id: generate_player_id(),
      username: username,
      session_token: session_token || "",
      angle: Geometry.Rotation.new(angle),
      pos: pos,
      power: power,
      shoot_timeout: 0,
      points: 0
    }
  end

  @doc """
  Pass in -1 for left (tilt or move), 0 for no action, and 1 for right (tilt or move).
  max_right is the width of the screen. Later we will pass in the floor and disallow moving up
  certain steepness of slopes.
  Returns {updated_player, bullet_or_nil}
  """
  def take_action(%__MODULE__{angle: angle, pos: pos, power: power, shoot_timeout: timeout} = player, tilt_action, move_action, power_action, shoot_action, max_right, floor) do
    # Decrement timeout each tick
    new_timeout = max(timeout - 1, 0)

    # Some hardcoded values here we will adjust once we can play
    new_angle = cond do
      tilt_action > 0 -> Game.MathHelpers.clamp(angle.angle + 4.3, 10, 170) # These are intentionally a weird number
      tilt_action < 0 -> Game.MathHelpers.clamp(angle.angle - 4.3, 10, 170)
      true -> angle.angle
    end
    new_pos = cond do
      move_action > 0 -> Game.MathHelpers.clamp(pos + 4.3, 0, max_right)
      move_action < 0 -> Game.MathHelpers.clamp(pos - 4.3, 0, max_right)
      true -> pos
    end
    new_power = cond do
      power_action > 0 -> Game.MathHelpers.clamp(power + 1, 1, 30)
      power_action < 0 -> Game.MathHelpers.clamp(power - 1, 1, 30)
      true -> power
    end

    # Handle shooting - can only shoot if timeout is 0
    {shoot_timeout, bullet} = if shoot_action > 0 and new_timeout == 0 do
      player_for_bullet = %{player | angle: Geometry.Rotation.new(new_angle), pos: new_pos, power: new_power, shoot_timeout: 0}
      new_bullet = fire_bullet(player_for_bullet, floor)
      {30, new_bullet}  # 30 tick cooldown
    else
      {new_timeout, nil}
    end

    updated_player = %{player | angle: Geometry.Rotation.new(new_angle), pos: new_pos, power: new_power, shoot_timeout: shoot_timeout}
    {updated_player, bullet}
  end

  def fire_bullet(%__MODULE__{angle: angle, pos: player_pos, power: power, id: player_id}, floor) do
    # Get the height of the floor at the player's position
    height = Game.Floor.get_height_at(floor, player_pos)
    # Create the center point at the player's feet on the floor
    center = Geometry.Point.new(player_pos, height)
    # Create a vector pointing from the center outward by 15 units at the barrel angle
    barrel_offset = Geometry.Vector.new(angle, 15)
    # Get the point representation of this vector and add it to center
    barrel_point = Geometry.Point.add(center, Geometry.Vector.get_point(barrel_offset))
    # Create a velocity vector based on angle and power
    bullet_velocity = Geometry.Vector.new(angle, power)
    # Create and return the bullet with the player_id
    Game.Bullet.new(bullet_velocity, barrel_point, player_id)
  end

  defp generate_player_id do
    <<a::32, b::16, c::16, d::16, e::48>> = :crypto.strong_rand_bytes(16)
    versioned_time_hi = :erlang.bor(:erlang.band(c, 0x0FFF), 0x4000)
    variant_clock_seq = :erlang.bor(:erlang.band(d, 0x3FFF), 0x8000)

    :io_lib.format(
      "~8.16.0b-~4.16.0b-~4.16.0b-~4.16.0b-~12.16.0b",
      [a, b, versioned_time_hi, variant_clock_seq, e]
    )
    |> IO.iodata_to_binary()
  end
end
