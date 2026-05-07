import { useState, useEffect, useRef } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { useUsername } from '../hooks/useUsername';
import { useLobby } from '../hooks/useLobby';
import { useGameChannel } from '../hooks/useGameChannel';
import { UsernameScreen } from '../components/UsernameScreen';
import { LobbyScreen } from '../components/LobbyScreen';
import { FloorCanvas } from '../components/FloorCanvas';
import { getWinner } from '../utils/gameUtils';

const Nav = () => (
  <nav className="nav-primary" style={{ marginBottom: '20px' }}>
    <Link to="/" style={{ marginRight: '20px' }}>Home</Link>
    <Link to="/admin">Admin</Link>
  </nav>
);

export default function Home() {
  const navigate = useNavigate();
  const { username, hasUsername, setNewUsername, changeUsername } = useUsername();
  const { lobby, players, join, leave, startGame, gameStarted, gameId, gameCountdown } = useLobby(username);
  const { floor, gameState, requestFloor, sendPlayerAction, sendPlayerShoot, leaveGame } = useGameChannel(gameId, username);
  const [inputUsername, setInputUsername] = useState('');
  const keysPressed = useRef<Set<string>>(new Set());

  const handleLeave = () => {
    leaveGame();
    leave();
  };

  const handleWinnerScreenClose = () => {
    handleLeave();
    navigate('/');
  };

  // Calculate actions based on current keys pressed
  const calculateActions = () => {
    const moveAction = keysPressed.current.has('d') ? 1 : keysPressed.current.has('a') ? -1 : 0;
    const tiltAction = keysPressed.current.has('arrowright') ? -1 : keysPressed.current.has('arrowleft') ? 1 : 0;
    const powerAction = keysPressed.current.has('arrowup') ? 1 : keysPressed.current.has('arrowdown') ? -1 : 0;
    return { moveAction, tiltAction, powerAction };
  };

  // Handle keyboard input - just track which keys are pressed
  useEffect(() => {
    const handleKeyDown = (e: KeyboardEvent) => {
      if (gameStarted) {
        const key = e.key.toLowerCase();
        if (key === ' ') {
          e.preventDefault();
          keysPressed.current.add(key);
        } else if (key === 'a' || key === 'd' || key === 'arrowleft' || key === 'arrowright' || key === 'arrowup' || key === 'arrowdown') {
          keysPressed.current.add(key);
        }
      }
    };

    const handleKeyUp = (e: KeyboardEvent) => {
      if (gameStarted) {
        const key = e.key.toLowerCase();
        if (key === ' ' || key === 'a' || key === 'd' || key === 'arrowleft' || key === 'arrowright' || key === 'arrowup' || key === 'arrowdown') {
          keysPressed.current.delete(key);
        }
      }
    };

    window.addEventListener('keydown', handleKeyDown);
    window.addEventListener('keyup', handleKeyUp);

    return () => {
      window.removeEventListener('keydown', handleKeyDown);
      window.removeEventListener('keyup', handleKeyUp);
    };
  }, [gameStarted]);

  // Request floor when game starts
  useEffect(() => {
    console.log('Checking game start condition:', { gameStarted, gameId });
    if (gameStarted && gameId) {
      console.log('Game started - requesting floor');
      requestFloor();
    }
  }, [gameStarted, gameId, requestFloor]);

  // Poll for game updates every 100ms (1/10th second)
  useEffect(() => {
    if (!gameStarted || !gameId || gameState?.game_over) return;

    const interval = setInterval(() => {
      // Send player actions based on current keys pressed
      const { moveAction, tiltAction, powerAction } = calculateActions();
      sendPlayerAction(tiltAction, moveAction, powerAction);

      // Handle shoot if space is pressed
      if (keysPressed.current.has(' ')) {
        sendPlayerShoot();
      }

      // Request floor update
      requestFloor();
    }, 100);

    return () => clearInterval(interval);
  }, [gameStarted, gameId, gameState?.game_over, requestFloor, sendPlayerAction, sendPlayerShoot]);

  if (!hasUsername) {
    return (
      <div className="App">
        <Nav />
        <UsernameScreen
          username={inputUsername}
          onUsernameChange={(e) => setInputUsername(e.target.value)}
          onSubmit={(e) => {
            e.preventDefault();
            setNewUsername(inputUsername);
            setInputUsername('');
          }}
        />
      </div>
    );
  }

  // Show winner screen if game is over
  if (gameState?.game_over) {
    const winner = getWinner(gameState);
    return (
      <div className="game-container">
        <Nav />
        <div style={{ 
          padding: '20px', 
          display: 'flex', 
          flexDirection: 'column', 
          alignItems: 'center', 
          justifyContent: 'center',
          minHeight: '400px'
        }}>
          <h1 style={{ color: 'var(--burgundy-600)', fontSize: '48px', marginBottom: '20px' }}>🎉 Game Over! 🎉</h1>
          {winner ? (
            <>
              <h2 style={{ color: 'var(--burgundy-500)', fontSize: '32px', marginBottom: '10px' }}>
                Winner: {winner.username}
              </h2>
              <p style={{ color: 'var(--burgundy-400)', fontSize: '18px', marginBottom: '30px' }}>
                Congratulations! 🏆
              </p>
            </>
          ) : (
            <p style={{ color: 'var(--burgundy-500)', fontSize: '18px', marginBottom: '30px' }}>
              Game has ended.
            </p>
          )}
          <button
            onClick={handleWinnerScreenClose}
            className="btn-primary"
            style={{ marginTop: '20px', padding: '12px 24px', fontSize: '16px' }}
          >
            Return to Lobby
          </button>
        </div>
      </div>
    );
  }

  if (gameStarted && floor) {
    // Find current player's debug info
    const currentPlayer = gameState?.players.find(p => p.username === username);
    const debugInfo = currentPlayer ? {
      angle: currentPlayer.angle,
      power: currentPlayer.power,
      canShoot: currentPlayer.shoot_timeout === 0
    } : null;

    return (
      <div className="game-container">
        <Nav />
        <div style={{ padding: '20px' }}>
          <h1 style={{ color: 'var(--burgundy-600)' }}>Game</h1>
          <div className="floor-canvas">
            <FloorCanvas 
              floor={floor} 
              players={gameState?.players || []}
              bullets={gameState?.bullets || []}
              height={600}
              debugInfo={debugInfo}
            />
          </div>
          <div style={{ marginTop: '20px' }}>
            <h3 style={{ color: 'var(--burgundy-600)', marginTop: 0 }}>Leaderboard</h3>
            <table style={{ width: '100%', borderCollapse: 'collapse', color: 'var(--burgundy-600)' }}>
              <thead>
                <tr style={{ borderBottom: '2px solid var(--burgundy-400)' }}>
                  <th style={{ padding: '8px', textAlign: 'left' }}>Player</th>
                  <th style={{ padding: '8px', textAlign: 'right' }}>Score</th>
                </tr>
              </thead>
              <tbody>
                {gameState?.players
                  .sort((a, b) => (b.points || 0) - (a.points || 0))
                  .map((p) => (
                    <tr key={p.id} style={{ borderBottom: '1px solid var(--burgundy-200)' }}>
                      <td style={{ padding: '8px' }}>{p.username}</td>
                      <td style={{ padding: '8px', textAlign: 'right' }}>{(p.points || 0).toFixed(1)}</td>
                    </tr>
                  ))}
              </tbody>
            </table>
          </div>
          <button
            onClick={handleLeave}
            className="btn-danger"
            style={{ marginTop: '20px' }}
          >
            Leave Game
          </button>
        </div>
      </div>
    );
  }

  if (gameStarted) {
    return (
      <div className="game-container">
        <Nav />
        <div style={{ padding: '20px' }}>
          <h1 style={{ color: 'var(--burgundy-600)' }}>Game Starting...</h1>
          <p style={{ color: 'var(--burgundy-500)', fontSize: '14px' }}>Game ID: {gameId}</p>
          <p>Waiting for game data... gameState: {JSON.stringify({ floor: floor?.length, players: gameState?.players.length })}</p>
          <button
            onClick={handleLeave}
            className="btn-danger"
            style={{ marginTop: '20px' }}
          >
            Leave Game
          </button>
        </div>
      </div>
    );
  }

  return (
    <div className="App">
      <Nav />
      <LobbyScreen
        username={username}
        lobby={lobby}
        players={players}
        gameCountdown={gameCountdown}
        onJoin={join}
        onLeave={handleLeave}
        onChangeUsername={changeUsername}
        onStartGame={startGame}
      />
    </div>
 );
}
