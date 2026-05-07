import { Socket, Channel } from "phoenix";

// Generate a UUID v4 using Math.random()
const generateUUID = () => {
  return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, (c) => {
    const r = (Math.random() * 16) | 0;
    const v = c === 'x' ? r : (r & 0x3) | 0x8;
    return v.toString(16);
  });
};

// Generate or retrieve persistent session token
const getOrCreateSessionToken = () => {
  let sessionToken = sessionStorage.getItem('session_token');
  if (!sessionToken) {
    sessionToken = generateUUID();
    sessionStorage.setItem('session_token', sessionToken);
  }
  return sessionToken;
};

const sessionToken = getOrCreateSessionToken();

/**
 * Phoenix Socket Configuration
 * 
 * The frontend communicates with the backend ONLY through Nginx:
 * - WebSocket: /socket (routes to backend:4000/socket)
 * - HTTP APIs: /api/* (routes to backend:4000/api/*)
 * 
 * This keeps the browser clean and provides a single public entry point.
 * No container names (backend1, backend2, etc.) are exposed to the frontend.
 */
const socket = new Socket("/socket", {
  params: { userId: sessionToken, session_token: sessionToken },
  reconnectAfterMs: (tries) => {
    const delay = Math.min(tries * 50, 5000);
    console.log(`Reconnecting in ${delay}ms (attempt ${tries})`);
    return delay;
  },
  rejoinAfterMs: (tries) => Math.min(tries * 50, 5000),
});

socket.onOpen(() => console.log("✓ Phoenix Socket connected"));
socket.onError((err) => console.error("✗ Phoenix Socket error:", err));
socket.onClose(() => console.log("✗ Phoenix Socket closed"));

console.log('Initiating Phoenix Socket connection...');
socket.connect();

export const joinChannel = (roomId: string, payload: any = {}) => {
  const channel = socket.channel(`room:${roomId}`, { ...payload, session_token: sessionToken });

  channel.join()
    .receive("ok", () => {
      console.log(`Joined room:${roomId}`);
    })
    .receive("error", (err) => {
      console.error(`Failed to join room:${roomId}`, err);
    })
    .receive("timeout", () => {
      console.error(`Join timeout for room:${roomId}`);
    });

  return channel;
};

export const sendMessage = (channel: Channel, body: string) => {
  channel.push("new_message", { body })
    .receive("ok", () => console.log("Message sent"))
    .receive("error", (err) => console.error("Error sending message:", err));
};

export const onMessage = (channel: Channel, callback: (payload: any) => void) => {
  channel.on("new_message", callback);
};

export const leaveChannel = (channel: Channel) => {
  channel.leave()
    .receive("ok", () => console.log("Left channel"))
    .receive("error", (err) => console.error("Error leaving channel:", err));
};

export const getUserId = () => sessionToken;
export const getSessionToken = () => sessionToken;

export default socket;