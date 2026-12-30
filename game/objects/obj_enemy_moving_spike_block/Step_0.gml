/// @description obj_enemy_moving_spike_block Step Event

// Feather disable GM2064
event_inherited();

PAUSE_OBJ;

if (wall_collide_x || wall_collide_y) {
  var _pos_x = x;
  var _pos_y = y;

  if (wall_collide_x) {
    _pos_x = vx > 0 ? bbox_left : bbox_right;
  }
  if (wall_collide_y) {
    _pos_y = vy > 0 ? bbox_top : bbox_bottom;
  }

  instance_create_layer(_pos_x, _pos_y, "ObjsHigher_" + floor_level_str, obj_wall_hit, { play_sound: true });
}
