/// @description obj_enemy_soldier_slasher End Step Event

if (instance_exists(weapon_inst)) {
  switch (dir) {
    case DIR_UP:
      weapon_inst.x = x - 9;
      weapon_inst.y = y - 14;
      break;

    case DIR_DOWN:
      weapon_inst.x = x + 7;
      weapon_inst.y = y - 14;
      break;

    case DIR_LEFT:
      weapon_inst.x = x;
      weapon_inst.y = y - 11;
      break;

    case DIR_RIGHT:
      weapon_inst.x = x;
      weapon_inst.y = y - 11;
      break;
  }
}
