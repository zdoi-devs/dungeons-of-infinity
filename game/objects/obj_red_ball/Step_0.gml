/// @description obj_red_ball Step Event

// Feather disable GM2064
if (global.paused) {
  obj_inc_alarms();
  exit;
}

x += vx;
obj_set_y(y_base + vy);

lighting_update_light_pos(room_index, light_index, x, y_base);

event_inherited();

if (wall_collided) {
  instance_create_layer(x, y, "ObjsHigher_" + get_floor_level_string(floor_level), obj_wall_hit, { play_sound: false });
  instance_destroy(id);
}
