/// @function beamos_laser_reset()
/// @desc Stops the laser and clears its trail back to the eye.
/// @self Id.Instance
function beamos_laser_reset() {
  laser_points_x = 0;
  laser_points_y = 0;
  laser_points_x[0] = eye_x;
  laser_points_y[0] = eye_y;
  laser_points = 1;
  shooting = false;
}

/// @function beamos_laser_draw()
/// @desc Draws the visible part of the laser trail.
/// @self Id.Instance
function beamos_laser_draw() {
  for (var i = beamos_laser_min_point(); i < laser_points; i++) {
    draw_sprite(spr_enemy_beamos_laser, 0, laser_points_x[i], laser_points_y[i]);
  }
}

/// @function beamos_eye_x()
/// @desc Returns the x position of the rotating eye.
/// @self Id.Instance
/// @return {Real} X position in room pixels
function beamos_eye_x() {
  return x + (dcos(-eye_a) * eye_r * 2);
}

/// @function beamos_eye_y()
/// @desc Returns the y position of the rotating eye.
/// @self Id.Instance
/// @return {Real} Y position in room pixels
function beamos_eye_y() {
  return y - 19 + (dsin(-eye_a) * eye_r);
}

/// @function beamos_laser_hit(_x, _y)
/// @desc Ends the laser where it struck and shows the hit effect.
/// @self Id.Instance
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
function beamos_laser_hit(_x, _y) {
  instance_create_layer(_x, _y, "ObjsHigher_" + floor_level_str, obj_beamos_hit);
  beamos_destroy_laser_lights();
  beamos_laser_reset();
}

/// @function beamos_laser_min_point()
/// @desc Returns the first trail point that is still visible, given the length of the laser.
/// @self Id.Instance
/// @return {Real} Index of the first point
function beamos_laser_min_point() {
  return max(laser_points - laser_length, 0);
}

/// @function beamos_destroy_laser_lights()
/// @desc Removes every light the laser created.
/// @self Id.Instance
function beamos_destroy_laser_lights() {
  for (var i = 0; i < array_length(laser_lights); i++) {
    lighting_destroy_light(room_index, laser_lights[i]);
  }
  laser_lights = [];
}
