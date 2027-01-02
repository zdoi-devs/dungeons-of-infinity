// Values of the ALttP Popos QoL options, taken from A Link to the Past. Times are in frames.

// What a Popo does, in this order
enum POPO_STEP {
  REST,
  WIGGLE,
  MOVE
}

#macro POPO_REST_TIME 80
#macro POPO_WIGGLE_TIME 105
#macro POPO_MOVE_TIME_MIN 128
#macro POPO_MOVE_TIME_MAX 191
#macro POPO_JERK_DISTANCE 4 // Pixels that it moves at once
#macro POPO_JERK_DELAY 8 // Frames between two jerks
#macro POPO_JERK_DELAY_SLOW 16

// Animation. The sprite has no image for the last step, as it is the second one mirrored. Its images 1 and 3 are 1
// pixel too low
#macro POPO_IMAGE_TIME 8 // Frames that each image is shown
#macro POPO_IMAGE_TIME_REST 16
global.popo_images = [3, 0, 1, 0];
global.popo_image_scales = [1, 1, 1, -1];
global.popo_image_offsets_y = [-1, 0, -1, 0];
