/// @description obj_enemy_goriya Alarm 3 Event - Change direction

goriya_update_dir(random_dir());

enemy_update_state(state == ENEMY_STATE.STANDING ? ENEMY_STATE.WALKING : choose(ENEMY_STATE.STANDING, ENEMY_STATE.WALKING, ENEMY_STATE.WALKING));
