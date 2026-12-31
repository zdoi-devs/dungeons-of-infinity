/// @description obj_enemy_kodongo Create Event - Kodongo, which breathes fire

event_inherited();

size = ENEMY_SIZE.SMALL;

Type = (global.level.Index <= DUNGEON_LEVEL.RUINS ? 0 : 1);

switch (Type) {
  case 0:
    walk_speed = 1;
    enemy_set_energy(4);
    attack = 1.75;
    break;

  case 1:
    walk_speed = 1.25;
    enemy_set_energy(6);
    attack = 2.5;
    break;
}

check_for_water = true;
in_water_spr_w = sprite_width + 2;

fireball_count = 0;
fireball_delay = 16;

script_len = 4;
script = ds_grid_create(2, script_len);
script[# 0, 0] = ENEMY_STATE.WALKING; script[# 1, 0] = -1;
script[# 0, 1] = ENEMY_STATE.STANDING; script[# 1, 1] = 30;
script[# 0, 2] = ENEMY_STATE.SHOOTING; script[# 1, 2] = -1;
script[# 0, 3] = ENEMY_STATE.STANDING; script[# 1, 3] = 30;
script_pos = 0;

enemy_update_state(script[# 0, script_pos]);
