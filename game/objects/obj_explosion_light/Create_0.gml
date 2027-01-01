/// @description obj_explosion_light Create Event - Light of an explosion

event_inherited();

s[0] = 0.7;
s[1] = 0.9;
s[2] = 1.1;
s[3] = 1.3;
s[4] = 1.1;
s[5] = 0.9;
s[6] = 0.7;
s[7] = 0.5;
color_r[0] = 1.5;
color_r[1] = 1.75;
color_r[2] = 2.0;
color_r[3] = 1.25;
color_r[4] = 1;
color_r[5] = 0.8;
color_r[6] = 0.6;
color_r[7] = 0.4;
color_g[0] = 1.2;
color_g[1] = 1.2;
color_g[2] = 1.2;
color_g[3] = 0.75;
color_g[4] = 0.5;
color_g[5] = 0.3;
color_g[6] = 0.2;
color_g[7] = 0.1;
color_b[0] = 0.5;
color_b[1] = 0.5;
color_b[2] = 0.5;
color_b[3] = 0.3;
color_b[4] = 0.2;
color_b[5] = 0.1;
color_b[6] = 0.05;
color_b[7] = 0.025;

light_index = lighting_create_light(room_index, x, y, s[0], [color_r[0], color_g[0], color_b[0]], true, s[3]);

light_frame = 0;
light_frames = 8;
light_delay = 4;

light_update = true;

animation_end_destroy = false;
