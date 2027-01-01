/// @description obj_fire_tower Create Event - Single tower of fire

event_inherited();

collision_list = ds_list_create();

if (room_index == -1) {
  instance_destroy(id); // fail-safe, sometimes effect would be located out of room index map and return -1, which would cause the game to crash
  exit;
}

floor_level = get_floor_level_id(x, y);

s[0] = 0.3;
s[1] = 0.4;
s[2] = 0.5;
s[3] = 0.6;
s[4] = 0.7;
s[5] = 0.7;
s[6] = 0.6;
s[7] = 0.5;
s[8] = 0.4;
s[9] = 0.3;
s[10] = 0.2;
s[11] = 0.1;
s[12] = 0.1;
s[13] = 0.1;

color_r[0] = 1.0;
color_r[1] = 1.25;
color_r[2] = 1.5;
color_r[3] = 1.75;
color_r[4] = 2.0;
color_r[5] = 1.75;
color_r[6] = 1.5;
color_r[7] = 1.25;
color_r[8] = 1.0;
color_r[9] = 0.8;
color_r[10] = 0.6;
color_r[11] = 0.4;
color_r[12] = 0.4;
color_r[13] = 0.4;
color_g[0] = 0.8;
color_g[1] = 1.0;
color_g[2] = 1.0;
color_g[3] = 1.0;
color_g[4] = 1.0;
color_g[5] = 0.8;
color_g[6] = 0.6;
color_g[7] = 0.5;
color_g[8] = 0.4;
color_g[9] = 0.4;
color_g[10] = 0.2;
color_g[11] = 0.1;
color_g[12] = 0.0;
color_g[13] = 0.0;
color_b[0] = 0.8;
color_b[1] = 0.8;
color_b[2] = 0.7;
color_b[3] = 0.6;
color_b[4] = 0.4;
color_b[5] = 0.2;
color_b[6] = 0.1;
color_b[7] = 0.05;
color_b[8] = 0.025;
color_b[9] = 0.025;
color_b[10] = 0.025;
color_b[11] = 0.025;
color_b[12] = 0.025;
color_b[13] = 0.025;

light_index = lighting_create_light(room_index, x, y, s[0], [color_r[0], color_g[0], color_b[0]], true, s[4]);
