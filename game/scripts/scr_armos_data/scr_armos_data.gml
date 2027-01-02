enum ARMOS_WAYPOINTS {
  CIRCLE,
  CIRCLE_ROTATE,
  TOP_LINE,
  BOTTOM_LINE
}

// Values of the ALttP Armos Knights QoL options, taken from A Link to the Past. Speeds are in pixels per frame, and
// times are in frames.

// What the six knights do together, in this order. After the last one, they start over and turn the other way around
enum ARMOS_FORMATION {
  GATHER,
  TURN,
  SHRINK,
  TURN_SMALL,
  GROW,
  LINE_UP,
  MARCH
}

// What the red knight does
enum ARMOS_RED {
  WAIT,
  JUMP,
  HOVER,
  SLAM
}

#macro ARMOS_ALTTP_STILL_TIME 191 // Until they start to shake
#macro ARMOS_ALTTP_WAKE_TIME 64
#macro ARMOS_ALTTP_GRAVITY 0.25
#macro ARMOS_ALTTP_JUMP_SPEED 3

// The circle. Like in the original, 512 steps are a full turn
#macro ARMOS_ALTTP_CIRCLE_X 128 // From the left edge of the room
#macro ARMOS_ALTTP_CIRCLE_Y 149
#macro ARMOS_ALTTP_ANGLES 512
#macro ARMOS_ALTTP_ANGLE_START 448
#macro ARMOS_ALTTP_RADIUS_MIN 32
#macro ARMOS_ALTTP_RADIUS_MAX 64
#macro ARMOS_ALTTP_TURN_TIME 255
#macro ARMOS_ALTTP_TURN_SMALL_TIME 64
#macro ARMOS_ALTTP_LINE_UP_DELAY 64
#macro ARMOS_ALTTP_MARCH_DELAY 255
#macro ARMOS_ALTTP_MARCH_Y_START 69
#macro ARMOS_ALTTP_MARCH_Y_END 213

// For each knight: where it sleeps, its place on the circle, and its place in the line
global.armos_sleep_x = [80, 128, 176, 176, 128, 80];
global.armos_sleep_y = [109, 109, 109, 157, 157, 157];
global.armos_circle_angles = [0, 425, 340, 255, 170, 85];
global.armos_line_x = [57, 85, 113, 139, 167, 195];

// The red one
#macro ARMOS_RED_SPEED 32 // In 1/16 pixels per frame, like enemy_steer needs it
#macro ARMOS_RED_JUMP_SPEED 2
#macro ARMOS_RED_LIFT 0.1875 // Takes away most of the gravity while it flies
#macro ARMOS_RED_REACH 16 // How close to its target it stops
#macro ARMOS_RED_HOVER_TIME 16
#macro ARMOS_RED_SLAM_SPEED 6.5
#macro ARMOS_RED_WAIT_TIME 32
#macro ARMOS_RED_SHAKE 1 // Pixels that the screen shakes up and down
#macro ARMOS_RED_SHAKE_TIME 32

// The explosion: the knight breaks into four parts, which then burst
#macro ARMOS_EXPLOSION_TIME 35
global.armos_explosion_ends = [4, 12, 20, 28, 35]; // Frame at which each image ends
global.armos_explosion_distances = [10, 10, 12, 14, 20]; // From the middle to each part, along both axes
