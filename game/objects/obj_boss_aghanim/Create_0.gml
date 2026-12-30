/// @description obj_boss_aghanim Create Event - Aghanim, the final boss

event_inherited();

var i = 0;

script[i++] = [AGHANIM_SCRIPT.PAUSE, 20];
script[i++] = [AGHANIM_SCRIPT.MOVE, [0, 1, 2, 3, 4, 5, 6, 7, 8]];
script[i++] = [AGHANIM_SCRIPT.PAUSE, 20];
script[i++] = [AGHANIM_SCRIPT.CHARGE_LR, 30];
script[i++] = [AGHANIM_SCRIPT.SHOOT, AGHANIM_WEAPON.ENERGY_BALL];
script[i++] = [AGHANIM_SCRIPT.PAUSE, 10];
script[i++] = [AGHANIM_SCRIPT.MOVE, [0, 2, 3, 4, 5, 6, 7, 8]];
script[i++] = [AGHANIM_SCRIPT.PAUSE, 20];
script[i++] = [AGHANIM_SCRIPT.CHARGE_LR, 30];
script[i++] = [AGHANIM_SCRIPT.SHOOT, AGHANIM_WEAPON.ENERGY_BALL];
script[i++] = [AGHANIM_SCRIPT.PAUSE, 10];
script[i++] = [AGHANIM_SCRIPT.MOVE, [1]];
script[i++] = [AGHANIM_SCRIPT.PAUSE, 10];
script[i++] = [AGHANIM_SCRIPT.BOMBS, 0];
script[i++] = [AGHANIM_SCRIPT.PAUSE, 75];
script[i++] = [AGHANIM_SCRIPT.MOVE, [0, 2]];
script[i++] = [AGHANIM_SCRIPT.PAUSE, 20];
script[i++] = [AGHANIM_SCRIPT.CHARGE_L, 15];
script[i++] = [AGHANIM_SCRIPT.SHOOT, AGHANIM_WEAPON.BLUE_BALLS];
script[i++] = [AGHANIM_SCRIPT.PAUSE, 12];
script[i++] = [AGHANIM_SCRIPT.CHARGE_R, 15];
script[i++] = [AGHANIM_SCRIPT.SHOOT, AGHANIM_WEAPON.BLUE_BALLS];
script[i++] = [AGHANIM_SCRIPT.PAUSE, 12];
script[i++] = [AGHANIM_SCRIPT.CHARGE_L, 15];
script[i++] = [AGHANIM_SCRIPT.SHOOT, AGHANIM_WEAPON.BLUE_BALLS];
script[i++] = [AGHANIM_SCRIPT.PAUSE, 12];
script[i++] = [AGHANIM_SCRIPT.CHARGE_R, 15];
script[i++] = [AGHANIM_SCRIPT.SHOOT, AGHANIM_WEAPON.BLUE_BALLS];
script[i++] = [AGHANIM_SCRIPT.PAUSE, 20];
script[i++] = [AGHANIM_SCRIPT.MOVE, [0, 2, 3, 4, 5, 6, 8]];
script[i++] = [AGHANIM_SCRIPT.PAUSE, 20];
script[i++] = [AGHANIM_SCRIPT.CHARGE_LR, 30];
script[i++] = [AGHANIM_SCRIPT.SHOOT, AGHANIM_WEAPON.ENERGY_BALL];
script[i++] = [AGHANIM_SCRIPT.PAUSE, 10];
script[i++] = [AGHANIM_SCRIPT.MOVE, [1]];
script[i++] = [AGHANIM_SCRIPT.PAUSE, 10];
script[i++] = [AGHANIM_SCRIPT.BOMBS, 0];
script[i++] = [AGHANIM_SCRIPT.PAUSE, 75];

script[i++] = [AGHANIM_SCRIPT.MOVE, [0, 2]];
script[i++] = [AGHANIM_SCRIPT.PAUSE, 20];
script[i++] = [AGHANIM_SCRIPT.CHARGE_L, 15];
script[i++] = [AGHANIM_SCRIPT.SHOOT, AGHANIM_WEAPON.BLUE_BALLS];
script[i++] = [AGHANIM_SCRIPT.PAUSE, 12];
script[i++] = [AGHANIM_SCRIPT.CHARGE_R, 15];
script[i++] = [AGHANIM_SCRIPT.SHOOT, AGHANIM_WEAPON.BLUE_BALLS];
script[i++] = [AGHANIM_SCRIPT.PAUSE, 12];
script[i++] = [AGHANIM_SCRIPT.CHARGE_L, 15];
script[i++] = [AGHANIM_SCRIPT.SHOOT, AGHANIM_WEAPON.BLUE_BALLS];
script[i++] = [AGHANIM_SCRIPT.PAUSE, 12];
script[i++] = [AGHANIM_SCRIPT.CHARGE_R, 15];
script[i++] = [AGHANIM_SCRIPT.SHOOT, AGHANIM_WEAPON.BLUE_BALLS];

script[i++] = [AGHANIM_SCRIPT.PAUSE, 20];

script[i++] = [AGHANIM_SCRIPT.MOVE, [7]];
script[i++] = [AGHANIM_SCRIPT.PAUSE, 20];
script[i++] = [AGHANIM_SCRIPT.CHARGE_LR, 30];
script[i++] = [AGHANIM_SCRIPT.GRAVITY_BALL, 0];

script_index = 0;
script_next = true;
script_len = array_length(script);
script_index_bomb_move = 0;

energy = 24;

state = ENEMY_STATE.STANDING;

dir = DIR_DOWN;

charge_inst_l = noone;
charge_inst_r = noone;
charge_image_index = 0;
charge_pos_index = 0;
charge_speed = 0;
charge_lerp = 0.5;
charge_weapon = AGHANIM_WEAPON.ENERGY_BALL;

energy_ball_pal_index = 0;
energy_ball_pal_delay = 4;
alarm[1] = energy_ball_pal_delay;

gravity_ball_inst = noone;
gravity_ball = false;
gravity_ball_time = 220;

shot_inst = noone;

shoot_delay = 15;
shoot_speed = 6.5;

blackball_morph = 255;
morph_to_speed = 20;

bomb_index = 0;
bomb_delay = 24;
bombs_total = 5;
bomb_pos_index = [6, 6, 7, 7, 8, 8];

move_pos_x[0] = global.level.Rooms[room_index].x + 64;
move_pos_x[1] = global.level.Rooms[room_index].x + 128;
move_pos_x[2] = global.level.Rooms[room_index].x + 192;
move_pos_y[0] = global.level.Rooms[room_index].y + 58;
move_pos_y[1] = global.level.Rooms[room_index].y + 112;
move_pos_y[2] = global.level.Rooms[room_index].y + 176;

current_pos = 1;
move_pos = 0;

final_explosions_init = false;
final_explosions = 16;
boss_destroyed = false;

hit_sound = snd_boss_hit;

intro = true;

intro_msg1 = false;
intro_msg1_str = "Well well, if it isn't my old friend Link. You are foolish to have come here, I have grown more powerful since the last time you saw me. This time you don't stand a chance. Say goodbye to your precious items. MWAH HA HA!";

take_items = false;
take_items_show_bag = false;
take_items_show_shield = false;
take_items_bag_pos_x = 0;
take_items_bag_pos_y = 0;
take_items_bag_v = 0;
take_items_bag_a = 0.15;
take_items_explosions = 8;
take_items_explosion_delay = 8;

intro_msg2 = false;
intro_msg2_str = "Now, prepare to meet your demise!";

alarm[5] = 30;

light_radius[0] = 0.9;
light_radius[1] = 0.95;
light_radius[2] = 1;
light_radius[3] = 1.05;
light_radius[4] = 1.1;
light_index = lighting_create_light(room_index, x, y, light_radius[0], [0.9, 0.9, 1.4]);
lighting_update_light_visible(room_index, light_index, false);

light_index_body = lighting_create_light(room_index, x, y - 14, 0.2, [0.6, 0.6, 0.6]);
