/// @description obj_enemy_soldier_advanced Begin Step Event

if (setup) {
  switch (head_index) {
    case SOLDIER_HEAD.PIG:
      weapon = SOLDIER_WEAPON.FORK;
      enemy_set_energy(7);
      attack = 2.5;
      break;
    case SOLDIER_HEAD.PIG2:
      weapon = SOLDIER_WEAPON.SPEAR;
      enemy_set_energy(8);
      attack = 2.75;
      break;
    case SOLDIER_HEAD.DEMON:
      weapon = SOLDIER_WEAPON.SWORD;
      enemy_set_energy(9);
      attack = 3;
      break;
  }

  soldier_update_weapon_sprite();

  setup = false;
}
