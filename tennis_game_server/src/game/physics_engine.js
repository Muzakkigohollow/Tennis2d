const {
    PLAYER_CENTER_Y,
    BALL_GRAVITY,
    BALL_AIR_DRAG,
    MAX_BALL_SPEED,
} = require('../utils/constants');

class PhysicsEngine {
    update(ball, dt) {
        // Side-view tennis arc: gravity + light air drag.
        ball.velocity.y += BALL_GRAVITY * dt;
        ball.velocity.x *= BALL_AIR_DRAG;
        ball.velocity.y *= BALL_AIR_DRAG;

        // Keep velocity bounded for stability.
        ball.velocity.x = Math.max(-MAX_BALL_SPEED, Math.min(MAX_BALL_SPEED, ball.velocity.x));
        ball.velocity.y = Math.max(-MAX_BALL_SPEED, Math.min(MAX_BALL_SPEED, ball.velocity.y));

        ball.position.x += ball.velocity.x * dt;
        ball.position.y += ball.velocity.y * dt;
    }

    updatePlayer(player, dt) {
        // Side-view: horizontal movement only.
        player.x += player.vx * dt;
        player.y = PLAYER_CENTER_Y;
        player.vy = 0;
    }
}

module.exports = PhysicsEngine;
