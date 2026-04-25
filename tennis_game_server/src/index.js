require('dotenv').config();
const WebSocketServer = require('./server/websocket_server');
const GameManager = require('./game/game_manager');
const GameLoop = require('./game/game_loop');

const PORT = process.env.PORT || 3000;

try {
    const gameManager = new GameManager();
    const wss = new WebSocketServer(PORT, gameManager);

    const gameLoop = new GameLoop(gameManager, wss);
    gameLoop.start();

} catch (error) {
    console.error('Failed to start server:', error);
}
