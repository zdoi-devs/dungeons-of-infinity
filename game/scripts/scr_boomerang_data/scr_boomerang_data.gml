// Values of the "ALttP Boomerang" QoL option, taken from the red boomerang of A Link to the Past. Speeds are in
// 1/16 pixels per frame, and times in frames.

#macro BOOMERANG_SPEED 48
#macro BOOMERANG_SPEED_DIAGONAL 40 // Along each axis
#macro BOOMERANG_SPEED_FAR 112 // On its way back, while it is far away from Link
#macro BOOMERANG_FAR_DISTANCE 240
#macro BOOMERANG_FLY_TIME 96 // It turns around after this time at the latest
#macro BOOMERANG_IMAGE_TIME 3 // Frames that each image is shown
#macro BOOMERANG_SPARKLE_DELAY 2
#macro BOOMERANG_SPARKLE_IMAGE_SPEED 2.5
#macro BOOMERANG_LINK_IMAGE_SPEED 2.5 // Link is done throwing 6 frames after he lets go of it

// Where the middle of each image is, from the middle of the boomerang. This makes it wobble as it spins
global.boomerang_image_x = [-1, 1, 1, -1];
global.boomerang_image_y = [-1, -1, 1, 1];
