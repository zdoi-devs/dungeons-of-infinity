/// @description obj_enemy_soldier_advanced Alarm 4 Event - Walking change direction

switch (dir) {
  case DIR_LEFT:
  case DIR_RIGHT:
    soldier_update_dir(choose(DIR_UP, DIR_DOWN));
    break;
  case DIR_UP:
  case DIR_DOWN:
    soldier_update_dir(choose(DIR_LEFT, DIR_RIGHT));
    break;
}
soldier_update_weapon_sprite();
alarm[4] = irandom_range(60, 400);
