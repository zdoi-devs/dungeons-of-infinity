/// @function gurus_update()
/// @desc Moves the fireballs of a Guru bar around its center.
/// @self Id.Instance
function gurus_update() {
  for (var i = 0; i < guru_count; i++) {
    if (!instance_exists(guru_inst[i]))
      continue;
    guru_inst[i].state = state;
    guru_inst[i].x = center_x + lengthdir_x(block_seperation + (i * seperation_dist), angle);
    guru_inst[i].y_base = center_y + lengthdir_y(block_seperation + (i * seperation_dist), angle);
    guru_inst[i].y = guru_inst[i].y_base;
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
