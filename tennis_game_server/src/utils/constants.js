// 2D Top-Down View: X = left/right horizontal, Y = up/down vertical.
// No gravity.

module.exports = {
    COURT_WIDTH: 800,
    COURT_HEIGHT: 450,       // 16:9 side-view height
    CEILING_Y: 40,
    GROUND_Y: 360,
    NET_X: 400,              // Net is perfectly in the middle vertically
    NET_WIDTH: 10,           // Visual thickness of the net
    NET_TOP_Y: 250,
    PLAYER_CENTER_Y: 314,    // Grounded side-view lane
    PLAYER1_MIN_CENTER_X: 92,
    PLAYER1_MAX_CENTER_X: 348,
    PLAYER2_MIN_CENTER_X: 452,
    PLAYER2_MAX_CENTER_X: 708,
    PADDLE_WIDTH: 52,        // Player bounding box width
    PADDLE_HEIGHT: 92,       // Player bounding box height
    BALL_RADIUS: 10,
    PLAYER_SPEED: 350,       // Horizontal move speed
    MAX_BALL_SPEED: 800,
    SERVE_SPEED: 300,        // Speed of a serve
    BALL_GRAVITY: 1200,
    BALL_BOUNCE_DAMPING: 0.55,
    BALL_AIR_DRAG: 0.999,

    // Dash Config
    DASH_SPEED: 800,
    DASH_DURATION: 0.12,
    DASH_RECOVERY: 0.25,

    // Player States
    PLAYER_STATE_NORMAL: 0,
    PLAYER_STATE_DASHING: 1,
    PLAYER_STATE_RECOVERING: 2
};
