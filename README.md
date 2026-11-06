# Peer Video Call

Peer-to-peer WebRTC audio, video, and text chat app using `simple-peer`, Browserify, Express, `ws`, and Redis.

## Features
- Auto-assigned display names and automatic WebSocket lobby registration.
- Live peer roster with `Available` / `Busy` status and direct peer ID dialing.
- Explicit call handshake (`Call Target`, `Accept`, `Reject`, `End Call`) with call timer.
- Audio, video, and WebRTC data-channel text chat toggles controlled via `.env`.
- Optional `call.accepted` and `call.ended` webhooks.

## Getting Started

### Run with Docker (recommended)

Using the helper script:

```bash
./scripts/docker.sh build          # Build image
./scripts/docker.sh start          # Start app + Redis (prints Host, Port, URL)
./scripts/docker.sh status         # Show container status and endpoint
./scripts/docker.sh logs           # Follow container logs
./scripts/docker.sh stop           # Stop containers
./scripts/docker.sh delete         # Remove containers, network, volume, and image
```

Custom port or rebuild:

```bash
PORT=8080 ./scripts/docker.sh start --build
```

Or with Docker Compose directly:

```bash
docker compose up -d --build
docker compose down
```

Standalone container without Redis:

```bash
docker build -t peer-calling:latest .
docker run --rm -p 4000:4000 -e REDIS_REQUIRED=false peer-calling:latest
```

### Run locally with Node.js

```bash
npm install
npm start
```

Open `http://localhost:4000` in two browser tabs, select an available peer (or paste their peer ID), and click **Call Target**.

## Configuration (`.env`)

```bash
PORT=4000
REDIS_URL=redis://127.0.0.1:6379
REDIS_REQUIRED=true

ENABLE_AUDIO_CALL=true
ENABLE_VIDEO_CALL=true
ENABLE_TEXT_CHAT=true

CALL_WEBHOOK_URL=https://your-server.example/hooks/peer-call
```

- Docker Compose automatically overrides `REDIS_URL` to `redis://redis:6379` and clears `EXTERNAL_PEER_SERVER_URL` (override with `DOCKER_EXTERNAL_PEER_SERVER_URL` if needed).
- When `CALL_WEBHOOK_URL` is set, the server sends `POST` JSON events for `call.accepted` (`ownerName`, `ownerId`, `peerName`, `peerId`, `acceptedAt`) and `call.ended` (same fields plus `endedAt`, `elapsedMs`, `elapsedSeconds`, `elapsedTime`, `reason`).

## API

```bash
curl "http://localhost:4000/api/peers/by-name?name=Alice"
```

Returns `200` with `{"online":true,"id":"<uuid>","busyState":false}`, or `404` (`peer-not-found`) when offline (pass `allowOffline=1` for `200` `{"online":false,"id":null,"busyState":false}`).

## Project Structure

```text
├── public/               # Static assets served by Express
│   ├── bundle.js         # Browserify output
│   ├── index.html        # UI layout
│   └── styles.css        # Visual design
├── scripts/
│   ├── auto-start-peer.sh
│   └── docker.sh         # Docker lifecycle helper
├── src/
│   └── client.js         # Browser source bundled by Browserify
├── apache-proxy.conf     # Sample Apache reverse proxy config
├── systemd/              # Sample systemd unit
├── Dockerfile
├── docker-compose.yml
├── server.js
└── package.json
```

## Notes
- Run `npm run build` after editing `src/client.js` when running outside Docker.
- WebRTC camera/mic capture requires HTTPS in production (`localhost` works over HTTP for local development).
