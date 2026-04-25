const WebSocket = require('ws');
const uuid = require('uuid');

class WebSocketServer {
  constructor(port, gameManager) {
    this.wss = new WebSocket.Server({ port });
    this.gameManager = gameManager;
    this.clients = new Map(); // playerId -> ws
    this.setupConnectionHandler();
    console.log(`WebSocket server started on port ${port}`);
  }

  setupConnectionHandler() {
    this.wss.on('connection', (ws) => {
      const playerId = uuid.v4();
      this.clients.set(playerId, ws);
      console.log(`New player connected: ${playerId}`);

      ws.on('message', (message) => {
        try {
          const parsed = JSON.parse(message);
          this.handleMessage(playerId, parsed);
        } catch (e) {
          console.error('Invalid message format', e);
        }
      });

      ws.on('close', () => {
        console.log(`Player disconnected: ${playerId}`);
        this.clients.delete(playerId);
        if (this.gameManager && typeof this.gameManager.removePlayer === 'function') {
          this.gameManager.removePlayer(playerId);
        }
      });

      // Send initial connection message
      this.send(playerId, {
        type: 'CONNECTED',
        timestamp: Date.now(),
        payload: {
          playerId: playerId,
          serverVersion: '1.0.0'
        }
      });
    });
  }

  handleMessage(playerId, message) {
    switch (message.type) {
      case 'JOIN_ROOM':
        // For now, auto-match or join specific
        const roomId = this.gameManager.findMatch(playerId);
        this.send(playerId, {
          type: 'ROOM_JOINED',
          timestamp: Date.now(),
          payload: { roomId }
        });
        break;
      case 'PLAYER_INPUT':
        {
          const raw = (message && message.payload) || {};
          const input = {
            moveLeft: !!raw.moveLeft,
            moveRight: !!raw.moveRight,
            jump: !!raw.jump,
            fastFall: !!raw.fastFall,
            dash: !!raw.dash,
            hit: !!raw.hit,
            smash: !!raw.smash,
          };

          if (typeof raw.sequenceNumber === 'number') {
            input.sequenceNumber = raw.sequenceNumber;
          }

          this.gameManager.handleInput(playerId, input);
        }
        break;
      // ... other types
    }
  }

  send(playerId, message) {
    const ws = this.clients.get(playerId);
    if (ws && ws.readyState === WebSocket.OPEN) {
      ws.send(JSON.stringify(message));
    }
  }

  broadcastToRoom(roomId, message) {
    if (this.gameManager) {
      const room = this.gameManager.rooms.get(roomId);
      if (room) {
        const playerIds = Object.keys(room.players);
        for (const pid of playerIds) {
          this.send(pid, message);
        }
      }
    }
  }
}

module.exports = WebSocketServer;
