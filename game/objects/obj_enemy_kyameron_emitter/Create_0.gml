/// @description obj_enemy_kyameron_emitter Create Event - Water that forms into a Kyameron

event_inherited();

idle_time = irandom_range(75, 120);
moving_time = 200;
enemy_update_state(ENEMY_STATE.IDLE);
