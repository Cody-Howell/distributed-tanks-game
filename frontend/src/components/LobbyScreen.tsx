import React from 'react';

interface Player {
  id: string;
  username: string;
}

interface LobbyScreenProps {
  username: string;
  lobby: string | null;
  players: Player[];
  gameCountdown: number | null;
  onJoin: (lobbyId: string) => void;
  onLeave: () => void;
  onChangeUsername: () => void;
  onStartGame: () => void;
}

const inputStyle = { 
  padding: '8px', 
  border: '1px solid var(--burgundy-200)', 
  borderRadius: '4px',
  backgroundColor: 'white',
  color: 'var(--burgundy-600)'
};

export const LobbyScreen: React.FC<LobbyScreenProps> = ({ 
  username, lobby, players, gameCountdown, onJoin, onLeave, onChangeUsername, onStartGame
}) => {
  const [lobbyInput, setLobbyInput] = React.useState('main');

  return (
    <div style={{ padding: '20px', maxWidth: '600px', margin: '0 auto' }}>
      <div style={{ marginBottom: '20px', padding: '15px', backgroundColor: 'var(--burgundy-50)', borderRadius: '4px', border: '1px solid var(--burgundy-200)' }}>
        <label style={{ color: 'var(--burgundy-600)', fontWeight: 'bold' }}>Username: </label>
        <input
          type="text"
          placeholder={username}
          disabled
          style={{ ...inputStyle, marginRight: '10px', backgroundColor: 'var(--burgundy-100)' }}
        />
        <button onClick={onChangeUsername} className="btn-secondary">
          Change
        </button>
      </div>

      <h1 style={{ color: 'var(--burgundy-600)', textAlign: 'center' }}>Lobby</h1>

      {!lobby ? (
        <div style={{ textAlign: 'center' }}>
          <div style={{ marginBottom: '12px' }}>
            <label style={{ color: 'var(--burgundy-600)', fontWeight: 'bold', marginRight: '8px' }}>Lobby:</label>
            <input
              type="text"
              value={lobbyInput}
              onChange={(e) => setLobbyInput(e.target.value)}
              maxLength={10}
              style={inputStyle}
              placeholder="main"
            />
          </div>

          <button onClick={() => onJoin(lobbyInput.trim() || 'main')} className="btn-primary" style={{ fontSize: '16px', padding: '12px 24px' }}>
            Join Lobby
          </button>
        </div>
      ) : (
        <div>
          <p style={{ color: 'var(--burgundy-500)', fontSize: '16px', marginBottom: '20px' }}>
            <strong>In Lobby:</strong> <span style={{ backgroundColor: 'var(--burgundy-100)', color: 'var(--burgundy-600)', padding: '4px 8px', borderRadius: '4px' }}>{lobby}</span>
          </p>
          <div className="card" style={{ backgroundColor: 'var(--burgundy-50)', borderLeft: '3px solid var(--burgundy-300)' }}>
            <h3 style={{ color: 'var(--burgundy-600)', marginTop: 0 }}>Players ({players.length})</h3>
            {players.length > 0 ? (
              <ul style={{ margin: '0', paddingLeft: '20px' }}>
                {players.map((p) => (
                  <li key={p.id} style={{ color: 'var(--burgundy-600)', marginBottom: '8px' }}>
                    <span className="badge badge-primary">{p.username}</span>
                  </li>
                ))}
              </ul>
            ) : (
              <p style={{ color: 'var(--burgundy-400)' }}>No players yet...</p>
            )}
          </div>
          {gameCountdown !== null ? (
            <div
              style={{
                marginTop: '16px',
                padding: '12px',
                textAlign: 'center',
                backgroundColor: 'var(--burgundy-100)',
                border: '1px solid var(--burgundy-300)',
                borderRadius: '4px',
                color: 'var(--burgundy-600)',
                fontWeight: 'bold'
              }}
            >
              Game starts in {gameCountdown}...
            </div>
          ) : null}
          <div style={{ display: 'flex', gap: '10px', marginTop: '20px', justifyContent: 'center' }}>
            <button onClick={onStartGame} className="btn-primary" disabled={gameCountdown !== null}>
              Start Game
            </button>
            <button onClick={onLeave} className="btn-danger">
              Leave Lobby
            </button>
          </div>
        </div>
      )}
    </div>
  );
};
