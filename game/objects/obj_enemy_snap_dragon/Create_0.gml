/// @description obj_enemy_snap_dragon Create Event - Snap Dragon, which moves in jumps

event_inherited();

size = ENEMY_SIZE.LARGE;

Type = (global.level.Index > DUNGEON_LEVEL.LANMOLAS_LAIR ? 1 : 0);

switch (Type) {
  case 0:
    enemy_set_energy(5);
    attack = 2;
    travel_speed = 0.75;
    jump_speed = 2.5;
    break;

  case 1:
    enemy_set_energy(7);
    attack = 2.75;
    travel_speed = 1;
    jump_speed = 2.75;
    break;
}

check_for_water = true;

gravity_amount = -0.4;

wall_collide_bounce = true;

hops = 0;

enemy_update_state(ENEMY_STATE.WALKING);
