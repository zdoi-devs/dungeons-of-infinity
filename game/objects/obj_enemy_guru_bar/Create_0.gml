/// @description obj_enemy_guru_bar Create Event - Rotating bar of fireballs

center_x = x + 8;
center_y = y + 8;

reset_start_x = x;
reset_start_y = y;

floor_level_str = get_floor_level_string(floor_level);

Type = gurus_get_type();

rot_speed = 2 + (Type * 0.2);

block_seperation = 16;
seperation_dist = 14;

state = ENEMY_STATE.WALKING;

frozen_sparkle_counter = 0;
frozen_sparkle_time = 40;

guru_count = (gurus_destroyed ? 0 : 4);

for (var i = 0; i < guru_count; i++) {
  var _pos_x = center_x + lengthdir_x(block_seperation + (i * seperation_dist), angle);
  var _pos_y = center_y + lengthdir_y(block_seperation + (i * seperation_dist), angle);
  var _var_struct = { floor_level: UPPER_LOWER, item_holding: noone, section_id: section_id, guru_bar_inst: id, room_index: room_index };
  guru_inst[i] = instance_create_layer(_pos_x, _pos_y, "ObjsHighest", obj_enemy_guru, _var_struct);
}

destroy_gurus = false;

wall_inst = wall_obj_create("Objs_" + floor_level_str, x, y, 2, 2);
wall_inst.block_projectiles = false;
wall_inst.block_items = false;

setup = true;
