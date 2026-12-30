/// @description obj_enemy_wallmaster Create Event - Wallmaster, a hand that falls from the ceiling

event_inherited();

start_x = x;
start_y = y;
start_room_index = room_index;

size = ENEMY_SIZE.LARGE;

attack = 0.25 + (global.level.Index * 0.25);
travel_speed = min(0.475 + (global.level.Index * 0.025), 0.75);
idle_frames = 41 - global.level.Index;

ignore_walls = true;
speed_mod = 0.1;
attack_speed = 1.5;
attack_dist = 32;
attack_frames = 36;
dir = 1;

z_base = 24;
z = z_base;
z_frame = 0;

layer = global.layer_id_objs_highest;

enemy_update_state(ENEMY_STATE.IDLE);

spawn_wait = true;
can_hurt_link = false;
alpha = 0;
invisible = false;
alarm[2] = 200;
