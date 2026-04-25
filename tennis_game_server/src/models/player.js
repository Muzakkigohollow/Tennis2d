const { COURT_WIDTH, PLAYER_CENTER_Y, PLAYER_STATE_NORMAL } = require('../utils/constants');

class Player {
    constructor(id, isPlayer1) {
        this.id = id;
        this.isPlayer1 = isPlayer1;
        // 2D side-view: P1 starts left center, P2 starts right center.
        this.x = isPlayer1 ? COURT_WIDTH * 0.25 : COURT_WIDTH * 0.75;
        this.y = PLAYER_CENTER_Y;
        this.vx = 0;
        this.vy = 0;
        this.score = 0;
        
        // Input tracking for server reconciliation
        this.lastProcessedInput = 0;
        this.inputQueue = [];

        // State Machine
        this.state = PLAYER_STATE_NORMAL;
        this.stateTimer = 0;
        this.dashDirectionX = 0;
        this.dashDirectionY = 0;

        // Actions
        this.isHitting = false;
        this.isSmashing = false;
        this.hitTimer = 0;

        // Optional flag used for dummy AI / placeholder opponents.
        this.isDummy = false;
    }
}

module.exports = Player;
