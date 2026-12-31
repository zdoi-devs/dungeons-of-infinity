/// @description obj_enemy_pikit End Step Event

with (tongue_inst) {
  start_x = other.x + offset_x;
  start_y = other.y - 5 + offset_y;
  x = start_x + lengthdir_x(dist, angle);
  y = start_y + lengthdir_y(dist, angle);
  hit = (other.state == ENEMY_STATE.KNOCK_BACK);
}
