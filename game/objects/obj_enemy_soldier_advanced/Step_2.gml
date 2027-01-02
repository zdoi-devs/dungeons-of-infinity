/// @description obj_enemy_soldier_advanced End Step Event

if (instance_exists(weapon_inst)) {
  switch (dir) {
    case DIR_UP:
      switch (floor(image_index)) {
        case 0:
          weapon_inst.x = x + 7;
          weapon_inst.y = y - 8;
          break;
        case 1:
          weapon_inst.x = x + 7;
          weapon_inst.y = y - 7;
          break;
        case 2:
          weapon_inst.x = x + 7;
          weapon_inst.y = y - 7;
          break;
        case 3:
          weapon_inst.x = x + 7;
          weapon_inst.y = y - 14;
          break;
      }
      break;
    case DIR_DOWN:
      switch (floor(image_index)) {
        case 0:
          weapon_inst.x = x - 8;
          weapon_inst.y = y - 3;
          break;
        case 1:
          weapon_inst.x = x - 9;
          weapon_inst.y = y - 3;
          break;
        case 2:
          weapon_inst.x = x - 9;
          weapon_inst.y = y - 4;
          break;
        case 3:
          weapon_inst.x = x - 9;
          weapon_inst.y = y;
          break;
      }
      break;
    case DIR_LEFT:
      switch (floor(image_index)) {
        case 0:
        case 2:
          weapon_inst.x = x - 4;
          weapon_inst.y = y - 2;
          break;
        case 1:
          weapon_inst.x = x - 4;
          weapon_inst.y = y - 3;
          break;
        case 3:
          weapon_inst.x = x - 7;
          weapon_inst.y = y - 4;
          break;
      }

      break;
    case DIR_RIGHT:
      switch (floor(image_index)) {
        case 0:
        case 2:
          weapon_inst.x = x + 4;
          weapon_inst.y = y - 2;
          break;
        case 1:
          weapon_inst.x = x + 4;
          weapon_inst.y = y - 3;
          break;

        case 3:
          weapon_inst.x = x + 7;
          weapon_inst.y = y - 4;
          break;
      }
      break;
  }
}
