/// @description obj_crystal_end Create Event - Crystals that break the gate to the final boss

cx = array_create(3, x + 128);
cy = array_create(3, y + 114);
cz = array_create(3, 8);
c_vx = array_create(3);
c_vy = array_create(3);
c_dir = array_create(3);
c_angle[0] = 150;
c_angle[1] = 30;
c_angle[2] = 90;
c_speed[0] = 0.1;
c_speed[1] = 0.1;
c_speed[2] = 0.03;
c_visible[0] = true;
c_visible[1] = true;
c_visible[2] = true;
gate_x = obj_final_boss_gate.x + 34;
gate_y = obj_final_boss_gate.y - 10;

attack = false;
attack_turn = 0;
attack_v = 0;
attack_a = 0.075;
attack_screen_fade = 0;
attack_screen_fade_v = 0.05;
attack_screen_fade_dir = 0;

setup = false;
spawn = false;
start_state = false;
