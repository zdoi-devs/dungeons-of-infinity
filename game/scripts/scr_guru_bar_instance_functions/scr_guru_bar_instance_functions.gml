/// @function guru_get_x(_index)
/// @desc Returns the horizontal position of a fireball of the Guru bar.
/// @self Id.Instance
/// @param {Real} _index Index of the fireball, from 0 for the innermost
/// @return {Real} X position in room pixels
function guru_get_x(_index) {
  if (alttp_logic)
    return center_x + guru_get_offset_alttp(dcos(angle), _index);

  return center_x + lengthdir_x(block_seperation + (_index * seperation_dist), angle);
}

/// @function guru_get_y(_index)
/// @desc Returns the vertical position of a fireball of the Guru bar.
/// @self Id.Instance
/// @param {Real} _index Index of the fireball, from 0 for the innermost
/// @return {Real} Y position in room pixels
function guru_get_y(_index) {
  if (alttp_logic)
    return center_y + guru_get_offset_alttp(-dsin(angle), _index);

  return center_y + lengthdir_y(block_seperation + (_index * seperation_dist), angle);
}

/// @function gurus_update()
/// @desc Moves the fireballs of a Guru bar around its center.
/// @self Id.Instance
function gurus_update() {
  for (var i = 0; i < guru_count; i++) {
    if (!instance_exists(guru_inst[i]))
      continue;
    guru_inst[i].state = state;
    guru_inst[i].x = guru_get_x(i);
    guru_inst[i].y_base = guru_get_y(i);
    guru_inst[i].y = guru_inst[i].y_base;
    if (alttp_visuals)
      guru_inst[i].image_index = global.guru_images[(frame div GURU_IMAGE_TIME) mod 4];
    lighting_update_light_visible(room_index, guru_inst[i].light_index, state == ENEMY_STATE.WALKING);
    lighting_update_light_pos(room_index, guru_inst[i].light_index, guru_inst[i].x, guru_inst[i].y);
    lighting_update_light_radius(room_index, guru_inst[i].light_index, choose(0.5, 0.51, 0.52, 0.53, 0.54, 0.55, 0.56, 0.57, 0.58));
  }
}

/// @function gurus_destroy()
/// @desc Destroys the fireballs of a Guru bar.
/// @self Id.Instance
function gurus_destroy() {
  for (var i = 0; i < guru_count; i++) {
    if (!instance_exists(guru_inst[i]))
      continue;
    instance_destroy(guru_inst[i]);
  }

  guru_inst = [];
  guru_count = 0;
  gurus_destroyed = true;
}
