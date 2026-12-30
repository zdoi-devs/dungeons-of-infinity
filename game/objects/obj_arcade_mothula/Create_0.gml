/// @description obj_arcade_mothula Create Event - Mothula slot machine

event_inherited();

cam_w = 200;
cam_h = 150;

room_w = cam_w;
room_h = cam_h;

cam_w_2 = cam_w / 2;
cam_h_2 = cam_h / 2;
cam_w_3 = cam_w / 3;
cam_h_3 = cam_h / 3;
cam_w_4 = cam_w / 4;
cam_h_4 = cam_h / 4;

reel_pos_x[0] = 12;
reel_pos_x[1] = 72;
reel_pos_x[2] = 132;

reel_pos_x_symbols[0] = reel_pos_x[0] + 4;
reel_pos_x_symbols[1] = reel_pos_x[1] + 4;
reel_pos_x_symbols[2] = reel_pos_x[2] + 4;
reel_pos_y_symbols = 60;

reel_pos[0] = irandom(global.mothula_slot_reel_indexes) * 16;
reel_pos[1] = irandom(global.mothula_slot_reel_indexes) * 16;
reel_pos[2] = irandom(global.mothula_slot_reel_indexes) * 16;

reel_spin[0] = false;
reel_spin[1] = false;
reel_spin[2] = false;

reel_spin_max_speed = 8;
reel_spin_speed[0] = random_range(reel_spin_max_speed - 1, reel_spin_max_speed);
reel_spin_speed[1] = random_range(reel_spin_max_speed - 1, reel_spin_max_speed);
reel_spin_speed[2] = random_range(reel_spin_max_speed - 1, reel_spin_max_speed);

reel_spin_stop_delay = 45;

reel_spin_result = 0;
reel_spin_result_symbols[0] = 0;
reel_spin_result_symbols[1] = 0;
reel_spin_result_symbols[2] = 0;

reel_spin_result_seek[0] = false;
reel_spin_result_seek[1] = false;
reel_spin_result_seek[2] = false;

reel_spin_index_seek[0] = -1;
reel_spin_index_seek[1] = -1;
reel_spin_index_seek[2] = -1;

mini_screen_sprite = spr_arcade_screen_mothula;

game_state = SLOT_STATE.IDLE;
game_ready = true;
game_ready_delay = 10;

bet = 0;

win_mul = [0, 1, 2, 5, 10, 25, 100];
win_amount = 0;
win_sound = noone;

stop_sounds = [snd_slot_stop1, snd_slot_stop2, snd_slot_stop3];
win_sounds = [noone, snd_slot_win1, snd_slot_win1, snd_slot_win1, snd_slot_win2, snd_slot_win3, snd_slot_win4];
