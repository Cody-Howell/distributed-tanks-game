import React from 'react';
import { useLobbiesWebSocket } from '../hooks/useLobbiesWebSocket';

interface GameSummary {
  id: string;
  status: string;
  players: number;
  winner?: { id: string; username: string };
}

export const LobbiesDebug: React.FC = () => {
  // Use websocket instead of polling - only rerenders when lobbies change
  const { lobbies, games } = useLobbiesWebSocket();

  return (
    <div>
      <h2 style={{ marginTop: 0, color: 'var(--burgundy-600)' }}>Active Lobbies</h2>
      {lobbies.length === 0 ? (
        <p style={{ color: 'var(--burgundy-400)' }}>No active lobbies</p>
      ) : (
        lobbies.map((lobby) => (
          <div
            key={lobby.id}
            style={{
              marginBottom: '15px',
              padding: '10px',
              backgroundColor: '#fff',
              border: '1px solid var(--burgundy-200)',
              borderRadius: '4px',
            }}
          >
            <p style={{ margin: '0 0 8px 0', color: 'var(--burgundy-600)' }}>
              <strong>Lobby:</strong> {lobby.id}
            </p>
            <p style={{ margin: '0 0 8px 0', color: 'var(--burgundy-600)' }}>
              <strong>Players ({lobby.players.length}):</strong>
            </p>
            {lobby.players.length > 0 ? (
              <ul style={{ margin: '5px 0', paddingLeft: '20px', color: 'var(--burgundy-600)' }}>
                {lobby.players.map((player) => (
                  <li key={player.id}>{player.username}</li>
                ))}
              </ul>
            ) : (
              <p style={{ margin: '0', color: 'var(--burgundy-400)', fontSize: '12px' }}>No players</p>
            )}
          </div>
        ))
      )}

      <h2 style={{ marginTop: '20px', color: 'var(--burgundy-600)' }}>Tracked Games</h2>
      {games.length === 0 ? (
        <p style={{ color: 'var(--burgundy-400)' }}>No tracked games</p>
      ) : (
        games.map((game: GameSummary) => (
          <div
            key={game.id}
            style={{
              marginBottom: '15px',
              padding: '10px',
              backgroundColor: '#fff',
              border: '1px solid var(--burgundy-200)',
              borderRadius: '4px',
            }}
          >
            <p style={{ margin: '0 0 8px 0', color: 'var(--burgundy-600)' }}>
              <strong>Game:</strong> {game.id}
            </p>
            <p style={{ margin: '0 0 8px 0', color: 'var(--burgundy-600)' }}>
              <strong>Status:</strong> {game.status}
            </p>
            <p style={{ margin: '0 0 8px 0', color: 'var(--burgundy-600)' }}>
              <strong>Players:</strong> {game.players}
            </p>
            {game.winner ? (
              <p style={{ margin: '0', color: 'var(--burgundy-600)' }}>
                <strong>Winner:</strong> {game.winner.username}
              </p>
            ) : null}
          </div>
        ))
      )}
    </div>
  );
};
