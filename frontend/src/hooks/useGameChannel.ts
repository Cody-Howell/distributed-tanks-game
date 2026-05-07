import { useEffect, useRef, useState, useCallback } from 'react';
import { Channel } from 'phoenix';
import socket, { getSessionToken } from '../phoenix_channel';

export interface Player {
  id: string;
  username: string;
  angle: number;
  pos: number;
  power: number;
  points: number;
  shoot_timeout: number;
}

export interface Bullet {
  pos: { x: number; y: number };
}

export interface GameState {
  floor: Array<{ x: number; y: number }>;
  players: Player[];
  bullets: Bullet[];
  game_over?: boolean;
  winner?: { id: string; username: string };
}

export const useGameChannel = (gameId?: string | null, username?: string) => {
  const channelRef = useRef<Channel | null>(null);
  const [gameState, setGameState] = useState<GameState | null>(null);

  useEffect(() => {
    if (!gameId) {
      channelRef.current = null;
      setGameState(null);
      return;
    }

    // Ensure gameId doesn't have the "game:" prefix already (it comes from useLobby with prefix)
    const channelName = gameId.startsWith('game:') ? gameId : `game:${gameId}`;
    const params = username ? { username, session_token: getSessionToken() } : {};
    const channel = socket.channel(channelName, params);
    channelRef.current = channel;

    channel
      .join()
      .receive('ok', () => {
        console.log('Joined game channel successfully:', channelName);
      })
      .receive('error', (resp) => {
        console.error('Unable to join game channel', resp);
      });

    // Listen for game state updates from the server
    channel.on('game_state_update', (payload) => {
      console.log('Received game state update');
      setGameState({
        floor: payload.floor || [],
        players: payload.players || [],
        bullets: payload.bullets || [],
        game_over: payload.game_over,
        winner: payload.winner
      });
    });

    return () => {
      if (channel) {
        channel.leave();
      }
      channelRef.current = null;
    };
  }, [gameId, username]);

  const requestFloor = useCallback(() => {
    console.log('requestFloor called, channelRef.current:', !!channelRef.current);
    if (channelRef.current) {
      console.log('Pushing request_floor...');
      channelRef.current
        .push('request_floor', {})
        .receive('ok', (resp) => {
          console.log('Game state received:', resp);
          setGameState({
            floor: resp.floor || [],
            players: resp.players || [],
            bullets: resp.bullets || [],
            game_over: resp.game_over,
            winner: resp.winner
          });
        })
        .receive('error', (err) => {
          console.error('Error requesting game state:', err);
        });
    } else {
      console.error('Channel not available when requesting floor');
    }
  }, []);

  const sendPlayerAction = useCallback((tiltAction: number, moveAction: number, powerAction: number = 0) => {
    if (channelRef.current) {
      channelRef.current
        .push('player_move', { tilt_action: tiltAction, move_action: moveAction, power_action: powerAction })
        .receive('ok', () => {
          console.log('Player action sent - tilt:', tiltAction, 'move:', moveAction, 'power:', powerAction);
        })
        .receive('error', (err) => {
          console.error('Error sending player action:', err);
        });
    }
  }, []);

  const sendPlayerShoot = useCallback(() => {
    if (channelRef.current) {
      channelRef.current
        .push('player_shoot', {})
        .receive('ok', () => {
          console.log('Player shoot action sent');
        })
        .receive('error', (err) => {
          console.error('Error sending shoot action:', err);
        });
    }
  }, []);

  const leaveGame = useCallback(() => {
    if (channelRef.current) {
      channelRef.current.push('leave_game', {});
      channelRef.current.leave();
      channelRef.current = null;
    }
  }, []);

  // For backward compatibility
  const floor = gameState?.floor || null;

  return { floor, gameState, requestFloor, sendPlayerAction, sendPlayerShoot, leaveGame };
};
