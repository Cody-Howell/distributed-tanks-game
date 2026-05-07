import type { GameState } from '../hooks/useGameChannel';

/**
 * Gets the winner from the game state if the game is over
 * @param gameState - The current game state
 * @returns The winner object {id, username} or null if no winner
 */
export const getWinner = (gameState: GameState | null): { id: string; username: string } | null => {
  if (!gameState || !gameState.game_over || !gameState.winner) {
    return null;
  }
  return gameState.winner;
};
