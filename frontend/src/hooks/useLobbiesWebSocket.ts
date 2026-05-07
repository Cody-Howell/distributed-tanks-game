import { useEffect, useRef, useState } from 'react';
import socket from '../phoenix_channel';

interface Player {
  id: string;
  username: string;
}

interface Lobby {
  id: string;
  players: Player[];
}

interface GameSummary {
  id: string;
  status: string;
  players: number;
  winner?: { id: string; username: string };
}

export const useLobbiesWebSocket = () => {
  const lobbiesRef = useRef<Lobby[]>([]);
  const gamesRef = useRef<GameSummary[]>([]);
  const [, setTrigger] = useState(0);

  useEffect(() => {
    const channel = socket.channel("lobbies:all", {});

    const handleLobbiesUpdate = (payload: any) => {
      const newLobbies = payload.lobbies || [];
      if (JSON.stringify(lobbiesRef.current) !== JSON.stringify(newLobbies)) {
        lobbiesRef.current = newLobbies;
        setTrigger(prev => prev + 1);
      }
    };

    const handleGamesUpdate = (payload: any) => {
      const newGames = payload.games || [];
      if (JSON.stringify(gamesRef.current) !== JSON.stringify(newGames)) {
        gamesRef.current = newGames;
        setTrigger(prev => prev + 1);
      }
    };

    channel.join()
      .receive("ok", () => {
        console.log("Joined lobbies channel");
        channel.push("request_lobbies", {})
          .receive("ok", (reply) => {
            console.log("Received lobbies:", reply);
            handleLobbiesUpdate(reply);
          })
          .receive("error", (err) => {
            console.error("Error requesting lobbies:", err);
          });

        channel.push("request_games", {})
          .receive("ok", (reply) => {
            console.log("Received games:", reply);
            handleGamesUpdate(reply);
          })
          .receive("error", (err) => {
            console.error("Error requesting games:", err);
          });
      })
      .receive("error", (err) => {
        console.error("Failed to join lobbies channel", err);
      });

    channel.on("lobbies_updated", handleLobbiesUpdate);
    channel.on("games_updated", handleGamesUpdate);

    return () => {
      channel.off("lobbies_updated");
      channel.off("games_updated");
      channel.leave();
    };
  }, []);

  return {
    lobbies: lobbiesRef.current,
    games: gamesRef.current
  };
};
