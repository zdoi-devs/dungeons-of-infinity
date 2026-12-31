/// @description obj_soldier_weapon_mace Create Event - Ball and chain of a soldier

event_inherited();

start_x = x;
start_y = y;

spin = false;
spin_allowed = true;
spin_speed = 20;
spin_angle = 0;
spin_dist_start = 16;
spin_dist_end = 52;
spin_dist = 0;
spin_extend = false;
spin_contract = false;
spin_extend_speed = 1;

spin_sound_delay = 0;
spin_sound_delay_len = 16;

can_hurt_link_when_soldier_hurt = true;

state = 0;
knock_back_color_frame = 0;
visible = true;
