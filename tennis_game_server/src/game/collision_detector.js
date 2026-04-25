const {
    COURT_WIDTH,
    CEILING_Y,
    GROUND_Y,
    NET_X, 
    NET_TOP_Y,
    NET_WIDTH,
    BALL_RADIUS,
    PADDLE_WIDTH,
    PADDLE_HEIGHT,
    BALL_BOUNCE_DAMPING,
} = require('../utils/constants');

class CollisionDetector {
    checkCollisions(ball, players, onScore) {
        this.checkBoundaries(ball, onScore, players);
        if (ball.active) {
            this.checkNet(ball);
            this.checkPaddles(ball, players);
        }
    }

    checkBoundaries(ball, onScore) {
        // Left boundary (P1 Baseline)
        if (ball.position.x + BALL_RADIUS < 0) {
            ball.active = false;
            // If it never bounced on P1's court, P2 hit it out. Point to P1.
            // If it bounced once on P1's court, P1 failed to return it. Point to P2.
            if (onScore) onScore(ball.bounceCount === 0 ? 1 : 2);
            return;
        }
        // Right boundary (P2 Baseline)
        if (ball.position.x - BALL_RADIUS > COURT_WIDTH) {
            ball.active = false;
            // If it never bounced on P2's court, P1 hit it out. Point to P2.
            // If it bounced once on P2's court, P2 failed to return it. Point to P1.
            if (onScore) onScore(ball.bounceCount === 0 ? 2 : 1);
            return;
        }

        // Ceiling bounce (soft)
        if (ball.position.y - BALL_RADIUS <= CEILING_Y) {
            ball.position.y = CEILING_Y + BALL_RADIUS;
            ball.velocity.y = Math.abs(ball.velocity.y) * BALL_BOUNCE_DAMPING;
        }

        // Ground touch (1-bounce rule)
        if (ball.position.y + BALL_RADIUS >= GROUND_Y) {
            ball.position.y = GROUND_Y - BALL_RADIUS;
            
            const sideOfBounce = ball.position.x < NET_X ? 1 : 2; // 1 = P1 side, 2 = P2 side

            if (ball.lastHitBy === sideOfBounce || ball.lastHitBy === null) {
                // Fault: ball bounces on the attacker's own side before crossing the net.
                // Or if ball was tossed by server but never hit (lastHitBy === null).
                ball.active = false;
                if (onScore) onScore(sideOfBounce === 1 ? 2 : 1);
            } else {
                // Bouncing on the opponent's side
                ball.bounceCount += 1;
                
                if (ball.bounceCount === 1) {
                    // First bounce: physical bounce
                    ball.velocity.y = -Math.abs(ball.velocity.y) * 0.75;
                    ball.velocity.x *= 0.9; // Friction
                } else if (ball.bounceCount === 2) {
                    // Second bounce: point for attacker
                    ball.active = false;
                    if (onScore) onScore(ball.lastHitBy);
                }
            }
        }
    }

    checkNet(ball) {
        // Side-view net: vertical segment between NET_TOP_Y and GROUND_Y.
        const halfNetW = NET_WIDTH / 2;
        const withinNetY = ball.position.y + BALL_RADIUS >= NET_TOP_Y &&
            ball.position.y - BALL_RADIUS <= GROUND_Y;

        if (!withinNetY) return;

        let testX = ball.position.x;

        if (ball.position.x < NET_X - halfNetW) testX = NET_X - halfNetW;
        else if (ball.position.x > NET_X + halfNetW) testX = NET_X + halfNetW;

        const distX = ball.position.x - testX;
        
        // If distance on X is less than ball radius, it hit the net.
        // But only if it's actually moving toward the net.
        if (Math.abs(distX) <= BALL_RADIUS) {
            // Move out of penetration
            if (ball.position.x < NET_X) {
                ball.position.x = (NET_X - halfNetW) - BALL_RADIUS;
                if (ball.velocity.x > 0) ball.velocity.x *= -0.5; // bounce back softly
            } else {
                ball.position.x = (NET_X + halfNetW) + BALL_RADIUS;
                if (ball.velocity.x < 0) ball.velocity.x *= -0.5;
            }
        }
    }

    checkPaddles(ball, players) {
        const p1 = players.player1;
        const p2 = players.player2;
        if (this.hitPaddle(ball, p1)) this.resolvePaddleCollision(ball, p1);
        if (this.hitPaddle(ball, p2)) this.resolvePaddleCollision(ball, p2);
    }

    hitPaddle(ball, paddle) {
        if (!paddle) return false;

        const halfW = PADDLE_WIDTH / 2;
        const halfH = PADDLE_HEIGHT / 2;

        let testX = ball.position.x;
        let testY = ball.position.y;

        if (ball.position.x < paddle.x - halfW) testX = paddle.x - halfW;
        else if (ball.position.x > paddle.x + halfW) testX = paddle.x + halfW;

        if (ball.position.y < paddle.y - halfH) testY = paddle.y - halfH;
        else if (ball.position.y > paddle.y + halfH) testY = paddle.y + halfH;

        const distX = ball.position.x - testX;
        const distY = ball.position.y - testY;
        const distance = Math.sqrt(distX * distX + distY * distY);
        if (distance > BALL_RADIUS) return false;

        // Hit must be explicit to make control clear.
        if (!paddle.isHitting && !paddle.isSmashing) return false;

        // Only allow contact when the ball is in front of the player.
        const inFront = paddle.isPlayer1
            ? ball.position.x >= paddle.x
            : ball.position.x <= paddle.x;
        if (!inFront) return false;

        return true;
    }

    resolvePaddleCollision(ball, paddle) {
        const dx = ball.position.x - paddle.x;
        const dy = ball.position.y - paddle.y;

        const len = Math.sqrt(dx * dx + dy * dy) || 1;
        let nx = dx / len;
        let ny = dy / len;

        // Force forward direction (towards opponent)
        if (paddle.isPlayer1 && nx < 0.2) nx = 0.5; // P1 always hits to right
        if (!paddle.isPlayer1 && nx > -0.2) nx = -0.5; // P2 always hits to left

        // Re-normalize after forced forward
        const newLen = Math.sqrt(nx * nx + ny * ny);
        nx /= newLen;
        ny /= newLen;

        // Controlled tennis-like strike profile.
        const relY = (ball.position.y - paddle.y) / (PADDLE_HEIGHT / 2); // -1..1
        const clampedRelY = Math.max(-1, Math.min(1, relY));

        let speed = 400;
        let lift = -300; // negative is upward in screen coordinates

        if (paddle.isHitting) {
            speed = 520;
            lift = -480; // High arc to clear net safely
        } else if (paddle.isSmashing) {
            speed = 850;
            lift = 0; // Flat/slightly downward
        }

        const directionX = paddle.isPlayer1 ? 1 : -1;
        ball.velocity.x = directionX * speed + paddle.vx * 0.25;
        ball.velocity.y = lift + clampedRelY * 150;

        // Update ball states for 1-bounce tennis rules
        ball.lastHitBy = paddle.isPlayer1 ? 1 : 2;
        ball.bounceCount = 0;

        // Slightly separate ball from paddle to avoid multi-hit tunneling.
        ball.position.x = paddle.x + directionX * (PADDLE_WIDTH / 2 + BALL_RADIUS + 1);
    }
}

module.exports = CollisionDetector;
