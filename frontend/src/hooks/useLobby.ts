import { useCallback, useState, useEffect, useRef } from 'react';
import { Channel } from 'phoenix';
import { joinChannel, onMessage } from '../phoenix_channel';
import { useWebSocketData } from './useWebSocketData';

interface Player {
  id: string;
  username: string;
}

export const useLobby = (username: string) => {
  const [lobby, setLobby] = useState<string | null>(() => localStorage.getItem('activeLobby'));
  const [channel, setChannel] = useState<Channel | undefined>();
  const [gameStarted, setGameStarted] = useState<boolean>(() => !!localStorage.getItem('activeGameId'));
  const [gameId, setGameId] = useState<string | null>(() => localStorage.getItem('activeGameId'));
  const [gameCountdown, setGameCountdown] = useState<number | null>(null);
  const joiningRef = useRef(false);

  // Use optimized hook that only updates when players actually change
  const players = useWebSocketData(
    channel,
    "players_updated",
    [] as Player[],
    (payload) => payload.players || []
  );

  // Listen for game_started broadcasts
  useEffect(() => {
    if (!channel) return;

    joiningRef.current = false;

    const handleGameStarted = (payload: any) => {
      console.log('Game started for everyone:', payload);
      setGameId(payload.game_id);
      setGameCountdown(null);
      setGameStarted(true);
      localStorage.setItem('activeGameId', payload.game_id);
    };

    const handleGameCountdown = (payload: any) => {
      console.log('Game countdown:', payload);
      if (payload.game_id) {
        setGameId(payload.game_id);
      }
      setGameCountdown(payload.seconds_remaining);
    };

    const handleDuplicateLogin = (payload: any) => {
      console.log('Duplicate login detected:', payload);
      // You logged in from another location with the same username
      alert(`Your account (${payload.username}) was logged in from another location. This connection will be closed.`);
      // Leave the channel to close the connection
      leave();
    };

    channel.on("game_started", handleGameStarted);
    channel.on("game_countdown", handleGameCountdown);
    channel.on("duplicate_login", handleDuplicateLogin);

    return () => {
      channel.off("game_started");
      channel.off("game_countdown");
      channel.off("duplicate_login");
    };
  }, [channel]);

  const join = useCallback((lobbyId: string) => {
    const normalizedLobby = lobbyId.trim() || 'main';

    if (!username || joiningRef.current || channel) return;

    joiningRef.current = true;

    const chan = joinChannel(normalizedLobby, { username });
    setChannel(chan);
    setLobby(normalizedLobby);
    localStorage.setItem('activeLobby', normalizedLobby);

    // Listen for messages
    onMessage(chan, (payload) => {
      console.log(payload);
    });
  }, [username, channel]);

  useEffect(() => {
    if (!username || !lobby || channel || joiningRef.current) return;
    join(lobby);
  }, [username, lobby, channel, join]);

  const leave = useCallback(() => {
    if (channel) {
      channel.leave();
      setChannel(undefined);
      setLobby(null);
      setGameStarted(false);
      setGameId(null);
      setGameCountdown(null);
      joiningRef.current = false;
      localStorage.removeItem('activeLobby');
      localStorage.removeItem('activeGameId');
    }
  }, [channel]);

  const startGame = useCallback(() => {
    if (channel) {
      const newGameId = `game:${lobby}:${Date.now()}`;
      channel.push("start_game", { game_id: newGameId })
        .receive("ok", () => {
          console.log("Game start message sent");
        })
        .receive("error", (err) => {
          console.error("Error starting game:", err);
        });
    }
  }, [channel, lobby]);

  return { lobby, channel, players, join, leave, startGame, gameStarted, gameId, gameCountdown };
};

