// Feather disable GM2064

/// @function link_set_starting_items()
/// @desc Gives Link his starting items, from the challenges and bonus gear. Debug builds get extra items.
/// @self Id.Instance
function link_set_starting_items() {
  link_set_debug_items();

  init_gameplay_cheats();

  inventory_update();
}

/// @function link_set_debug_items()
/// @desc Gives Link the starting gear picked in the debug settings.
/// @self Id.Instance
function link_set_debug_items() {
  if (DEBUG) {
    global.inventory.ItemData[ITEM_CLASS.RUPEE].Amount = 200;
    global.inventory.ItemData[ITEM_CLASS.HEART_PIECE].Amount = 12;
    global.inventory.ItemData[ITEM_CLASS.MAGIC].Amount = MAGIC_AMOUNT_MAX;
    global.inventory.ItemData[ITEM_CLASS.KEY].Amount = 0;

    repeat (10) {
      item_get(ITEM_CLASS.BAG_SLOT);
    }

    item_get(ITEM_CLASS.SWORD, SWORDS.STEEL);
    item_get(ITEM_CLASS.TUNIC, 0);
    item_get(ITEM_CLASS.LAMP, 0);

    switch (global.starting_gear) {
      case STARTING_GEAR.RUPEES:
        global.inventory.ItemData[ITEM_CLASS.RUPEE].Amount = STARTING_GEAR_RUPEES;
        break;
      case STARTING_GEAR.INVENTORY:
        item_get(ITEM_CLASS.BAG_SLOT);
        break;
      case STARTING_GEAR.HEART:
        global.inventory.ItemData[ITEM_CLASS.HEART_PIECE].Amount++;
        break;
      case STARTING_GEAR.SHIELD:
        item_get(ITEM_CLASS.SHIELD, 0);
        break;
      case STARTING_GEAR.ROD:
        item_get(ITEM_CLASS.ROD, ROD.STONE, global.max_rod_charge[ROD.STONE]);
        break;
      case STARTING_GEAR.ORBS:
        item_get(ITEM_CLASS.ORB, ORB.FIRE, STARTING_GEAR_ORBS);
        break;
      case STARTING_GEAR.ANTIDOTES:
        item_get(ITEM_CLASS.POTION, POTION.ANTIDOTE, STARTING_GEAR_ANTIDOTES);
        break;
    }

    LINK_HEALTH = global.inventory.ItemData[ITEM_CLASS.HEART_PIECE].Amount;

    item_get(ITEM_CLASS.ARROW_QUIVER);

    item_get(ITEM_CLASS.BOMB_BAG);
    item_get(ITEM_CLASS.FOOD_BAG);
    item_get(ITEM_CLASS.PENDANT_BAG);
    item_get(ITEM_CLASS.GEM_BAG);
  } else {
    global.inventory.ItemData[ITEM_CLASS.RUPEE].Amount = 0;
    global.inventory.ItemData[ITEM_CLASS.HEART_PIECE].Amount = CHALLENGE_MAX_STARTING_HEARTS;
    global.inventory.ItemData[ITEM_CLASS.MAGIC].Amount = 0;

    repeat (CHALLENGE_MAX_INVENTORY) {
      item_get(ITEM_CLASS.BAG_SLOT);
    }

    item_get(ITEM_CLASS.SWORD, SWORDS.BASIC);
    item_get(ITEM_CLASS.TUNIC, 0);
    item_get(ITEM_CLASS.LAMP, 0);

    switch (global.starting_gear) {
      case STARTING_GEAR.RUPEES:
        global.inventory.ItemData[ITEM_CLASS.RUPEE].Amount = STARTING_GEAR_RUPEES;
        break;
      case STARTING_GEAR.INVENTORY:
        item_get(ITEM_CLASS.BAG_SLOT);
        break;
      case STARTING_GEAR.HEART:
        global.inventory.ItemData[ITEM_CLASS.HEART_PIECE].Amount++;
        break;
      case STARTING_GEAR.SHIELD:
        item_get(ITEM_CLASS.SHIELD, 0);
        break;
      case STARTING_GEAR.ROD:
        item_get(ITEM_CLASS.ROD, ROD.STONE, global.max_rod_charge[ROD.STONE]);
        break;
      case STARTING_GEAR.ORBS:
        item_get(ITEM_CLASS.ORB, ORB.FIRE, STARTING_GEAR_ORBS);
        break;
      case STARTING_GEAR.ANTIDOTES:
        item_get(ITEM_CLASS.POTION, POTION.ANTIDOTE, STARTING_GEAR_ANTIDOTES);
        break;
    }

    LINK_HEALTH = global.inventory.ItemData[ITEM_CLASS.HEART_PIECE].Amount;
  }
}

/// @function link_set_starting_pos()
/// @desc Places Link at the start of a level and sets up his entrance.
/// @self Id.Instance
function link_set_starting_pos() {
  // Check if cheats are enabled or not
  global.cheats_enabled = cheats_any_enabled(false);
  show_debug_message(global.cheats_enabled == true ? "[Log] CHEATS ARE ON" : "[Log] CHEATS ARE OFF");

  obj_camera.set_current_room(global.level.room_index_entrance);

  global.transition_room = -1;
  global.transition_room_index = -1;

  var _entrance_room = global.level.Rooms[global.level.room_index_entrance];

  var _room_x = _entrance_room.x;
  var _room_y = _entrance_room.y;
  var _room_grid_w = _entrance_room.GridW;
  var _room_grid_h = _entrance_room.GridH;
  var _rsi = global.room_size_index[_room_grid_w][_room_grid_h];

  // Determine entrance door position
  var _entrance_door_pos = 6;
  for (var _door_index = 0; _door_index < array_length(_entrance_room.Doors); _door_index++) {
    var _room_door = _entrance_room.Doors[_door_index];
    if (_room_door.Status == DOOR_STATUS.ENTRANCE) {
      _entrance_door_pos = _room_door.Position;
      break;
    }
  }

  obj_link.facing = global.level.start_dir;

  var _entrance_door_x = _room_x + global.door_coordinates[_rsi][_entrance_door_pos].x;
  var _entrance_door_y = _room_y + global.door_coordinates[_rsi][_entrance_door_pos].y;

  obj_link.x = _entrance_door_x + 16;
  obj_link.y = _entrance_door_y + 16;

  obj_link.hit_box.x = obj_link.x;
  obj_link.hit_box.y = obj_link.y;

  obj_link.image_index = 0;
  obj_link.image_speed = 1;
  obj_link.floor_level = get_floor_level_id(_entrance_door_x, _entrance_door_y);
  obj_link.layer = (obj_link.floor_level == UPPER ? global.layer_id_objs_upper : global.layer_id_objs_lower);
  obj_link.lamp_dim = obj_link.floor_level;
  obj_link.going_thru_closed_door_id = noone;
  obj_link.move_assist = false;
  obj_link.move_assist_dir = DIR_NONE;
  obj_link.cape = false;
  obj_link.item_holding = noone;

  var _radius = (global.inventory.ItemData[ITEM_CLASS.LAMP].Index == -1 ? 0 : 1 + (global.inventory.ItemData[ITEM_CLASS.LAMP].Index * 0.5));
  lighting_update_link_light([obj_link.x, obj_link.y], _radius, [obj_link.lamp_light_r, obj_link.lamp_light_g, obj_link.lamp_light_b]);

  with (obj_hud) {
    dungeon_link_y = hud_dungeon_link_y();
    if (!global.save_level)
      show_level_name = true;
  }

  global.level.Rooms[global.current_room_index].visited = true;
  map_update_explored_rooms();

  global.in_water_sprite = link_get_in_water_sprite();

  if (global.level.Index == DUNGEON_LEVEL.START)
    exit;

  obj_link.fall_spawn_x = obj_link.x;
  obj_link.fall_spawn_y = obj_link.y;
  obj_link.fall_spawn_floor_level = obj_link.floor_level;
  obj_link.fall_spawn_facing = obj_link.facing;

  // Precalculate hole tiles to speed up collision check
  var _level_tiles_y = (global.level.Index == DUNGEON_LEVEL.AGHANIM2 ? LEVEL_TILES_Y_AGHANIM2 : LEVEL_TILES_Y);
  global.hole_tile_id_tl = get_tile_id(102, _level_tiles_y + 4);
  global.hole_tile_id_tm = get_tile_id(104, _level_tiles_y + 4);
  global.hole_tile_id_tr = get_tile_id(103, _level_tiles_y + 4);
  global.hole_tile_id_ml = get_tile_id(104, _level_tiles_y + 5);
  global.hole_tile_id_mr = get_tile_id(105, _level_tiles_y + 4);
  global.hole_tile_id_bl = get_tile_id(102, _level_tiles_y + 5);
  global.hole_tile_id_bm = get_tile_id(105, _level_tiles_y + 5);
  global.hole_tile_id_br = get_tile_id(103, _level_tiles_y + 5);
  global.hole_tile_id_itl = get_tile_id(106, _level_tiles_y + 4);
  global.hole_tile_id_itr = get_tile_id(107, _level_tiles_y + 4);
  global.hole_tile_id_ibl = get_tile_id(106, _level_tiles_y + 5);
  global.hole_tile_id_ibr = get_tile_id(107, _level_tiles_y + 5);

  for (var _room_index = 0; _room_index < global.level.room_count; _room_index++) {
    dungeon_room_deactivate(_room_index);
  }

  dungeon_room_activate(global.current_room_index);

  if (global.level.Index == DUNGEON_LEVEL.CASTLE) {
    with (obj_link) {
      link_set_auto_move(0, global.level.start_dir == DIR_UP ? -1 : 1, 0.5, 28);
      var _leaves = irandom_range(6, 7);
      repeat (_leaves) {
        instance_create_layer(x + irandom_range(-3, 3), y + 8, "ObjsHigher_Upper", obj_leaf_inside);
      }
    }
  }

  if (global.is_continuing) {
    with (obj_link) {
      x = 912;
      y = 830;
      facing = DIR_DOWN;
      link_update_sprites();
    }
    with (obj_door) {
      if (Status == DOOR_STATUS.ENTRANCE) {
        Status = DOOR_STATUS.CLOSED;
        update_status = true;
        break;
      }
    }
    global.is_continuing = false;
  }

  if (global.challenges[CHALLENGES.WALL_MASTER]) {
    switch (global.level.Index) {
      case DUNGEON_LEVEL.START:
      case DUNGEON_LEVEL.VILLAGE:
      case DUNGEON_LEVEL.MINES:
      case DUNGEON_LEVEL.AGHANIM2:
        break;

      default:
        if (global.save_level)
          break;

        var _pos_y = (obj_link.facing == DIR_UP ? obj_link.y + 16 : obj_link.y - 16);

        instance_create_layer(obj_link.x, _pos_y, "Objs_Upper", obj_enemy_wallmaster, { floor_level: UPPER_LOWER,
          item_holding: -1,
          section_id: 0,
          room_index: obj_link.room_index,
          dir_init: (obj_link.facing == DIR_UP ? 90 : 270) });
    }
  }

  obj_camera.cam_update_pos();
  camera_set_view_pos(view_camera[1], obj_camera.X, obj_camera.Y);
}

/// @function link_update_state(_new_state, [_var1])
/// @desc Switches Link to a new state and sets up everything that state needs.
/// @self Id.Instance
/// @param {Enum.LINK_STATE} _new_state State to switch to
/// @param {Any} [_var1] Extra value for states that need one
function link_update_state(_new_state, _var1 = undefined) {
  if (star_active)
    exit;

  state = _new_state;

  // A dash only goes on after moving to the next room if nothing else happens meanwhile
  if (_new_state != LINK_STATE.AUTO_MOVE && _new_state != LINK_STATE.IDLE)
    dash_resume = false;

  image_index = 0;
  wall_poke_frame = -1;

  link_update_sprites();

  alarm[1] = -1; // Reset pushing timer

  switch (_new_state) {
    case LINK_STATE.SWORD_POKE:
    case LINK_STATE.SWORD_SPIN:
      sword_reset_charge(false);
      break;

    // Don't destroy sword if new state is one of these and there's a sword charge
    case LINK_STATE.STANDING:
    case LINK_STATE.WALKING:
    case LINK_STATE.AUTO_MOVE:
    case LINK_STATE.INVENTORY:
    case LINK_STATE.DASH:
      if (sword_charge > 0)
        break;

    case LINK_STATE.IDLE:
      if (sword_charge > 0 && dash_resume)
        break; // Only hold the sword out between rooms if a dash goes on in the next one

    default:
      if (instance_exists(obj_sword)) {
        sword_reset_charge();
        if (_new_state == LINK_STATE.IDLE)
          link_update_sprites(); // He no longer holds out the sword
      }
  }

  if (instance_exists(obj_rod_cane))
    instance_destroy(obj_rod_cane);
  if (instance_exists(obj_hookshot))
    instance_destroy(obj_hookshot);

  var _powder_inst, _spawn_floor_level_str, _sword_inst;
  switch (state) {
    case LINK_STATE.STANDING:
      auto_move_frames = 0;
      bounce_back = false;
      vx = 0;
      vy = 0;
      image_index = (item_holding != noone && instance_exists(item_holding) ? 1 : 0);
      if (uncurse_after_star) {
        uncurse_after_star = false;
        msg_box(text_get("curse.task_completed"),,, curse_done);
      }
      break;

    case LINK_STATE.DASH:
      auto_move_frames = 0;
      vx = 0;
      vy = 0;
      break;

    case LINK_STATE.SWORD:
      _spawn_floor_level_str = get_floor_level_string(floor_level);
      _sword_inst = instance_create_layer(x, y, "Objs_" + _spawn_floor_level_str, obj_sword);
      _sword_inst.floor_level = floor_level;
      sound_play(global.sword_sound[global.inventory.ItemData[ITEM_CLASS.SWORD].Index]);

      if (sword_level(SWORDS.MASTER)) {
        if (LINK_HEALTH == global.inventory.ItemData[ITEM_CLASS.HEART_PIECE].Amount) {
          if (!instance_exists(obj_sword_beam))
            instance_create_layer(x, y, "ObjsHigher_" + _spawn_floor_level_str, obj_sword_beam, { floor_level: floor_level });
        }
      }

      break;

    case LINK_STATE.SWORD_SPIN:
      invincible = true;
      hit_flashing_status = false;
      alarm[4] = -1;
      alarm[5] = -1;
      break;

    case LINK_STATE.BOW:
      var _consumed_arrow_amount = -1;

      // Inf. Arrows Cheat
      if (cheat_on("Cheat_Inf_Arrows"))
        _consumed_arrow_amount = 0;

      obj_set_image_speed(1);
      if (global.inventory.ItemData[ITEM_CLASS.ARROW_QUIVER].Owns[0])
        item_consume(ITEM_CLASS.ARROWS, 0, _consumed_arrow_amount);
      else
        inventory_add(ITEM_CLASS.ARROWS, 0, _consumed_arrow_amount, inventory_find_item(ITEM_CLASS.ARROWS));

      bow_set();

      break;

    case LINK_STATE.BOOMERANG:
      instance_create_layer(x, y, "ObjsHigher_" + get_floor_level_string(floor_level), obj_boomerang);
      break;

    case LINK_STATE.ROD:
      rod_shoot();
      sound_play(SND_ROD);

      break;

    case LINK_STATE.HOOKSHOT:
      instance_create_layer(x, y - 5, "ObjsHigher_" + get_floor_level_string(floor_level), obj_hookshot);
      break;

    case LINK_STATE.POWDER:
      var _floor_level_str = get_floor_level_string(floor_level);
      switch (facing) {
        case DIR_LEFT:
          _powder_inst = instance_create_layer(x - 12, y - 6, "ObjsHigher_" + _floor_level_str, obj_powder);
          _powder_inst.sprite_index = spr_powder_left;
          break;
        case DIR_RIGHT:
          _powder_inst = instance_create_layer(x + 12, y - 6, "ObjsHigher_" + _floor_level_str, obj_powder);
          _powder_inst.sprite_index = spr_powder_right;
          break;
        case DIR_UP:
          _powder_inst = instance_create_layer(x, y - 29, "ObjsHigher_" + _floor_level_str, obj_powder);
          _powder_inst.sprite_index = spr_powder_up;
          break;
        case DIR_DOWN:
          _powder_inst = instance_create_layer(x, y + 2, "ObjsHigher_" + _floor_level_str, obj_powder);
          _powder_inst.sprite_index = spr_powder_down;
          break;
      }
      sound_play(SND_POWDER);
      sound_play(SND_FAIRY_SPRINKLE);
      break;

    case LINK_STATE.STAR:
      _spawn_floor_level_str = get_floor_level_string(floor_level);
      _sword_inst = instance_create_layer(x, y, "Objs_" + _spawn_floor_level_str, obj_sword);
      _sword_inst.floor_level = floor_level;
      if (item_holding != noone) {
        link_throw();
      }
      instance_destroy(obj_cape);
      invincible = true;
      hit_flashing_status = false;
      star_active = true;
      alarm[4] = -1;
      alarm[5] = -1;
      alarm[7] = star_color_delay;
      alarm[8] = star_timer;
      music_play(SONG_INDEX.STAR);
      break;

    case LINK_STATE.PICK_UP:
      link_state_pick_up(_var1);
      break;

    case LINK_STATE.PUT_DOWN:
      if (item_holding.object_index != obj_bomb)
        sound_play(SND_THROW);
      break;

    case LINK_STATE.THROWING:
      link_throw();
      break;

    case LINK_STATE.HIT:
      blast_frames = 0;
      link_enable_flashing();
      alarm[6] = hit_sound_delay;
      break;

    case LINK_STATE.DEAD:
      if (!instance_exists(obj_link_death)) {
        instance_create_layer(0, 0, "System", obj_link_death);
      }
      break;

    case LINK_STATE.DESCENDING:
      descending_phase = 1;
      x = floor(x);
      y = floor(y);
      var _snd = sound_play(SND_STAIRS_FLOOR_DOWN);
      sound_set_gain(_snd, 0, 2000);
      var _next_level_song_index = global.music_level_song_index[global.level.Index + 1];
      if (obj_music.song_playing_index != _next_level_song_index)
        music_fade(0, SONG_FADE_LEN_NEXT_LEVEL, SONG_INDEX.NONE);

      if (sound_is_playing(global.rain_sound))
        sound_set_gain(global.rain_sound, 0, 1000);

      with (obj_cape)
        instance_destroy(id);

      break;

    case LINK_STATE.SHOCKED:
      alarm[2] = 30;
      invincible = false;
      sound_play(SND_HURT);
      sound_play(SND_SHOCK);
      break;

    case LINK_STATE.FALLING_OVER_EDGE:
      alarm[2] = -1;
      break;

    case LINK_STATE.FALLING:
      alarm[2] = -1;
      sound_play(SND_LINK_FALL);
      break;
  }
}

/// @function link_state_pick_up(_var1)
/// @desc Starts picking up an object.
/// @self Id.Instance
/// @param {Id.Instance} _var1 Object to pick up
function link_state_pick_up(_var1) {
  item_holding = _var1;

  switch (item_holding.object_index) {
    case obj_enemy_chicken:
      with (item_holding) {
        picked_up = true;
        vx = 0;
        vy = 0;
        chicken_set_scared();
        if (egg) {
          item_drop(x, y, ITEM_CLASS.FOOD, golden_egg ? FOOD.GOLDEN_EGG : FOOD.EGG, 1, ITEM_FROM.POT);
          egg = false;
          golden_egg = false;
        }
      }
      break;

    case obj_item_orb:
    case obj_item_gem:
    case obj_item_bombs:
    case obj_item_wish_stone:
      var _inst = instance_create_layer(item_holding.x, item_holding.y, item_holding.layer, obj_from_item(item_holding.object_index));
      _inst.Index = item_holding.Index;
      _inst.floor_level = item_holding.floor_level;
      _inst.from = item_holding.from;

      if (item_holding.object_index == obj_item_bombs) {
        if (item_holding.red)
          _inst.red = true;
      }

      item_holding.Amount--;
      if (item_holding.Amount <= 0) {
        instance_destroy(item_holding);
      }
      item_holding = _inst;

    default:
      item_holding.state = PICKUP_OBJ_STATE.PICK_UP;
      item_holding.draw_shadow = false;

      if (variable_instance_exists(item_holding, "Amount")) {
        if (item_holding.Amount > 1) {
          item_holding.Amount--;
        } else {
          instance_destroy(item_holding);
        }
      }

      break;
  }
}

/// @function link_set_auto_move(_dir_x, _dir_y, _speed, [_frames])
/// @desc Makes Link walk by himself.
/// @self Id.Instance
/// @param {Real} _dir_x Horizontal direction (-1, 0 or 1)
/// @param {Real} _dir_y Vertical direction (-1, 0 or 1)
/// @param {Real} _speed Speed in pixels per frame
/// @param {Real} [_frames] Number of frames, or -1 to keep going
function link_set_auto_move(_dir_x, _dir_y, _speed, _frames = -1) {
  auto_move_dir_x = _dir_x;
  auto_move_dir_y = _dir_y;
  auto_move_speed = _speed;
  auto_move_frames = _frames; //-1 = infinite

  if (auto_move_dir_x < 0)
    facing = DIR_LEFT;
  if (auto_move_dir_x > 0)
    facing = DIR_RIGHT;
  if (auto_move_dir_y < 0)
    facing = DIR_UP;
  if (auto_move_dir_y > 0)
    facing = DIR_DOWN;

  link_update_state(LINK_STATE.AUTO_MOVE);
}

/// @function link_step_lighting_freeze()
/// @desc Stops Link and his animation while the brightness of the room changes with the ALttP Lighting option.
/// @self Id.Instance
/// @return {Bool} True when the rest of the step must be skipped
function link_step_lighting_freeze() {
  if (!global.lighting_is_freezing) {
    if (frozen_image_speed != undefined) {
      image_speed = frozen_image_speed;
      frozen_image_speed = undefined;
    }
    return false;
  }

  frozen_image_speed ??= image_speed;
  obj_pause();
  return true;
}

/// @function link_step_locked_states(_exit)
/// @desc Runs the states in which Link can't be controlled.
/// @self Id.Instance
/// @param {Bool} _exit Starting value of the result
/// @return {Bool} True when the rest of the step must be skipped
function link_step_locked_states(_exit) {
  switch (state) {
    case LINK_STATE.DESCENDING:
      switch (descending_phase) {
        case 1:
          // Start early enough for the screen to be black once Link is down the stairs
          var _frames_left = (image_number - 1 - image_index) * game_get_speed(gamespeed_fps) / sprite_get_speed(sprite_index);
          if (_frames_left <= LEVEL_FADE_FRAMES)
            obj_render.level_fade_out();

          if (image_index > image_number - 1 && global.level_fade == LEVEL_FADE_FRAMES) {
            instance_activate_all(); // We need to activate everything this event in order to clear everything in the End Step event, activation takes 1 event to process

            init_new_dungeon = true;

            descending_phase = 2;
          }
          break;

        case 2:
          if (image_index > image_number - 1) {
            var _start_dir = dungeon_start_dir(global.level.Index);
            if (_start_dir == DIR_UP) {
              link_set_auto_move(0, -1, walk_speed, 12);
            } else {
              link_set_auto_move(0, 1, walk_speed, 10);
            }

            fall_spawn_x = x + (auto_move_frames * walk_speed * auto_move_dir_x);
            fall_spawn_y = y + (auto_move_frames * walk_speed * auto_move_dir_y);
            fall_spawn_facing = _start_dir;
            fall_spawn_floor_level = floor_level;
            if (global.level.Index != DUNGEON_LEVEL.START)
              going_thru_closed_door = true;
            obj_hud.check_pendent_secret = true;
            descending_phase = 0;
          }

          break;
      }

      _exit = true;
      break;

    case LINK_STATE.WARPING:
      if (!warp_engage && obj_render.mosaic_size_dir == -1) {
        warp_engage = true;
        var _dest_room = global.level.Rooms[warp_room_index_to];
        x = _dest_room.warp_dest_x;
        y = _dest_room.warp_dest_y;
        fall_spawn_x = x;
        fall_spawn_y = y;
        hit_box.x = x;
        hit_box.y = y;
        floor_level = get_floor_level_id(x, y);
        floor_level_str = get_floor_level_string(floor_level);
        fall_spawn_floor_level = floor_level;
        lamp_dim = floor_level;
        link_update_carry_item();
        dungeon_destroy_unimportant_objs();
        obj_camera.set_to_room_index(warp_room_index_to, true, true, x - 128, y - 128);
        global.level.Rooms[warp_room_index_to].visited = true;
        enemy_reset(warp_room_index_to);
        lighting_update_link_light([x, y - 6]);
        map_update_explored_rooms();
        dungeon_room_deactivate(warp_room_index_from);
      }

      _exit = true;
      break;

    case LINK_STATE.FALLING_OVER_EDGE:
      x += vx;
      y += vy;
      fall_over_edge_delay--;
      if (fall_over_edge_delay == 0) {
        link_update_state(LINK_STATE.FALLING);
        instance_destroy(obj_sword);
        instance_destroy(obj_rod_cane);
      }

      _exit = true;
      break;

    case LINK_STATE.HOLDING_ITEM:
      if (item_holding.object_index == obj_item_crystal && !hold_boss_crystal) {
        sound_stop(MUS_BOSS_DEFEATED);
        instance_destroy(item_holding);
        item_holding = noone;
        obj_hud.BossesDefeated++;
        link_update_state(LINK_STATE.STANDING);
        with (obj_door) {
          if (room_index == global.current_room_index && Location == "Top") {
            open = true;
            exits_level = true;
            break;
          }
        }
      }

      _exit = true;
      break;

    case LINK_STATE.DASH:
      _exit = global.paused; // A menu is open
      break;

    case LINK_STATE.HOOKSHOT:
      _exit = hookshot_is_pulling(); // The hookshot moves him, over holes and everything else
      break;

    case LINK_STATE.FALLING:
    case LINK_STATE.SHOCKED:
    case LINK_STATE.INVENTORY:
    case LINK_STATE.DIALOGUE:
    case LINK_STATE.VIDEO_GAME:
    case LINK_STATE.IDLE:
    case LINK_STATE.DEAD:
      _exit = true;
      break;
  }

  return _exit;
}

/// @function link_step_input()
/// @desc Reads the controls, and starts the walking speed and actions from them.
/// @self Id.Instance
function link_step_input() {
  if ((state == LINK_STATE.STANDING || state == LINK_STATE.WALKING || state == LINK_STATE.PUSHING || state == LINK_STATE.STAR) && !bounce_back) {
    key_up = input_check("up");
    key_down = input_check("down");
    key_left = input_check("left");
    key_right = input_check("right");

    action[ACTION_KEY.UP] = key_up || move_assist_dir == DIR_UP;
    action[ACTION_KEY.DOWN] = key_down || move_assist_dir == DIR_DOWN;
    action[ACTION_KEY.LEFT] = key_left || move_assist_dir == DIR_LEFT;
    action[ACTION_KEY.RIGHT] = key_right || move_assist_dir == DIR_RIGHT;

    if (!global.arcade_vp_show && state != LINK_STATE.STAR) {
      action[ACTION_KEY.SWORD] = input_check_pressed("sword");

      action[ACTION_KEY.INTERACT] = input_check_pressed("action");
      action[ACTION_KEY.ITEM] = input_check_pressed("item");
    }

    action[ACTION_KEY.RUN] = input_check("action");
    action[ACTION_KEY.STRAFE] = input_check("strafe") || sword_charge > 0;

    // Cancel movement actions if opposing directions are both true
    if (action[ACTION_KEY.UP] && action[ACTION_KEY.DOWN]) {
      action[ACTION_KEY.UP] = false;
      action[ACTION_KEY.DOWN] = false;
    }
    if (action[ACTION_KEY.LEFT] && action[ACTION_KEY.RIGHT]) {
      action[ACTION_KEY.LEFT] = false;
      action[ACTION_KEY.RIGHT] = false;
    }

    if (action[ACTION_KEY.STRAFE])
      facing_lock = facing;

    var _s;
    if (move_assist_dir != DIR_NONE) {
      if (frac(x) != 0) {
        x = round(x / 2) * 2;
      }
      if (frac(y) != 0) {
        y = round(y / 2) * 2;
      }
      _s = move_assist_speed;
    } else {
      // The Pegasus Boots replace running, except during the star power-up, in which Link can't dash
      var _can_run = (!global.pegasus_boots || state == LINK_STATE.STAR) && !in_door_passage;
      _s = ((item_holding == noone && sword_charge == 0) ? (action[ACTION_KEY.RUN] && _can_run ? run_speed : walk_speed) : carrying_speed);
    }

    vx = ((action[ACTION_KEY.LEFT] ? -1 : 0) + (action[ACTION_KEY.RIGHT] ? 1 : 0)) * _s;
    vy = ((action[ACTION_KEY.UP] ? -1 : 0) + (action[ACTION_KEY.DOWN] ? 1 : 0)) * _s;

    vx_extra = 0;
    vy_extra = 0;

    if (item_holding == noone) {
      if (action[ACTION_KEY.SWORD] && global.inventory.ItemData[ITEM_CLASS.SWORD].Index != -1)
        link_update_state(LINK_STATE.SWORD);
      else if (action[ACTION_KEY.ITEM] && !in_door_full)
        inventory_use_item(INVENTORY_EQUIPED_SLOT, false);
    }

    var _can_put_down_obj = false;
    if (item_holding != noone) {
      if (instance_exists(item_holding)) {
        switch (item_holding.object_index) {
          case obj_bomb:
            if (item_holding.red)
              break;
          case obj_orb:
          case obj_gem:
          case obj_wish_stone:
            if (in_door_facing)
              break;
            _can_put_down_obj = true;
            break;
        }
      }
    }

    if (_can_put_down_obj && action[ACTION_KEY.SWORD]) {
      link_update_state(LINK_STATE.PUT_DOWN);
    } else if (action[ACTION_KEY.INTERACT]) {
      link_interact();
    }
  }
}

/// @function link_step_sword_charge()
/// @desc Charges the sword while the button is held, and releases the spin attack.
/// @self Id.Instance
/// @return {Bool} True if the caller has to stop here
function link_step_sword_charge() {
  // A dash holds the sword out without the button and without charging it
  if (state == LINK_STATE.DASH || dash_resume)
    return false;

  if (sword_charge > 0) {
    if (input_check("sword")) {
      if (wall_poke_frame == -1)
        sword_charge += sword_charge_speed; // It does not charge while he pokes a wall

      if (!sword_level(SWORDS.LONG)) {
        if (sword_charge > 0.1)
          sword_charge = 0.1;
      } else {
        if (sword_charge > 1)
          sword_charge = 1;
        if (sword_charge >= SWORD_CHARGE_READY && sword_charge_play_sound) {
          sound_play(SND_SWORD_CHARGE);
          sword_charge_play_sound = false;
        }
      }
    } else {
      if (sword_charge >= SWORD_CHARGE_READY && (state == LINK_STATE.STANDING || state == LINK_STATE.WALKING)) {
        link_update_state(LINK_STATE.SWORD_SPIN);
        return true;
      } else {
        sword_reset_charge();
        link_update_sprites();
      }
    }
  }

  return false;
}

/// @function link_step_wall_poke()
/// @desc Makes Link poke the wall he walks against while he holds out his sword. Call it after the wall checks.
/// @self Id.Instance
function link_step_wall_poke() {
  if (!global.sword_poke || state != LINK_STATE.WALKING || sword_charge == 0 || !pushing_wall || bounce_back ||
    link_can_push_block()) {
    if (wall_poke_frame != -1) {
      wall_poke_frame = -1;
      image_index = 0;
      link_update_sprites();
    }
    exit;
  }

  // The first poke is one frame shorter than the next ones
  if (wall_poke_frame == -1)
    wall_poke_frame = 0;
  wall_poke_frame++;

  if (wall_poke_frame == WALL_POKE_FRAMES) {
    wall_poke_frame = 0;
    link_hit_wall_with_sword();
  }

  link_update_sprites();
}

/// @function link_hit_wall_with_sword()
/// @desc Shows a spark at the tip of Link's sword, and plays how the wall sounds. Closed doors sound hollow, and so do
/// hidden ones with the Pendant of Secrets.
/// @self Id.Instance
function link_hit_wall_with_sword() {
  var _spark_inst = instance_create_layer(x + global.wall_poke_spark_x[facing], y + global.wall_poke_spark_y[facing],
    "ObjsHigher_" + get_floor_level_string(floor_level), obj_wall_hit, { play_sound: false });
  _spark_inst.sprite_index = spr_wall_poke_spark;

  sound_play(link_touches_door_wall() ? SND_SHIELD : SND_WALL_HIT);
}

/// @function link_step_auto_move()
/// @desc Moves Link without input, for example through a door or into the castle.
/// @self Id.Instance
function link_step_auto_move() {
  if (castle_entering && global.room_fade_black_out) {
    castle_entering = false;

    instance_destroy(obj_intro);

    dungeon_init_level(DUNGEON_LEVEL.CASTLE);

    exit;
  }

  if (house_entering && global.room_fade_black_out) {
    house_old_x = x;
    house_old_y = y;

    var _room = global.level.dungeon_template.Rooms[house_room_index];
    var _house_door_x = _room.x + _room[$ "Doors"][0].x;
    var _house_door_y = _room.y + _room[$ "Doors"][0].y;
    x = _house_door_x + 16;
    y = _house_door_y + 32;
    floor_level = get_floor_level_id(x, y);
    floor_level_str = get_floor_level_string(floor_level);
    lamp_dim = floor_level;
    link_update_state(LINK_STATE.STANDING);
    house_inside = true;

    obj_camera.set_to_room_index(house_room_index, true, true, house_x, house_y);

    obj_render.fade_in();

    link_set_auto_move(0, -1, 0.5, 35);

    house_entering = false;
  }

  if (house_leaving && global.room_fade_black_out) {
    x = house_old_x;
    y = house_old_y;

    floor_level = get_floor_level_id(x, y);
    floor_level_str = get_floor_level_string(floor_level);
    lamp_dim = floor_level;

    obj_camera.set_to_room_index(house_old_room_index, true, true, x - 128, y - 128);

    obj_render.fade_in();

    door_passage = house_door_inst.passage_area;

    link_set_auto_move(0, 1, 0.5, 40);

    house_inside = false;

    if (house_leaving) {
      with (obj_waterfall) {
        link_leaving_house = true;
      }
    }

    house_leaving = false;
  }

  if (auto_move_frames != -1)
    auto_move_frames--;

  vx = auto_move_dir_x * auto_move_speed;
  vy = auto_move_dir_y * auto_move_speed;

  if (auto_move_frames == 0) {
    if (going_thru_closed_door) {
      last_door_id.close = true;
      going_thru_closed_door = false;
      link_update_state(LINK_STATE.IDLE); // After door close, it will set back to standing state

      // Check to make sure there's no rolling spikes right at the door rolling towards Link, these are unavoidable
      with (obj_enemy_rolling_spike) {
        switch (obj_link.facing) {
          case DIR_UP:
            if (vy > 0)
              vy *= -1;
            break;
          case DIR_DOWN:
            if (vy < 0)
              vy *= -1;
            break;
          case DIR_LEFT:
            if (vx > 0)
              vx *= -1;
            break;
          case DIR_RIGHT:
            if (vx < 0)
              vx *= -1;
            break;
        }
      }
    } else {
      global.paused = false;
      link_end_room_transition();
      if (state == LINK_STATE.DASH)
        link_step_dash(); // He has to move in this step already, or it looks as if a wall stopped him
    }
  }

  link_check_doors();

  // if CURRENT_ROOM transition, Link is automoving with -1(infinite). Make Link stop at positions right before entrance door
  switch (obj_camera.room_transition) {
    case DIR_LEFT:
      if (x <= global.current_room.x - 40 + (floor_level * 24))
        link_update_state(LINK_STATE.IDLE);
      break;
    case DIR_RIGHT:
      if (x >= global.current_room.x + global.current_room.width + 40 - (floor_level * 24))
        link_update_state(LINK_STATE.IDLE);
      break;
    case DIR_UP:
      if (y <= global.current_room.y - 28 + (floor_level * 24))
        link_update_state(LINK_STATE.IDLE);
      break;
    case DIR_DOWN:
      if (y >= global.current_room.y + global.current_room.height + 45 - (floor_level * 24))
        link_update_state(LINK_STATE.IDLE);
      break;
  }
}

/// @function link_skip_auto_move(_frames)
/// @desc Runs several frames of link_step_auto_move() at once, for when the screen is black. Link stops at the same
/// place as if he had walked there.
/// @self Id.Instance
/// @param {Real} _frames Number of frames
function link_skip_auto_move(_frames) {
  repeat (_frames) {
    if (state != LINK_STATE.AUTO_MOVE)
      break;

    link_step_auto_move();
    link_step_walls_x(vx != 0);
    x += vx;
    link_step_walls_y(vy != 0);
    y += vy;
  }
}

/// @function link_step_put_down()
/// @desc Puts the carried object on the floor once the animation ends.
/// @self Id.Instance
function link_step_put_down() {
  if (item_holding == noone || !instance_exists(item_holding)) {
    link_update_state(LINK_STATE.STANDING);
    item_holding = noone;
    exit;
  }

  var _img_index = floor(image_index);

  link_pickup_obj_pos(_img_index);

  if (_img_index <= 0) {
    switch (item_holding.object_index) {
      case obj_orb:
      case obj_gem:
      case obj_bomb:
      case obj_wish_stone:
        item_holding.x = x;
        item_holding.y = y;
        switch (obj_link.facing) {
          case DIR_UP:
            item_holding.y -= 16;
            break;
          case DIR_DOWN:
            item_holding.y += 16;
            break;
          case DIR_LEFT:
            item_holding.x -= 16;
            break;
          case DIR_RIGHT:
            item_holding.x += 16;
            break;
        }

        var _fall_in_hole = false;
        with (item_holding) {
          obj_set_y(y);
          if (item_over_hole()) {
            item_fall_in_hole();
            _fall_in_hole = true;
          }
        }
        if (_fall_in_hole)
          break;

        var _inst = instance_create_layer(item_holding.x, item_holding.y, obj_link.layer, item_from_obj(item_holding.object_index), { from: ITEM_FROM.INVENTORY, floor_level: item_holding.floor_level });
        with (_inst) {
          item_set_index(obj_link.item_holding.Index);
          Amount = 1;
          setup = false;
        }

        break;
    }

    instance_destroy(item_holding);
    item_holding = noone;
    link_update_state(LINK_STATE.STANDING);
  }
}

/// @function link_step_walls_x(_checkwalls)
/// @desc Stops horizontal movement at walls, and checks if Link pushes one.
/// @self Id.Instance
/// @param {Bool} _checkwalls False when Link doesn't move on this axis, or walks through walls in debug mode
function link_step_walls_x(_checkwalls) {
  if (_checkwalls) {
    wall_collision(collided_wall_list, vx + sign(vx), 0, obj_wall);
    var _walls = ds_list_size(collided_wall_list);

    for (var i = 0; i < _walls; i++) {
      var _wall_inst = collided_wall_list[| i];
      if ((action[ACTION_KEY.LEFT] || action[ACTION_KEY.RIGHT]) && !action[ACTION_KEY.UP] && !action[ACTION_KEY.DOWN] && item_holding == noone) {
        pushing_dir_x = sign(vx);
        pushing_wall = ((action[ACTION_KEY.LEFT] && facing == DIR_LEFT && pushing_dir_x < 0) || (action[ACTION_KEY.RIGHT] && facing == DIR_RIGHT && pushing_dir_x > 0));
        break;
      }
    }

    if (_walls > 0) {
      vx = 0;
      move_assist = true;
    }
  }
}

/// @function link_step_walls_y(_checkwalls)
/// @desc Stops vertical movement at walls, and checks if Link pushes one.
/// @self Id.Instance
/// @param {Bool} _checkwalls False when Link doesn't move on this axis, or walks through walls in debug mode
function link_step_walls_y(_checkwalls) {
  if (_checkwalls) {
    wall_collision(collided_wall_list, 0, vy + sign(vy), obj_wall);
    var _walls = ds_list_size(collided_wall_list);

    for (var i = 0; i < _walls; i++) {
      var _wall_inst = collided_wall_list[| i];
      if ((action[ACTION_KEY.UP] || action[ACTION_KEY.DOWN]) && !action[ACTION_KEY.LEFT] && !action[ACTION_KEY.RIGHT] && item_holding == noone) {
        pushing_dir_y = sign(vy);
        pushing_wall = ((action[ACTION_KEY.UP] && facing == DIR_UP && pushing_dir_y < 0) || (action[ACTION_KEY.DOWN] && facing == DIR_DOWN && pushing_dir_y > 0));
        break;
      }
    }

    if (_walls > 0) {
      vy = 0;
      move_assist = true;
    }
  }
}

/// @function link_step_moon_pearl()
/// @desc Lowers raised switch blocks near Link when he owns the Moon Pearl.
/// @self Id.Instance
function link_step_moon_pearl() {
  // Check for switchblocks to lower if you have the moonpearl
  if (global.inventory.ItemData[ITEM_CLASS.MOON_PEARL].Owns[0]) {
    ds_list_clear(collided_wall_list);
    var _walls = collision_circle_list(x, y, 32, obj_wall, false, true, collided_wall_list, false);
    var _played_sound = false;
    for (var i = 0; i < _walls; i++) {
      var _wall_inst = collided_wall_list[| i];
      if (_wall_inst.is_switch_block) {
        if (_wall_inst.switch_block_inst.raised) {
          global.level.switch_block_active_color = _wall_inst.switch_block_inst.color;
          with (obj_switch_block) {
            if (!toggle) {
              toggle = true;
              if (!_played_sound) {
                sound_play(SND_DOOR_CLOSE);
                sound_play(SND_CAPE_OFF);
                _played_sound = true;
              }
            }
          }
          break;
        }
      }
    }
  }
}

/// @function link_end_step_new_dungeon()
/// @desc Loads the next dungeon level and places Link in it.
/// @self Id.Instance
function link_end_step_new_dungeon() {
  if (init_new_dungeon) {
    time_pause_start();
    // Use correct data folder
    // If Linux: game.unx
    // If Windows: data.win
    var _data_file = (os_type == os_linux) ? "game.unx" : "data.win";
    var _paths = [
      working_directory + _data_file,
      working_directory + "data/data_d",
      working_directory + "data/data_r",
      parameter_string(0) // Path of the running .exe
    ];
    global.file_hash = hash_files(_paths);
    if (dungeon_is_save_level(global.level.Index + 1) && !global.save_level) {
      global.save_level = true;
      dungeon_init_save_level(global.level.Index);
    } else {
      array_push(global.current_splits, time_playing_total());
      global.save_level = false;
      dungeon_init_level(++global.level.Index);
    }

    if (global.level.start_dir == DIR_UP)
      sprite_index = global.link_spr_descending_bottom2;
    else
      sprite_index = global.link_spr_descending_top2;

    with (obj_door) {
      if (!entrance)
        continue;

      var _link_pos_y = y + (global.level.start_dir == DIR_UP ? 15 : 23);
      other.y = _link_pos_y;

      // Manually draw the Down2 tiles since otherwise it can only draw the next frame using the obj_door updating code, so it flashes for a frame if done that way
      var _tmid = (floor_level == UPPER ? global.tmid_decor_upper : global.tmid_decor_lower);
      switch (Location) {
        case "Top":
          // Sides
          draw_tile_block(_tmid, x, y + 8, 70, LEVEL_TILES_Y, 1, 2);
          draw_tile_block(_tmid, x + 24, y + 8, 71, LEVEL_TILES_Y, 1, 2);

          draw_tile_block(_tmid, x + 8, y + 8, 58, LEVEL_TILES_Y + 2, 2, 2);
          break;

        case "Bottom":

          var _tiles_y = (global.level.Index == DUNGEON_LEVEL.AGHANIM2 ? LEVEL_TILES_Y_AGHANIM2 : LEVEL_TILES_Y);

          // Sides
          draw_tile_block(_tmid, x, y, 72, _tiles_y + 2, 1, 2);
          draw_tile_block(_tmid, x + 24, y, 73, _tiles_y + 2, 1, 2);

          draw_tile_block(_tmid, x + 8, y, 60, _tiles_y + 4, 2, 2);
          break;
      }
    }

    obj_camera.cam_start_level();
    obj_render.level_fade_in();

    if (descending_phase == 2) {
      alarm[9] = 4; // Play sound delayed as it's not in sync
    }

    time_pause_end();

    init_new_dungeon = false;
  }
}

/// @function link_end_step_light_pos()
/// @desc Moves the light around Link to him. In a door passage, it stays at the entrance instead, shrinks until he is
/// halfway through, and grows again at the other one.
/// @self Id.Instance
/// @return {Real} Size of the light, from 0 to 1
function link_end_step_light_pos() {
  if (in_door_passage == 0) {
    lighting_update_link_light([x, y - 6]);
    return 1;
  }

  var _fade_speed = 28; // Higher = slower
  var _light_x = x;
  var _light_y = y;
  var _fade_factor1 = 0;
  var _fade_factor2 = 0;

  // The light moves to the other entrance when both factors are the same. They are about 0 then, so it can't be seen
  switch (passage_orientation) {
    case TOP_BOTTOM:
      _fade_factor1 = clamp(1 - ((door_passage[3] - y + 15) / _fade_speed), 0, 1);
      _fade_factor2 = clamp(1 - ((y - door_passage[1] - 5) / _fade_speed), 0, 1);
      _light_y = (_fade_factor1 > _fade_factor2 ? door_passage[3] + 10 : door_passage[1] - 8);
      break;

    case LEFT_RIGHT:
      _fade_factor1 = clamp(1 - ((door_passage[2] + 7 - x) / _fade_speed), 0, 1);
      _fade_factor2 = clamp(1 - ((x - door_passage[0] + 7) / _fade_speed), 0, 1);
      _light_x = (_fade_factor1 > _fade_factor2 ? door_passage[2] + 10 : door_passage[0] - 8);
      _light_y = y - 6;
      break;
  }

  lighting_update_link_light([_light_x, _light_y]);
  return _fade_factor1 + _fade_factor2;
}

/// @function link_get_light_room_index()
/// @desc Finds the room that the light around Link is in. The camera only switches to the next room after scrolling
/// there, which is too late for the light. Call it after link_end_step_light_pos().
/// @self Id.Instance
/// @return {Real} Index of the room in global.level.Rooms
function link_get_light_room_index() {
  if (global.transition_room_index == -1)
    return global.current_room_index;

  var _room_index = dungeon_get_room_index(global.link_light_pos[0], global.link_light_pos[1]);
  return _room_index == global.transition_room_index ? _room_index : global.current_room_index;
}

/// @function link_end_step_star_light(_link_lamp_strength, _door_fade_factor, _min_fade, _is_hot)
/// @desc Makes the light around Link flicker during the star power-up.
/// @self Id.Instance
/// @param {Real} _link_lamp_strength Strength of the light around Link
/// @param {Real} _door_fade_factor How far Link is through the door passage, from 0 to 1
/// @param {Real} _min_fade Darkest the light around Link may get
/// @param {Bool} _is_hot True if the light is in a hot room, which makes it red
/// @return {Real} Strength of the light around Link
function link_end_step_star_light(_link_lamp_strength, _door_fade_factor, _min_fade, _is_hot) {
  if (state == LINK_STATE.STAR) {
    _link_lamp_strength = lamp_strength[3];
    var _star_light_index = floor(star_light_index);
    var _r = star_light_colors[_star_light_index][0];
    var _g = star_light_colors[_star_light_index][1];
    var _b = star_light_colors[_star_light_index][2];
    if (_r < 0)
      _r = 1.0;
    if (_g < 0)
      _g = 1.0;
    if (_b < 0)
      _b = 1.0;
    lamp_light_r = clamp(_r * _door_fade_factor, _min_fade, _r);
    lamp_light_g = clamp(_g * _door_fade_factor, _min_fade, _g);
    lamp_light_b = clamp(_b * _door_fade_factor, _min_fade, _b);
  } else {
    if (_is_hot) {
      lamp_light_r = clamp(lamp_light_max_r * _door_fade_factor * 1.25, _min_fade, lamp_light_max_r * 1.25);
      lamp_light_g = clamp((lamp_light_max_g / 2) * _door_fade_factor, _min_fade, (lamp_light_max_g / 2));
      lamp_light_b = clamp((lamp_light_max_b / 2) * _door_fade_factor, _min_fade, (lamp_light_max_b / 2));
    } else {
      lamp_light_r = clamp(lamp_light_max_r * _door_fade_factor, _min_fade, lamp_light_max_r);
      lamp_light_g = clamp(lamp_light_max_g * _door_fade_factor, _min_fade, lamp_light_max_g);
      lamp_light_b = clamp(lamp_light_max_b * _door_fade_factor, _min_fade, lamp_light_max_b);
    }
  }

  return _link_lamp_strength;
}

/// @function link_can_dash()
/// @desc Checks whether the action button makes Link dash now. Call it after everything else the button does.
/// @self Id.Instance
/// @return {Bool} True if it does
function link_can_dash() {
  if (!global.pegasus_boots || item_holding != noone)
    return false;

  if (state != LINK_STATE.STANDING && state != LINK_STATE.WALKING && state != LINK_STATE.PUSHING)
    return false;

  if (instance_exists(obj_dialogue_box) || global.db_inst != noone)
    return false;

  // The button also plays the frogs and charges rods
  if (facing == DIR_UP && instance_place(x, bbox_top - 5, obj_simon_frogs) != noone)
    return false;
  with (obj_rod_charger) {
    if (rod_inserted)
      return false;
  }

  return !link_wall_ahead(-0.5, 0.5);
}

/// @function link_start_dash()
/// @desc Makes Link charge a dash.
/// @self Id.Instance
function link_start_dash() {
  var _was_diagonal = (vx != 0 && vy != 0);

  link_update_state(LINK_STATE.DASH);

  dash_charge = DASH_CHARGE_FRAMES + 1; // This step already counts down once
  dash_step = 0;
  dash_was_diagonal = _was_diagonal;

  move_assist = false;
  move_assist_dir = DIR_NONE;
  action[ACTION_KEY.UP] = false;
  action[ACTION_KEY.DOWN] = false;
  action[ACTION_KEY.LEFT] = false;
  action[ACTION_KEY.RIGHT] = false;
}

/// @function link_start_dash_run()
/// @desc Makes Link run with his sword held out, if he has one.
/// @self Id.Instance
function link_start_dash_run() {
  dash_charge = -1;
  dash_progress = -infinity;
  dash_stuck_frames = 0;
  dash_frame = 0;
  dash_step = 0;

  if (global.inventory.ItemData[ITEM_CLASS.SWORD].Index != -1) {
    sword_charge = sword_charge_speed;
    if (!instance_exists(obj_sword)) {
      var _sword_inst = instance_create_layer(x, y, "Objs_" + get_floor_level_string(floor_level), obj_sword);
      _sword_inst.floor_level = floor_level;
    }
  }

  link_update_sprites();
}

/// @function link_open_menu()
/// @desc Stops Link while the inventory, the map or the pause menu is open. If he is dashing, he keeps his state
/// and just does not move while the game is paused.
/// @self Id.Instance
function link_open_menu() {
  if (state != LINK_STATE.DASH || bounce_back)
    link_update_state(LINK_STATE.INVENTORY);
}

/// @function link_open_dialogue()
/// @desc Stops Link while a dialogue box is open. The info of an item in the inventory, or of one he just picked
/// up, does not end his dash. No dialogue box ends the pull of the hookshot, or he could fall into a hole.
/// @self Id.Instance
function link_open_dialogue() {
  if (hookshot_is_pulling())
    exit;

  if (state != LINK_STATE.DASH || bounce_back || (!instance_exists(obj_inventory) && !dash_item_dialogue))
    link_update_state(LINK_STATE.DIALOGUE);
}

/// @function link_close_menu()
/// @desc Gives the player control over Link again after a menu or a dialogue box. If he was dashing, he goes on.
/// @self Id.Instance
function link_close_menu() {
  if (hookshot_is_pulling())
    exit;

  if (state != LINK_STATE.DASH) {
    link_update_state(LINK_STATE.STANDING);
    exit;
  }

  // Both the sword and the Pegasus Boots can be gone after a menu
  if (!global.pegasus_boots || global.inventory.ItemData[ITEM_CLASS.SWORD].Index == -1) {
    sword_reset_charge();
    image_index = 0;
    link_update_sprites();
  }
  if (!global.pegasus_boots)
    link_update_state(LINK_STATE.STANDING);

  // He can have a different sword now
  with (obj_sword)
    sprite_index = asset_get_index("spr_sword" + string(global.inventory.ItemData[ITEM_CLASS.SWORD].Index));
}

/// @function link_end_room_transition()
/// @desc Gives the player control over Link again after he moved to another room. If he dashed through the door,
/// he goes on running.
/// @self Id.Instance
function link_end_room_transition() {
  if (dash_resume) {
    link_update_state(LINK_STATE.DASH);
    link_start_dash_run();
  } else {
    link_update_state(LINK_STATE.STANDING);
  }
}

/// @function link_start_dash_bonk()
/// @desc Makes Link bounce off the wall he ran into.
/// @self Id.Instance
function link_start_dash_bonk() {
  if (!sound_is_playing(SND_SECRET) && !sound_is_playing(SND_BOUNCE))
    sound_play(SND_DASH_BONK);

  obj_camera.start_bonk_shake(dir_to_x(facing) != 0);

  link_update_state(LINK_STATE.DASH_BONK);
  dash_bonk_z = -1;
  dash_bonk_z_speed = DASH_BONK_Z_SPEED;
}

/// @function link_step_dash()
/// @desc Charges the dash, then makes Link run.
/// @self Id.Instance
function link_step_dash() {
  // An enemy pushed Link away. Being pushed works while he stands, but changing the state would end it
  if (bounce_back) {
    var _vx = vx;
    var _vy = vy;
    sword_reset_charge();
    link_update_state(LINK_STATE.STANDING);
    bounce_back = true;
    vx = _vx;
    vy = _vy;
    exit;
  }

  key_up = input_check("up") && !input_check("down");
  key_down = input_check("down") && !input_check("up");
  key_left = input_check("left") && !input_check("right");
  key_right = input_check("right") && !input_check("left");

  if (dash_charge >= 0)
    link_step_dash_charge();
  if (state == LINK_STATE.DASH && dash_charge < 0)
    link_step_dash_run();
}

/// @function link_step_dash_charge()
/// @desc Lets Link step on the spot until he starts running, or stands still as the button is released.
/// @self Id.Instance
function link_step_dash_charge() {
  if (!input_check("action")) {
    dash_dust = noone;
    link_update_state(LINK_STATE.STANDING);
    exit;
  }

  if (sword_charge > 0 && !input_check("sword")) {
    sword_reset_charge();
    link_update_sprites();
  }

  link_step_dash_turn();

  // At 0 he starts running, which plays the sound too
  if (dash_charge <= DASH_CHARGE_FAST && dash_charge > 0 && dash_charge mod DASH_SOUND_FRAMES == 0)
    sound_play(SND_DASH);

  // The splashes start at once, unlike the steps
  if (in_water && dash_charge mod DASH_SOUND_FRAMES == DASH_WATER_SOUND_OFFSET)
    sound_play(SND_WATER_WALK);

  if (sword_charge > 0)
    link_dash_animate(0.5, 6);
  else
    link_dash_animate(dash_charge >= DASH_CHARGE_FAST ? 0.5 : 1, 8);

  dash_charge--;
  if (dash_charge < 0)
    link_start_dash_run();
}

/// @function link_step_dash_turn()
/// @desc Turns Link while he charges a dash, unless he holds out his sword or is in a doorway.
/// @self Id.Instance
function link_step_dash_turn() {
  if (sword_charge > 0 || in_door || input_check("strafe"))
    exit;

  var _vertical = key_up || key_down;
  var _horizontal = key_left || key_right;
  if (!_vertical && !_horizontal)
    exit;

  // Up and down win on diagonals, but if Link already moved diagonally he keeps one of the two directions
  var _keep = false;
  if (_vertical && _horizontal && dash_was_diagonal) {
    _keep = (key_up && facing == DIR_UP) || (key_down && facing == DIR_DOWN) ||
      (key_left && facing == DIR_LEFT) || (key_right && facing == DIR_RIGHT);
  }
  dash_was_diagonal = _vertical && _horizontal;

  if (!_keep) {
    if (_vertical)
      facing = (key_up ? DIR_UP : DIR_DOWN);
    else
      facing = (key_left ? DIR_LEFT : DIR_RIGHT);
    link_update_sprites();
  }
}

/// @function link_step_dash_run()
/// @desc Moves Link forward until another direction is pressed.
/// @self Id.Instance
function link_step_dash_run() {
  if ((key_up && facing != DIR_UP) || (key_down && facing != DIR_DOWN) ||
    (key_left && facing != DIR_LEFT) || (key_right && facing != DIR_RIGHT)) {
    sword_reset_charge();
    link_update_state(LINK_STATE.STANDING);
    exit;
  }

  if (dash_frame mod DASH_SOUND_FRAMES == 0)
    sound_play(SND_DASH);
  if (in_water && dash_frame mod DASH_SOUND_FRAMES == DASH_WATER_SOUND_OFFSET)
    sound_play(SND_WATER_WALK);
  dash_frame++;

  link_dash_animate(sword_charge > 0 ? 0.5 : 1, 6);

  var _speed = (in_water ? DASH_SPEED_WATER : DASH_SPEED);
  vx = dir_to_x(facing) * _speed;
  vy = dir_to_y(facing) * _speed;

  link_dash_destroy_objects();
}

/// @function link_dash_animate(_speed, _steps)
/// @desc Shows the next step of Link's walking animation.
/// @self Id.Instance
/// @param {Real} _speed Steps per frame
/// @param {Real} _steps Number of steps after which the animation starts over
function link_dash_animate(_speed, _steps) {
  image_index = floor(dash_step) mod image_number; // Some directions repeat three images
  dash_step = (dash_step + _speed) mod _steps;
}

/// @function link_step_dash_bonk()
/// @desc Moves Link through the air, away from the wall he ran into, until he lands.
/// @self Id.Instance
function link_step_dash_bonk() {
  dash_bonk_z_speed -= DASH_BONK_GRAVITY;
  dash_bonk_z += dash_bonk_z_speed;

  if (dash_bonk_z < 0) {
    sound_play(in_water ? SND_WATER_WALK : SND_THUMP);
    link_update_state(LINK_STATE.STANDING);
    exit;
  }

  vx = -dir_to_x(facing) * DASH_BONK_SPEED;
  vy = -dir_to_y(facing) * DASH_BONK_SPEED;
  if (link_dash_bonk_is_blocked(x + vx, y + vy)) {
    vx = 0;
    vy = 0;
  }
}

/// @function link_end_step_dash_dust()
/// @desc Animates the dust of a dash. There is only one at a time, and the next one appears once it is gone.
/// @self Id.Instance
function link_end_step_dash_dust() {
  if (global.paused)
    exit;

  if (dash_dust != noone) {
    dash_dust.frame++;
    if (dash_dust.frame >= dash_dust.length)
      dash_dust = noone;
  }

  if (dash_dust != noone || state != LINK_STATE.DASH)
    exit;

  var _steps, _offsets, _length;
  if (dash_charge >= 0) {
    _steps = (in_water ? global.dash_dust_charge_water : global.dash_dust_charge);
    _offsets = global.dash_dust_charge_offset;
    _length = array_length(_steps) + 1; // Nothing is there for one more step
  } else {
    _steps = global.dash_dust_run;
    _offsets = array_create(DIR_RIGHT + 1, global.dash_dust_run_offset[facing]); // Turning does not move it
    _length = array_length(_steps);
  }

  // The top left corner of Link's sprite, which the offsets are from
  dash_dust = {
    steps: _steps,
    offsets: _offsets,
    frame: 0,
    length: _length * DASH_DUST_FRAMES,
    x: x - 8,
    y: y - 21
  };
}

/// @function link_draw_dash_dust()
/// @desc Draws the dust of a dash.
/// @self Id.Instance
function link_draw_dash_dust() {
  if (dash_dust == noone)
    exit;

  var _step = dash_dust.frame div DASH_DUST_FRAMES;
  if (_step >= array_length(dash_dust.steps))
    exit;

  var _offset = dash_dust.offsets[facing];
  var _x = dash_dust.x + _offset[0];
  var _y = dash_dust.y + _offset[1];
  var _tiles = dash_dust.steps[_step];
  for (var i = 0; i < array_length(_tiles); i++)
    dash_dust_draw_tile(_tiles[i][0], _x + _tiles[i][1], _y + _tiles[i][2], Lighting);
}
