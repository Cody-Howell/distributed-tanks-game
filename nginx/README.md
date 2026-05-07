# Nginx Reverse Proxy & Load Balancer

Simple reverse proxy and load balancer for the React frontend and backend nodes with Phoenix Channels support.

## Routes

- **`/health`** → Health check endpoint (used by Docker)
- **`/`** → React frontend (Vite dev server)
- **`/api/`** → Backend API (load balanced across backend nodes)
- **`/socket/`** → Phoenix Channels websockets (for real-time multiplayer)

## How to Use in Your React/Elixir Code

**For API calls in React:**
```javascript
fetch("/api/your-endpoint")
```

**For Phoenix Channels in React:**
```javascript
import { Socket } from "phoenix"

const socket = new Socket("/socket", { 
  params: { username: "player-name" } 
})
socket.connect()
```

## Key Features

- **Load Balancing:** Distributes requests across backend1 and backend2
- **Failure Handling:** Automatically routes around dead backends (max_fails=3, fail_timeout=10s)
- **Websocket Support:** Full upgrade header support for `/socket/` with extended timeouts
- **Health Checks:** `/health` endpoint for container orchestration

## Direct Access (for debugging)

- Backend 1: http://localhost:4000
- Backend 2: http://localhost:4001
- Frontend: http://localhost:5173

## What This Solves

This Nginx setup provides:
- ✅ Single public entry point (http://localhost)
- ✅ Load balancing between backend nodes
- ✅ Websocket support for real-time multiplayer
- ✅ Dead node detection and bypass
- ✅ Reconnect can land on another backend

**What you still need to implement in your backend:**
- Session recovery after refresh
- Lobby recovery after node crash
- Player restoration on reconnect
- Cross-client consistency

