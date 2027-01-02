/// @description obj_enemy_octorok Create Event - Octorok, which spits rocks

event_inherited(); // parent: obj_enemy

size = ENEMY_SIZE.SMALL;

Type = (global.level.Index > DUNGEON_LEVEL.LANMOLAS_LAIR ? 1 : 0);

switch (Type) {
  case 0:
    sprite_left = spr_enemy_octorok_left;
    sprite_right = spr_enemy_octorok_right;
    sprite_up = spr_enemy_octorok_up;
    sprite_down = spr_enemy_octorok_down;
    sprite_mouth_left = spr_enemy_octorok_mouth_left;
    sprite_mouth_right = spr_enemy_octorok_mouth_right;
    sprite_mouth_down = spr_enemy_octorok_mouth_down;
    travel_speed = 1.5;
    shot_delay = 20;
    attack = 1.5;
    enemy_set_energy(4);
    break;

  case 1:
    sprite_left = spr_enemy_slarok_left;
    sprite_right = spr_enemy_slarok_right;
    sprite_up = spr_enemy_slarok_up;
    sprite_down = spr_enemy_slarok_down;
    sprite_mouth_left = spr_enemy_slarok_mouth_left;
    sprite_mouth_right = spr_enemy_slarok_mouth_right;
    sprite_mouth_down = spr_enemy_slarok_mouth_down;
    travel_speed = 1.75;
    shot_delay = 12;
    attack = 2;
    enemy_set_energy(5);
    break;
}

wall_collide_bounce = true;
shot_count = 0;
mouth_frame = 0;
mouth_frame_delay = 8;

enemy_update_state(ENEMY_STATE.WALKING);
