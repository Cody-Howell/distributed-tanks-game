defmodule Game.Game do
  defstruct floor: Game.Floor, players: [], bullets: [], game_over: false, winner: nil

  def new(floor, playerList, bulletList) do
    %__MODULE__{floor: floor, players: playerList, bullets: bulletList, game_over: false, winner: nil}
  end

  def add_player(%__MODULE__{players: players} = game, player) do
    # Ensure player has a random spawn position if they're at the default position
    player_with_spawn =
      if player.pos == 20 do
        spawn_pos = get_random_spawn_position(game.floor)
        %{player | pos: spawn_pos}
      else
        player
      end
    %{game | players: [player_with_spawn | players]}
  end

  def attach_session(%__MODULE__{} = game, username, session_token) do
    # First try to find by session_token (same reconnection)
    case get_player_by_session_token(game, session_token) do
      player when not is_nil(player) ->
        updated_player = %{player | username: username, session_token: session_token}
        {update_player(game, session_token, updated_player), player.id}

      nil ->
        # If not found by session_token, check if a player with this username already exists
        # This handles the case where someone rejoins with a new session_token
        case get_player_by_username(game, username) do
          existing_player when not is_nil(existing_player) ->
            # Found existing player by username - take control with new session_token
            updated_player = %{existing_player | session_token: session_token}
            {update_player(game, existing_player.session_token, updated_player), existing_player.id}

          nil ->
            # No existing player found - create new one
            # Position will be randomized by add_player
            player = Game.Player.new(username, 90, 20, 10, session_token)
            {add_player(game, player), player.id}
        end
    end
  end

  def remove_player(%__MODULE__{players: players} = game, session_token) do
    new_players = Enum.filter(players, fn player -> player.session_token != session_token end)
    %{game | players: new_players}
  end

  def player_take_action(%__MODULE__{floor: floor} = game, session_token, tilt_action, move_action, power_action \\ 0, shoot_action \\ 0) do
    case get_player_by_session_token(game, session_token) do
      nil ->
        game

      player ->
        max_right = floor.x |> Enum.max()
        {updated_player, bullet} = Game.Player.take_action(player, tilt_action, move_action, power_action, shoot_action, max_right, floor)
        game = update_player(game, session_token, updated_player)

        # Add bullet to game if one was fired
        if bullet do
          %{game | bullets: [bullet | game.bullets]}
        else
          game
        end
    end
  end

  def get_player_by_session_token(%__MODULE__{players: players}, session_token) do
    Enum.find(players, fn player -> player.session_token == session_token end)
  end

  def get_player_by_session_token_public(%__MODULE__{players: players}, session_token) do
    Enum.find(players, fn player -> player.session_token == session_token end)
  end

  def get_player_by_username(%__MODULE__{players: players}, username) do
    Enum.find(players, fn player -> player.username == username end)
  end

  defp update_player(%__MODULE__{players: players} = game, session_token, updated_player) do
    new_players = Enum.map(players, fn player ->
      if player.session_token == session_token, do: updated_player, else: player
    end)
    %{game | players: new_players}
  end



  def get_game_state(%__MODULE__{floor: floor, players: players, bullets: bullets, game_over: game_over, winner: winner}) do
    %{
      floor: %{
        x: floor.x,
        y: floor.y,
        points: Game.Floor.get_points(floor)
      },
      players: Enum.map(players, fn player ->
        %{
          id: player.id,
          username: player.username,
          angle: player.angle.angle,
          pos: player.pos,
          power: player.power,
          points: player.points,
          shoot_timeout: player.shoot_timeout
        }
      end),
      bullets: Enum.map(bullets, fn bullet ->
        %{
          pos: %{x: bullet.pos.x, y: bullet.pos.y}
        }
      end),
      game_over: game_over,
      winner: winner
    }
  end

  def tick_bullets(%__MODULE__{floor: floor, bullets: bullets, players: players} = game) do
    gravity = Geometry.Vector.new(Geometry.Rotation.new(270), 0.5)

    ticked_bullets = Enum.map(bullets, fn bullet ->
      Game.Bullet.tick(bullet, gravity)
    end)

    # Remove bullets that are out of bounds
    min_x = floor.x |> Enum.min()
    max_x = floor.x |> Enum.max()

    # Separate bullets that hit the floor from those that are still valid
    {bullets_that_exploded, remaining_bullets} = Enum.split_with(ticked_bullets, fn bullet ->
      Game.Floor.is_beneath(floor, bullet.pos)
    end)

    # Filter out bullets completely out of bounds
    valid_bullets = Enum.filter(remaining_bullets, fn bullet ->
      bullet.pos.y >= 0 and bullet.pos.x >= min_x and bullet.pos.x <= max_x
    end)

    # Apply explosions for bullets that hit the floor and award points
    explosion_radius = 50  # 40px radius + 10px buffer

    {updated_floor, updated_players} =
      Enum.reduce(bullets_that_exploded, {floor, players}, fn bullet, {acc_floor, acc_players} ->
        # Calculate explosion
        new_floor = Game.Floor.calculate_explosion(acc_floor, bullet.pos, 40, 20)

        # Find players hit by this explosion
        hit_players = Enum.filter(acc_players, fn player ->
          # Get distance from explosion center to player
          player_floor_height = Game.Floor.get_height_at(acc_floor, player.pos)
          distance = :math.sqrt(
            :math.pow(player.pos - bullet.pos.x, 2) +
            :math.pow(player_floor_height - bullet.pos.y, 2)
          )
          distance <= explosion_radius and player.id != bullet.player_id
        end)

        # Award points to the shooting player
        hit_count = length(hit_players) * 10
        new_players =
          if hit_count > 0 do
            Enum.map(acc_players, fn player ->
              if player.id == bullet.player_id do
                %{player | points: player.points + hit_count}
              else
                player
              end
            end)
          else
            acc_players
          end

        {new_floor, new_players}
      end)

    %{game | bullets: valid_bullets, floor: updated_floor, players: updated_players}
  end

  def tick_all_players(%__MODULE__{players: players} = game) do
    updated_players = Enum.map(players, fn player ->
      %{player | points: player.points + 0.1}
    end)
    %{game | players: updated_players}
  end

  def tick_all_player_timeouts(%__MODULE__{players: players} = game) do
    updated_players = Enum.map(players, fn player ->
      %{player | shoot_timeout: max(player.shoot_timeout - 1, 0)}
    end)
    %{game | players: updated_players}
  end

  @doc """
  Generate a random spawn position on the map based on floor width.
  Returns a random x position between 0 and the maximum floor x value.
  """
  defp get_random_spawn_position(%Game.Floor{x: x_coords}) when is_list(x_coords) and length(x_coords) > 0 do
    min_x = Enum.min(x_coords)
    max_x = Enum.max(x_coords)
    range = max_x - min_x
    min_x + :rand.uniform() * range |> trunc()
  end

  defp get_random_spawn_position(_), do: 20  # Fallback to default if floor data is invalid
end
