/// @description obj_enemy_soldier_advanced Alarm 3 Event - Standing turn head

switch (dir) {
  case DIR_UP:
  case DIR_DOWN:
    if (head_dir == dir) {
      if (standing_turn_head_dir == 1)
        soldier_update_head(DIR_RIGHT);
      else
        soldier_update_head(DIR_LEFT);
      standing_turn_head_dir *= -1;
    } else {
      soldier_update_head(dir);
    }

    break;

  case DIR_LEFT:
  case DIR_RIGHT:
    if (head_dir == dir) {
      if (standing_turn_head_dir == 1)
        soldier_update_head(DIR_DOWN);
      else
        soldier_update_head(DIR_UP);
      standing_turn_head_dir *= -1;
    } else {
      soldier_update_head(dir);
    }
    break;
}

standing_head_checks--;

if (standing_head_checks <= 0) {
  enemy_update_state(ENEMY_STATE.WALKING);
} else {
  alarm[3] = standin_head_turn_delay;
}
