/// @description obj_enemy_ropa Create Event - Ropa, which moves in jumps

event_inherited();

size = ENEMY_SIZE.SMALL;

Type = (global.level.Index >= DUNGEON_LEVEL.MOLDORMS_LAIR ? 1 : 0);

switch (Type) {
  case 0:
    enemy_set_energy(4);
    attack = 1.75;
    jump_delay = 60;
    break;

  case 1:
    enemy_set_energy(6);
    attack = 2.5;
    jump_delay = 40;
    break;
}

gravity_amount = -0.125;

walking_layer = layer;

check_for_water = true;
in_water_spr_w = sprite_width + 2;
in_water_spr_y_offset = -4;

enemy_update_state(ENEMY_STATE.STANDING);
