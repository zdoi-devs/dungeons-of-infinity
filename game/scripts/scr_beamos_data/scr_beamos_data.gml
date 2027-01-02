// Values of the ALttP Beamos QoL options, taken from A Link to the Past. The eye looks in 64 directions, starting
// at the left and going counterclockwise, but there is only one place to draw it for every two of them.

#macro BEAMOS_EYE_STEPS 64

// How much the laser grows each frame, with and without the options
#macro BEAMOS_LASER_POINTS_PER_FRAME 3

// Where the middle of the eye is, from the position of the Beamos
global.beamos_eye_places_x = [-8, -7, -6, -5, -4, -3, -2, 0, 1, 3, 4, 5, 6, 7, 8, 9,
  10, 8, 7, 6, 5, 4, 3, 1, 0, -2, -3, -4, -5, -6, -7, -9];
global.beamos_eye_places_y = [-19, -18, -17, -16, -16, -15, -15, -15, -15, -15, -15, -16, -16, -17, -18, -19,
  -20, -21, -22, -23, -23, -24, -24, -24, -24, -24, -24, -23, -23, -22, -21, -20];

// Image of the eye. The ones on the right half are mirrored
global.beamos_eye_images = [6, 6, 7, 7, 8, 8, 9, 9, 9, 9, 8, 8, 7, 7, 6, 6,
  6, 6, 1, 1, 1, 1, 1, 1, 6, 6, 1, 1, 1, 1, 1, 1];
