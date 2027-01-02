/// @description obj_enemy_soldier_mace End Step Event

if (instance_exists(weapon_inst)) {
  switch (dir) {
    case DIR_UP:
      weapon_inst.start_x = x - 10;
      weapon_inst.start_y = y - 14;
      break;

    case DIR_DOWN:
      weapon_inst.start_x = x + 8;
      weapon_inst.start_y = y - 16;
      break;

    case DIR_LEFT:
      weapon_inst.start_x = x;
      weapon_inst.start_y = y - 11;
      break;

    case DIR_RIGHT:
      weapon_inst.start_x = x;
      weapon_inst.start_y = y - 11;
      break;
  }

  weapon_inst.x = weapon_inst.start_x + lengthdir_x(weapon_inst.spin_dist, weapon_inst.spin_angle);
  weapon_inst.y = weapon_inst.start_y + lengthdir_y(weapon_inst.spin_dist, weapon_inst.spin_angle);
}
