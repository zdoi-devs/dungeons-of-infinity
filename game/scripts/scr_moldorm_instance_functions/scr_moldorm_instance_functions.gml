/// @function moldorm_check_link_hit()
/// @desc Hurts Link when he touches this part of Moldorm.
/// @self Id.Instance
function moldorm_check_link_hit() {
  if (obj_boss_moldorm.state == ENEMY_STATE.KILLED)
    exit;

  var _link_inst = instance_place(x, y, obj_link);
  if (_link_inst != noone) {
    with (obj_link) {
      link_hit(point_direction(other.x, other.y, x, y), 2, 12, 2.75);
    }
  }
}

/// @function moldorm_pixel_render()
/// @desc Starts the shader for drawing a part of Moldorm, with the colors of its current state.
/// @self Id.Instance
function moldorm_pixel_render() {
  if (obj_boss_moldorm.state == ENEMY_STATE.HIT || obj_boss_moldorm.state == ENEMY_STATE.KILLED) {
    pixel_render_dim(true, true, false, noone, 0, true, global.knock_back_colors[obj_boss_moldorm.knock_back_color_frame]);
  } else if (obj_boss_moldorm.energy <= obj_boss_moldorm.low_energy) {
    pixel_render_dim(true, true, false, noone, 0, true, KNOCKBACK_RED);
  } else {
    pixel_render_dim(true, true, false, noone, 0, false, 0);
  }
}
