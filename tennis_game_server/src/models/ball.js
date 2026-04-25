const Vector2 = require('../utils/vector2');
const { COURT_WIDTH, COURT_HEIGHT } = require('../utils/constants');

class Ball {
    constructor() {
        this.position = new Vector2(COURT_WIDTH / 2, COURT_HEIGHT / 2);
        this.velocity = new Vector2(0, 0);
        this.active = false;
        this.bounceCount = 0;
        this.lastHitBy = 0; // 0 = none, 1 = player1, 2 = player2
    }

    reset() {
        this.position.x = COURT_WIDTH / 2;
        this.position.y = COURT_HEIGHT / 2;
        this.velocity.x = 0;
        this.velocity.y = 0;
        this.active = false;
        this.bounceCount = 0;
        this.lastHitBy = 0;
    }
}

module.exports = Ball;
