/// @description obj_enemy_octorok Alarm 4 Event - Change Dir

if (shot_count <= 0) {
  shot_count = 0;
  exit;
}

switch (dir) {
  case DIR_LEFT:
    dir = DIR_UP;
    break;
  case DIR_RIGHT:
    dir = DIR_DOWN;
    break;
  case DIR_UP:
    dir = DIR_RIGHT;
    break;
  case DIR_DOWN:
    dir = DIR_LEFT;
    break;
}
enemy_update_sprite(state);

alarm[4] = shot_delay;
