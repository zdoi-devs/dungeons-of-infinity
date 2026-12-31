/// @description obj_arcade_pitfall End Step Event

event_inherited();

var _y;
switch (state) {
  case ARCADE_STATE.UN_USED:

    break;

  case ARCADE_STATE.RESET:

    break;

  case ARCADE_STATE.ATTRACT_SCREEN:
    break;

  case ARCADE_STATE.GAME_START_INIT:

    break;

  case ARCADE_STATE.GAME_STARTED:

    cam_x = harry.x - cam_w_3;
    cam_x_min = max(cam_x_min, cam_x);
    if (cam_x < cam_x_min)
      cam_x = cam_x_min;
    if (cam_x >= cam_x_max) {
      cam_x = 0;
      cam_x_min = 0;
      harry.x = cam_w_3;
      next_enemy_spawn_x = cam_x + 30 + irandom(cam_w_2 + 40);
      with (obj_pitfall_enemy)
        x -= other.cam_x_max;
      with (obj_pitfall_treasure)
        instance_destroy(id);
      if (chance_roll(0.4))
        instance_create_layer(cam_x_max - cam_w, harry_start_y, "System", choose(obj_pitfall_gold, obj_pitfall_gold, obj_pitfall_ring));
    }

    if (cam_x >= next_enemy_spawn_x) {
      var _current_enemy = next_enemy;
      switch (_current_enemy) {
        case obj_pitfall_scorpion:
          _y = harry_start_y;
          break;
        case obj_pitfall_bat:
          _y = harry_start_y - 34;
          break;
        case obj_pitfall_eagle:
          _y = harry_start_y - 38;
          break;
        case obj_pitfall_frog:
          _y = harry_start_y;
          break;
      }
      instance_create_layer(cam_x + cam_w + 8, _y, "System", _current_enemy);

      if (_current_enemy == obj_pitfall_scorpion && choose(1, 2, 3, 4) == 1) {
        next_enemy = obj_pitfall_scorpion;
        next_enemy_spawn_x = cam_x + irandom_range(32, 36);
      } else if (_current_enemy == obj_pitfall_bat && choose(1, 2, 3, 4) == 1) {
        next_enemy = obj_pitfall_bat;
        next_enemy_spawn_x = cam_x + irandom_range(34, 50);
      } else {
        switch (choose(1, 1, 1, 2, 2, 2, 3, 3, 4)) {
          case 1:
            next_enemy = obj_pitfall_scorpion;
            next_enemy_spawn_x = cam_x + 32 + irandom(cam_w_2 + 20);
            break;
          case 2:
            next_enemy = obj_pitfall_bat;
            next_enemy_spawn_x = cam_x + 45 + irandom(cam_w_2 + 20);
            break;
          case 3:
            next_enemy = obj_pitfall_eagle;
            next_enemy_spawn_x = cam_x + 55 + irandom(cam_w_2 + 20);
            break;
          case 4:
            next_enemy = obj_pitfall_frog;
            next_enemy_spawn_x = cam_x + 30 + irandom(cam_w_2 + 20);
            break;
        }
      }
    }
    break;

  case ARCADE_STATE.GAME_OVER:
    break;

  case ARCADE_STATE.UNLOAD:
    break;
}
