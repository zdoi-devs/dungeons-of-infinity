// Values of the "ALttP Lanmolas" QoL option, taken from A Link to the Past. Times are in frames. Speeds are in
// 1/16 pixels per frame, like on the Super Nintendo.

enum LANMOLA_LEAP {
  WIGGLE, // In the air, moving up and down on the way to the target
  DIVE // Past the target, falling until it is underground
}

#macro LANMOLA_SUBPIXELS 16
#macro LANMOLA_LEAP_SPEED 10
#macro LANMOLA_LEAP_VZ 24 // Upwards speed when it comes out of the ground
#macro LANMOLA_WIGGLE_VZ 16 // Fastest it moves up and down in the air
#macro LANMOLA_DIVE_VZ -20 // It falls faster until it has passed this speed

#macro LANMOLA_SECTIONS 8 // Head, six body sections and tail
#macro LANMOLA_SECTION_DELAY 8 // Each section is where the one in front of it was this long ago
#macro LANMOLA_TURN_FRAMES 5 // Drawn angles in the sprites. The rest are mirrored
#macro LANMOLA_SHADOW_Y 6 // Shadow, below the middle of a section on the ground

#macro LANMOLA_DIRT_RISE_TIME 56
#macro LANMOLA_DIRT_RISE_FRAME_TIME 16
#macro LANMOLA_DIRT_MOVE_TIME 71
#macro LANMOLA_DIRT_MOVE_FRAME_TIME 8
#macro LANMOLA_SPLASH_TIME 74
#macro LANMOLA_SPLASH_FRAME_TIME 4
#macro LANMOLA_UNDERGROUND_TIME 128 // From the dive until the dirt shows up again
#macro LANMOLA_ROCK_FLIP_TIME 16

#macro LANMOLA_DEATH_FLASH_TIME 64
#macro LANMOLA_DEATH_EXPLODE_TIME 48 // Until the tail explodes, the first of the sections

// When each Lanmola appears for the first time, and where. All positions are relative to the center of the room
global.lanmola_start_delays = [128, 192, 255];
global.lanmola_start_x = [-24, 24, -8];
global.lanmola_start_y = [-8, -8, 24];

// Spots to come up at and to leap to. X and y are picked separately
global.lanmola_spots_x = [-32, -40, -24, -8, 8, 24, 40, 32];
global.lanmola_spots_y = [-16, -24, -8, 8, 24, 40, 48, 8];
