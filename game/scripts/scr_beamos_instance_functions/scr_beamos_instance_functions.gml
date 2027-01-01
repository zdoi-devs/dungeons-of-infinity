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
  if (alttp_visuals)
    return x + global.beamos_eye_places_x[beamos_eye_place()];

  return x + (dcos(-eye_a) * eye_r * 2);
}

/// @function beamos_eye_y()
/// @desc Returns the y position of the rotating eye.
/// @self Id.Instance
/// @return {Real} Y position in room pixels
function beamos_eye_y() {
  if (alttp_visuals)
    return y + global.beamos_eye_places_y[beamos_eye_place()];

  return y - 19 + (dsin(-eye_a) * eye_r);
}

/// @function beamos_eye_place()
/// @desc Returns which of the 32 places of A Link to the Past is the closest to the direction of the eye.
/// @self Id.Instance
/// @return {Real} Place from 0 to 31, counterclockwise. 0 is left, 8 is down
function beamos_eye_place() {
  var _step = round(((eye_a + 180) mod 360) * BEAMOS_EYE_STEPS / 360) mod BEAMOS_EYE_STEPS;
  return _step div 2;
}

/// @function beamos_update_eye_image()
/// @desc Picks the image of the eye for its direction.
/// @self Id.Instance
function beamos_update_eye_image() {
  if (!alttp_visuals) {
    eye_img_index = (eye_a + 15) / 30;
    exit;
  }

  var _place = beamos_eye_place();
  eye_img_index = global.beamos_eye_images[_place];
  eye_scale_x = (_place >= 8 && _place < 24 ? -1 : 1);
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
