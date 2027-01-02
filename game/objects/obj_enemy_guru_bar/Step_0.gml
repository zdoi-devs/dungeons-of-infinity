/// @description obj_enemy_guru_bar Step Event

if (global.paused)
  exit;

if (state == ENEMY_STATE.WALKING) {
  angle = (angle + rot_speed) mod 360;
  frame++;
}

gurus_update();
