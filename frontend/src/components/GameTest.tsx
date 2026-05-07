import { useGameChannel } from '../hooks/useGameChannel';
import { FloorCanvas } from './FloorCanvas';

export const GameTest = () => {
  const { floor, gameState, requestFloor } = useGameChannel('test-game');

  return (
    <div>
      <h3 style={{ marginTop: 0, color: "var(--burgundy-600)" }}>Game State</h3>
      <button onClick={requestFloor} style={{ padding: '8px 15px', backgroundColor: 'var(--burgundy-600)', color: 'white', border: 'none', borderRadius: '4px', cursor: 'pointer' }}>
        Request Game State
      </button>
      {floor && gameState && (
        <>
          <FloorCanvas floor={floor} players={gameState.players} bullets={gameState.bullets} width={1200} height={600} />
          <div style={{ marginTop: '20px' }}>
            <h4 style={{ color: "var(--burgundy-600)" }}>Players ({gameState.players.length})</h4>
            {gameState.players.length === 0 ? (
              <p style={{ color: "var(--burgundy-600)" }}>No players</p>
            ) : (
              <pre style={{ fontSize: '12px', overflow: 'auto', maxHeight: '200px', backgroundColor: 'var(--burgundy-100)', padding: '10px', borderRadius: '4px', color: "var(--burgundy-600)" }}>
                {JSON.stringify(gameState.players, null, 2)}
              </pre>
            )}
            <h4 style={{ color: "var(--burgundy-600)" }}>Bullets ({gameState.bullets.length})</h4>
            {gameState.bullets.length === 0 ? (
              <p style={{ color: "var(--burgundy-600)" }}>No bullets</p>
            ) : (
              <pre style={{ fontSize: '12px', overflow: 'auto', maxHeight: '200px', backgroundColor: 'var(--burgundy-100)', padding: '10px', borderRadius: '4px', color: "var(--burgundy-600)" }}>
                {JSON.stringify(gameState.bullets, null, 2)}
              </pre>
            )}
            <h4 style={{ color: "var(--burgundy-600)" }}>Floor State</h4>
            <pre style={{ fontSize: '12px', overflow: 'auto', maxHeight: '200px', backgroundColor: 'var(--burgundy-100)', padding: '10px', borderRadius: '4px', color: "var(--burgundy-600)" }}>
              {JSON.stringify({ points: gameState.floor.length }, null, 2)}
            </pre>
          </div>
        </>
      )}
    </div>
  );
};
