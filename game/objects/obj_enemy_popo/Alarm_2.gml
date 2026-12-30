/// @description obj_enemy_popo Alarm 2 Event - Move alarm

if (state == ENEMY_STATE.WALKING) {
  if (vx != 0 || vy != 0) {
    vxold = vx;
    vyold = vy;
    vx = 0;
    vy = 0;
  } else {
    vx = vxold;
    vy = vyold;
  }
}

alarm[2] = move_delay;
