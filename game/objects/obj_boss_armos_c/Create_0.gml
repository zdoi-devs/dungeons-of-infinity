/// @description obj_boss_armos_c Create Event - Controls the formation of the Armos Knights

state = ENEMY_STATE.IDLE;

room_x = global.level.Rooms[room_index].x;
room_y = global.level.Rooms[room_index].y;

// What is like in A Link to the Past. Changing the logic option only affects the next fight, while
// alttp_enemies_update_visuals() keeps the other one up to date
alttp_visuals = global.alttp_enemies[ALTTP_ENEMY.ARMOS].visuals;
alttp_logic = global.alttp_enemies[ALTTP_ENEMY.ARMOS].logic;
formation = ARMOS_FORMATION.GATHER;
formation_frames = 0; // Frames left until the next formation
formation_angle = ARMOS_ALTTP_ANGLE_START;
formation_turn = -1; // Which way the circle turns
formation_radius = ARMOS_ALTTP_RADIUS_MAX;
formation_march_y = 0;
red_step = ARMOS_RED.WAIT;
red_frames = 0; // Frames left of waiting or hovering
red_delay = ARMOS_EXPLOSION_TIME; // Until the last knight turns red, once it is the only one
red_target_x = 0;
red_target_y = 0;
red_slams = false; // It is falling from a slam

alarm[1] = alttp_logic ? ARMOS_ALTTP_STILL_TIME : 160;

vz = 0;
z = 0;
move_speed = 1.25;
jump_speed = 3;

shake_offset = 0;
shake_dir = 1;

armos_count = 6;
armos_left = armos_count;

waypoint_patterns = 4;

waypoints_x = array_create(waypoint_patterns);
waypoints_y = array_create(waypoint_patterns);
waypoints_x[ARMOS_WAYPOINTS.CIRCLE] = array_create(armos_count);
waypoints_y[ARMOS_WAYPOINTS.CIRCLE] = array_create(armos_count);
waypoints_x[ARMOS_WAYPOINTS.CIRCLE_ROTATE] = array_create(armos_count);
waypoints_y[ARMOS_WAYPOINTS.CIRCLE_ROTATE] = array_create(armos_count);
waypoints_x[ARMOS_WAYPOINTS.TOP_LINE] = array_create(armos_count);
waypoints_y[ARMOS_WAYPOINTS.TOP_LINE] = array_create(armos_count);
waypoints_x[ARMOS_WAYPOINTS.BOTTOM_LINE] = array_create(armos_count);
waypoints_y[ARMOS_WAYPOINTS.BOTTOM_LINE] = array_create(armos_count);

waypoint_script = ds_grid_create(2, waypoint_patterns);
var _line = 0;
waypoint_script[# 0, _line] = ARMOS_WAYPOINTS.CIRCLE; waypoint_script[# 1, _line] = 130; _line++;
waypoint_script[# 0, _line] = ARMOS_WAYPOINTS.CIRCLE_ROTATE; waypoint_script[# 1, _line] = 460; _line++;
waypoint_script[# 0, _line] = ARMOS_WAYPOINTS.TOP_LINE; waypoint_script[# 1, _line] = 170; _line++;
waypoint_script[# 0, _line] = ARMOS_WAYPOINTS.BOTTOM_LINE; waypoint_script[# 1, _line] = 120;

waypoint_script_index = 0;

circle_x = room_x + 128;
circle_y = room_y + 128;
circle_radius = 75;
circle_radius_min = 40;
circle_radius_max = 75;
circle_angle_start[0] = -120;
circle_angle_start[1] = -60;
circle_angle_start[2] = 0;
circle_angle_start[3] = -180;
circle_angle_start[4] = -240;
circle_angle_start[5] = -300;
circle_rotate = false;
circle_shrink = false;
circle_expand = false;

last_armos_inst = noone;
last_armos_jump = false;
last_armos_jump_time = 22;
last_armos_jump_z = 30;
last_armos_stomp = false;
last_armos_vz_jump = last_armos_jump_z / last_armos_jump_time;
last_armos_vz_stomp = -4;
last_armos_heart_spawned = false;
last_armos_x = 0;
last_armos_y = 0;

boss_destroyed = false;

var _var_struct = { floor_level: UPPER, item_holding: -1, section_id: section_id, room_index: room_index };

for (var i = 0; i < armos_count; i++) {
  armos_inst[i] = instance_create_layer(room_x + 80 + ((i mod 3) * 48), room_y + 100 + ((i div 3) * 48), "ObjsHighest", obj_boss_armos, _var_struct);
  armos_inst[i].section_index = i;
  if (alttp_logic) {
    with (armos_inst[i]) {
      x = other.room_x + global.armos_sleep_x[i];
      obj_set_y(other.room_y + global.armos_sleep_y[i]);
    }
  }
  armos_status[i] = true; // Dead or alive
  waypoints_x[ARMOS_WAYPOINTS.CIRCLE][i] = round(circle_x + (circle_radius * dcos(circle_angle_start[i])));
  waypoints_y[ARMOS_WAYPOINTS.CIRCLE][i] = round(circle_y + (circle_radius * dsin(circle_angle_start[i])));
  waypoints_x[ARMOS_WAYPOINTS.CIRCLE_ROTATE][i] = round(circle_x + (circle_radius * dcos(circle_angle_start[i])));
  waypoints_y[ARMOS_WAYPOINTS.CIRCLE_ROTATE][i] = round(circle_y + (circle_radius * dsin(circle_angle_start[i])));
  waypoints_x[ARMOS_WAYPOINTS.TOP_LINE][i] = room_x + 53 + (i * 30);
  waypoints_y[ARMOS_WAYPOINTS.TOP_LINE][i] = room_y + 64;
  waypoints_x[ARMOS_WAYPOINTS.BOTTOM_LINE][i] = room_x + 53 + (i * 30);
  waypoints_y[ARMOS_WAYPOINTS.BOTTOM_LINE][i] = room_y + 216;
}

sound = noone;
sound_paused = false;
