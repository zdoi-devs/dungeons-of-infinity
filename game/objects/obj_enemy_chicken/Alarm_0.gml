/// @description obj_enemy_chicken Alarm 0 Event - Stand delay

if (picked_up || scared || state == ENEMY_STATE.JUMPING)
  exit;

enemy_update_state(ENEMY_STATE.WALKING);
