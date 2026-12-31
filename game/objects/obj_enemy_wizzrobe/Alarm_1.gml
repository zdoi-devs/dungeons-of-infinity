/// @description obj_enemy_wizzrobe Alarm 1 Event - Wake or Sleep done

if (state == ENEMY_STATE.WAKE)
  enemy_update_state(ENEMY_STATE.SHOOTING);
else
  enemy_update_state(ENEMY_STATE.IDLE);
