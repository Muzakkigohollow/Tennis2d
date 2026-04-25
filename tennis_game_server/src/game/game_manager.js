const GameRoom = require('./game_room');
const uuid = require('uuid');

class GameManager {
    constructor() {
        this.rooms = new Map(); // roomId -> GameRoom
        this.players = new Map(); // playerId -> roomId
    }

    createRoom() {
        const roomId = uuid.v4();
        const room = new GameRoom(roomId);
        this.rooms.set(roomId, room);
        console.log(`Created room ${roomId}`);
        return roomId;
    }

    joinRoom(playerId, roomId) {
        const room = this.rooms.get(roomId);
        if (!room) return false;

        if (room.addPlayer(playerId)) {
            this.players.set(playerId, roomId);
            console.log(`Player ${playerId} joined room ${roomId}`);
            return true;
        }
        return false;
    }

    findMatch(playerId) {
        // Simple matchmaking: find first non-full room
        for (const [id, room] of this.rooms) {
            if (Object.keys(room.players).length < 2) {
                this.joinRoom(playerId, id);
                return id;
            }
        }
        // No room found, create one
        const newRoomId = this.createRoom();
        this.joinRoom(playerId, newRoomId);
        return newRoomId;
    }

    handleInput(playerId, input) {
        const roomId = this.players.get(playerId);
        if (!roomId) return;
        const room = this.rooms.get(roomId);
        if (room) room.handleInput(playerId, input);
    }

    removePlayer(playerId) {
        const roomId = this.players.get(playerId);
        if (!roomId) return;

        const room = this.rooms.get(roomId);
        this.players.delete(playerId);

        if (room) {
            if (typeof room.removePlayer === 'function') {
                room.removePlayer(playerId);
            }

            if (Object.keys(room.players).length === 0) {
                this.rooms.delete(roomId);
                console.log(`Removed empty room ${roomId}`);
            }
        }
    }

    updateAllRooms() {
        for (const room of this.rooms.values()) {
            room.update();
            // TODO: Broadcast state
        }
    }
}

module.exports = GameManager;
