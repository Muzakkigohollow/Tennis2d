const PhysicsEngine = require('./physics_engine');
const CollisionDetector = require('./collision_detector');
const Ball = require('../models/ball');
const Player = require('../models/player');
const { 
    COURT_WIDTH,
    PLAYER_SPEED,
    PLAYER_CENTER_Y, PLAYER1_MIN_CENTER_X, PLAYER1_MAX_CENTER_X, PLAYER2_MIN_CENTER_X, PLAYER2_MAX_CENTER_X,
    PLAYER_STATE_NORMAL, PLAYER_STATE_DASHING, PLAYER_STATE_RECOVERING,
    DASH_DURATION, DASH_RECOVERY, DASH_SPEED, NET_X
} = require('../utils/constants');

class GameRoom {
    constructor(roomId) {
        this.roomId = roomId;
        this.players = {};
        this.ball = new Ball();
        this.physics = new PhysicsEngine();
        this.collisions = new CollisionDetector();
        this.state = 'WAITING';
        this.dt = 1 / 60;
        this._serveTimer = null;
    }

    addPlayer(playerId) {
        const currentCount = Object.keys(this.players).length;
        if (currentCount >= 2) return false;

        // First real player joins: create P1 and a dummy P2, then start the game.
        if (currentCount === 0) {
            const p1 = new Player(playerId, true);
            this.players[playerId] = p1;

            const dummyId = `dummy-${this.roomId}`;
            const dummy = new Player(dummyId, false);
            dummy.isDummy = true;
            this.players[dummyId] = dummy;

            this.startGame();
            return true;
        }

        // Second real player joins: replace the dummy opponent.
        const entries = Object.entries(this.players);
        const dummyEntry = entries.find(([, p]) => p.isDummy);
        if (dummyEntry) {
            const [dummyId] = dummyEntry;
            delete this.players[dummyId];
        }

        const p2 = new Player(playerId, false);
        this.players[playerId] = p2;
        // Game is already running from the first player; keep it going.
        return true;
    }

    startGame() {
        this.state = 'SERVING';
        this.serverIsPlayer1 = true;
        this.ball.reset();
        this.ball.active = false;
    }

    removePlayer(playerId) {
        delete this.players[playerId];

        if (this._serveTimer) {
            clearTimeout(this._serveTimer);
            this._serveTimer = null;
        }

        const entries = Object.entries(this.players);
        const realPlayers = entries.filter(([, p]) => !p.isDummy);
        const dummyEntries = entries.filter(([, p]) => p.isDummy);

        // Empty rooms are cleaned up by GameManager.
        if (realPlayers.length === 0) {
            this.state = 'WAITING';
            this.ball.active = false;
            return;
        }

        // Keep one placeholder opponent so clients have stable state while waiting.
        if (realPlayers.length === 1) {
            for (const [dummyId] of dummyEntries) {
                delete this.players[dummyId];
            }

            const [, real] = realPlayers[0];
            const dummyId = `dummy-${this.roomId}`;
            if (!this.players[dummyId]) {
                const dummy = new Player(dummyId, !real.isPlayer1);
                dummy.isDummy = true;
                // Keep dummy parked in its side center for stable visuals.
                dummy.y = PLAYER_CENTER_Y;
                this.players[dummyId] = dummy;
            }

            this.state = 'SERVING';
            this.serverIsPlayer1 = real.isPlayer1;
            this.ball.reset();
            this.ball.active = false;
            return;
        }
    }

    handleInput(playerId, input) {
        const p = this.players[playerId];
        if (!p || this.state === 'WAITING') return;

        // Prevent unbounded input growth: keep only the most recent ~60 inputs.
        if (p.inputQueue.length >= 60) {
            p.inputQueue.shift();
        }
        p.inputQueue.push(input);
    }

    applyInput(p, input) {
        if (!input) {
            if (p.state !== PLAYER_STATE_DASHING) {
                p.vx = 0;
                p.vy = 0;
            }
            return;
        }

        if (input.sequenceNumber !== undefined) {
            p.lastProcessedInput = input.sequenceNumber;
        }

        if (this.state === 'SERVING' && p.isPlayer1 === this.serverIsPlayer1) {
            // Player triggers the toss
            if (input.hit || input.smash || input.dash) {
                this.state = 'PLAYING';
                this.ball.active = true;
                this.ball.velocity.y = -350; // Toss high
                this.ball.velocity.x = 0;
                
                input.hit = false;
                input.smash = false;
                input.dash = false;
            }
        }

        // Dash checks (horizontal only in side-view).
        if (p.state === PLAYER_STATE_NORMAL && input.dash && (input.moveLeft || input.moveRight)) {
            p.state = PLAYER_STATE_DASHING;
            p.stateTimer = DASH_DURATION;
            p.dashDirectionX = input.moveLeft ? -1 : (input.moveRight ? 1 : 0);
            p.dashDirectionY = 0;
        }

        // Hit checks
        if (p.state === PLAYER_STATE_NORMAL && !p.isHitting && !p.isSmashing) {
            if (input.hit) {
                p.isHitting = true;
                p.hitTimer = 0.3;
            } else if (input.smash) {
                p.isSmashing = true;
                p.hitTimer = 0.3;
            }
        }

        // Move Left/Right only.
        if (p.state === PLAYER_STATE_DASHING) {
            p.vx = p.dashDirectionX * DASH_SPEED;
            p.vy = 0;
        } else {
            let vx = 0;

            if (input.moveLeft && !input.moveRight) vx = -PLAYER_SPEED;
            else if (input.moveRight && !input.moveLeft) vx = PLAYER_SPEED;

            p.vx = vx;
            p.vy = 0;
        }
    }
    
    updateDummyBots() {
        if (this.state !== 'PLAYING') return;

        const playerArray = Object.values(this.players);
        for (const p of playerArray) {
            if (!p.isDummy) continue;

            const input = {
                sequenceNumber: (p.lastProcessedInput || 0) + 1,
                moveLeft: false,
                moveRight: false,
                hit: false,
                smash: false,
                dash: false
            };

            // Basic AI: Follow the ball's X
            let targetX = this.ball.position.x;
            
            const isBallOnMySide = p.isPlayer1 ? (this.ball.position.x < NET_X) : (this.ball.position.x > NET_X);
            
            if (!isBallOnMySide) {
                // Return to a defensive position
                targetX = p.isPlayer1 ? 250 : (COURT_WIDTH - 250);
            }

            // Move
            const diffX = targetX - p.x;
            // Add a small deadzone to stop jittering
            if (Math.abs(diffX) > 15) {
                if (diffX > 0) input.moveRight = true;
                else input.moveLeft = true;
            }

            // Hit
            if (isBallOnMySide && p.hitTimer <= 0) {
                const dx = this.ball.position.x - p.x;
                const dy = this.ball.position.y - p.y;
                
                // Ensure the ball is in front of the player (or very close)
                const inFront = p.isPlayer1 ? dx > -10 : dx < 10; 
                
                if (inFront && Math.abs(dx) < 80 && Math.abs(dy) < 100) {
                    // Slight randomization to sometimes smash if ball is high
                    if (this.ball.position.y < p.y - 20 && Math.random() > 0.5) {
                        input.smash = true;
                    } else {
                        input.hit = true;
                    }
                }
            }

            if (p.inputQueue.length >= 60) {
                p.inputQueue.shift();
            }
            p.inputQueue.push(input);
        }
    }

    update() {
        if (this.state !== 'PLAYING' && this.state !== 'SERVING' && this.state !== 'WAITING_SERVE_DELAY') return;

        const dt = this.dt;
        const playerArray = Object.values(this.players);
        const p1 = playerArray.find(p => p.isPlayer1);
        const p2 = playerArray.find(p => !p.isPlayer1);

        this.updateDummyBots();

        if (this.state === 'PLAYING') {
            this.physics.update(this.ball, dt);
        } else if (this.state === 'SERVING' || this.state === 'WAITING_SERVE_DELAY') {
            const server = this.serverIsPlayer1 ? p1 : p2;
            if (server) {
                this.ball.position.x = server.x;
                this.ball.position.y = PLAYER_CENTER_Y - 70; // Float above head
                this.ball.velocity.x = 0;
                this.ball.velocity.y = 0;
                this.ball.active = false;
                
                if (server.isDummy && this.state === 'SERVING') {
                    this.state = 'PLAYING';
                    this.ball.active = true;
                    this.ball.velocity.y = -220;
                    this.ball.velocity.x = server.isPlayer1 ? 400 : -400;
                    this.ball.lastHitBy = server.isPlayer1 ? 1 : 2;
                }
            }
        }

        for (const p of playerArray) {
            let inputsToProcess = p.inputQueue.splice(0, 5);
            if (inputsToProcess.length === 0) {
                this.applyInput(p, null);
                inputsToProcess = [null];
            }

            for (const input of inputsToProcess) {
                if (input !== null) {
                    this.applyInput(p, input);
                }

                if (p.state === PLAYER_STATE_DASHING) {
                    p.stateTimer -= dt;
                    if (p.stateTimer <= 0) {
                        p.state = PLAYER_STATE_RECOVERING;
                        p.stateTimer = DASH_RECOVERY;
                    }
                } else if (p.state === PLAYER_STATE_RECOVERING) {
                    p.stateTimer -= dt;
                    if (p.stateTimer <= 0) {
                        p.state = PLAYER_STATE_NORMAL;
                    }
                }

                if (p.hitTimer > 0) {
                    p.hitTimer -= dt;
                } else {
                    p.isHitting = false;
                    p.isSmashing = false;
                }
                this.physics.updatePlayer(p, dt);

                const minX = p.isPlayer1 ? PLAYER1_MIN_CENTER_X : PLAYER2_MIN_CENTER_X;
                const maxX = p.isPlayer1 ? PLAYER1_MAX_CENTER_X : PLAYER2_MAX_CENTER_X;
                p.x = Math.max(minX, Math.min(maxX, p.x));
            }
        }

        const self = this;
        if (this.state === 'PLAYING') {
            this.collisions.checkCollisions(this.ball, { player1: p1, player2: p2 }, (scorer) => {
                const pl = self.players[Object.keys(self.players).find(id => self.players[id].isPlayer1 === (scorer === 1))];
                if (pl) pl.score += 1;

                self.serverIsPlayer1 = (scorer === 1);
                self.state = 'WAITING_SERVE_DELAY';
                self.ball.reset();
                self.ball.active = false;

                self._serveTimer = setTimeout(() => {
                    if (self.players && Object.keys(self.players).length > 0) {
                        self.state = 'SERVING';
                    }
                    self._serveTimer = null;
                }, 1000); // 1 second delay between points
            });
        }
    }

    getState() {
        const ball = this.ball;
        return {
            ball: {
                x: ball.position.x,
                y: ball.position.y,
                vx: ball.velocity.x,
                vy: ball.velocity.y,
                active: ball.active
            },
            players: Object.fromEntries(
                Object.entries(this.players).map(([id, p]) => [
                    id,
                            {
                                x: p.x,
                                y: p.y,
                                vx: p.vx,
                                vy: p.vy,
                                state: p.state,
                                isPlayer1: p.isPlayer1,
                                score: p.score,
                                lastProcessedInput: p.lastProcessedInput,
                                stateTimer: p.stateTimer,
                                dashDirectionX: p.dashDirectionX,
                                dashDirectionY: p.dashDirectionY,
                                isHitting: p.isHitting,
                                isSmashing: p.isSmashing,
                                hitTimer: p.hitTimer
                            }
                        ])
                    ),
                    state: this.state
                };
    }
}

module.exports = GameRoom;
