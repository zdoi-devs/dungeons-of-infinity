/// @description obj_enemy_foot_soldier Create Event - Foot soldier that stands guard and is harmless to touch

event_inherited();

can_hurt_link = false;
knock_back_enabled = false;

enemy_update_state(ENEMY_STATE.STANDING);
