/// @description obj_enemy_gibdo Create Event - Gibdo, a walking mummy

event_inherited();

size = ENEMY_SIZE.LARGE;

Type = (global.level.Index >= DUNGEON_LEVEL.LANMOLAS_LAIR ? 1 : 0);

switch (Type) {
  case 0:
    enemy_set_energy(4);
    attack = 1.25;
    walk_speed = 0.75;
    break;

  case 1:
    enemy_set_energy(6);
    attack = 2.25;
    walk_speed = 1;
    break;
}

dir_change_time = 90;

enemy_update_state(ENEMY_STATE.WALKING);
