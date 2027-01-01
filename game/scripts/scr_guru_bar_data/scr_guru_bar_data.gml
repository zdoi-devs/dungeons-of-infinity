// Values of the "ALttP Guru Bars" QoL option, taken from A Link to the Past

#macro GURU_BAR_ROT_SPEED 1.40625 // Degrees per frame: 2 of the 512 steps of a full turn
#macro GURU_BAR_RADIUS 64 // Pixels from the center to the outermost fireball
#macro GURU_IMAGE_TIME 4 // Frames that each image of the fireballs is shown

// Order of the images. The original mirrors the fireball sideways, then upside down, then both
global.guru_images = [1, 0, 2, 3];
