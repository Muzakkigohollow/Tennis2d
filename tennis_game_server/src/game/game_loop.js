class GameLoop {
    constructor(gameManager, wss) {
        this.gameManager = gameManager;
        this.wss = wss;
        this.interval = null;
        this.tickRate = 60;
        this.tickCount = 0;
    }

    start() {
        console.log('Game loop started');
        this.interval = setInterval(() => {
            this.tick();
        }, 1000 / this.tickRate);
    }

    stop() {
        clearInterval(this.interval);
    }

    tick() {
        this.tickCount += 1;
        this.gameManager.updateAllRooms();

        // Broadcast state for all playing rooms
        for (const [roomId, room] of this.gameManager.rooms) {
            if (room.state === 'PLAYING') {
                const state = room.getState();
                this.wss.broadcastToRoom(roomId, {
                    type: 'GAME_STATE',
                    timestamp: Date.now(),
                    payload: {
                        // Monotonic tick number for interpolation / reconciliation on clients.
                        serverTick: this.tickCount,
                        state: state
                    }
                });
            }
        }
    }
}

module.exports = GameLoop;
