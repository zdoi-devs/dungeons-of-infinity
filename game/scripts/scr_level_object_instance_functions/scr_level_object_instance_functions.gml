/// @function obj_set_y(_new_y)
/// @desc Moves an object vertically. y_base is where its shadow stands, and y follows from it and the
/// height z, so set both through this function.
/// @self Id.Instance
/// @param {Real} _new_y New y_base
function obj_set_y(_new_y) {
  // Use this function to set an object's y position that uses y_base. We have to first set the y-base since y depends on it.
  // y_base is used for the shadow/real position so we can move the actual object for things like jumping and it won't affect the base's position.
  y_base = _new_y;
  y = y_base - z;
}

/// @function obj_pause()
/// @desc Freezes the caller for this frame: stops its animation and holds its alarms.
/// @self Id.Instance
function obj_pause() {
  image_speed = 0;
  obj_inc_alarms();
}

/// @function obj_inc_alarms()
/// @desc Adds one to every running alarm, which holds them in place for this frame.
/// @self Id.Instance
function obj_inc_alarms() {
  for (var i = 0; i < 12; i++) {
    if (alarm[i] > 0)
      alarm[i] += 1;
  }
}

/// @function obj_set_image_speed(_new_speed)
/// @desc Sets the animation speed and remembers it, so it can be restored after a pause.
/// @self Id.Instance
/// @param {Real} _new_speed New image_speed
function obj_set_image_speed(_new_speed) {
  image_speed = _new_speed;
  last_image_speed = image_speed;
}

/// @function obj_draw_in_water([_pixel_render])
/// @desc Draws the ripples around the caller while it stands in water.
/// @self Id.Instance
/// @param {Bool} [_pixel_render] True to apply the lighting shader
function obj_draw_in_water(_pixel_render = true) {
  if (!in_water || z > 3)
    exit;

  if (instance_exists(obj_link.item_holding)) {
    if (id == obj_link.item_holding)
      exit;
  }

  if (_pixel_render)
    pixel_render_dim(true, true, false, noone, 0, false, []);

  draw_sprite_stretched(global.in_water_sprite, global.in_water_img_index, x - (in_water_spr_w / 2) + in_water_spr_x_offset, y_base + in_water_spr_y_offset, in_water_spr_w, 7);

  if (_pixel_render)
    shader_reset();
}

/// @function obj_center_x()
/// @desc Returns the horizontal center of the caller's bounding box.
/// @self Id.Instance
/// @return {Real} X position in room pixels
function obj_center_x() {
  return bbox_left + ((bbox_right - bbox_left) / 2);
}

/// @function obj_center_y()
/// @desc Returns the vertical center of the caller's bounding box.
/// @self Id.Instance
/// @return {Real} Y position in room pixels
function obj_center_y() {
  return bbox_top + ((bbox_bottom - bbox_top) / 2);
}

/// @function draw_mask([_outline], [_alpha], [_color])
/// @desc Draws the caller's bounding box, for debugging.
/// @self Id.Instance
/// @param {Bool} [_outline] True to draw only the outline
/// @param {Real} [_alpha] Opacity, from 0 to 1
/// @param {Constant.Color} [_color] Color to draw with
function draw_mask(_outline = false, _alpha = 1, _color = c_green) {
  draw_set_alpha(_alpha);
  draw_set_color(_color);
  draw_rectangle(bbox_left, bbox_top, bbox_right - 1, bbox_bottom - 1, _outline);
  draw_set_alpha(1);
}
