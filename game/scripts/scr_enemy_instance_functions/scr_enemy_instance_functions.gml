// Feather disable GM2064

/// @function enemy_check_hit()
/// @desc Applies a hit the enemy received since the last frame: damage, knockback and special effects.
/// @self Id.Instance
function enemy_check_hit() {
  if (state == ENEMY_STATE.KNOCK_BACK) {
    // Allow arrows to hit/damage enemy even if they're in knockback state already
    if (hit && hit_link_weapon_class == LINK_WEAPON_CLASS.ARROW && energy > ENEMY_ENERGY_CONSIDERED_DEAD) {
      hit_allowed = true;
    }
  }

  if (!hit || !hit_allowed) {
    hit = false;
    exit;
  }

  hit_allowed = false;
  hit_started = true;

  var _attack_pts = link_get_attack();

  var _damage;
  if (hit_link_weapon_class == LINK_WEAPON_CLASS.SWORD && hit_link_weapon_effect == HIT_FUNCTION) {
    hit_link_weapon_effect = ENEMY_HIT_EFFECT.DAMAGE;
    _damage = global.link_sword_damage[_attack_pts][energy_index];
    if (obj_link.state == LINK_STATE.SWORD_SPIN) {
      _damage *= (enemy_is_boss(object_index) ? 1.5 : 2);
    }
  } else if (hit_link_weapon_class == LINK_WEAPON_CLASS.ARROW && hit_link_weapon_effect >= 1) {
    _damage = hit_link_weapon_effect + floor(_attack_pts / 2.5);
    hit_link_weapon_effect = ENEMY_HIT_EFFECT.DAMAGE;
  } else if (hit_link_weapon_class == LINK_WEAPON_CLASS.BOMB && hit_link_weapon_effect >= 1) {
    hit_link_weapon_effect = ENEMY_HIT_EFFECT.DAMAGE;
    _damage = BOMB_DAMAGE;
  } else if (hit_link_weapon_class == LINK_WEAPON_CLASS.SWORD_BEAM && hit_link_weapon_effect == HIT_FUNCTION) {
    hit_link_weapon_effect = ENEMY_HIT_EFFECT.DAMAGE;
    _damage = global.link_sword_damage[max(_attack_pts - 2, 1)][energy_index];
  } else if (hit_link_weapon_effect >= 1) {
    _damage = hit_link_weapon_effect + (max(_attack_pts - 1, 0) * 0.25);
    hit_link_weapon_effect = ENEMY_HIT_EFFECT.DAMAGE;
  }

  switch (hit_link_weapon_effect) {
    case 0.5: // Ignore but register hit
      hit_allowed_timer = 30;
      break;

    case ENEMY_HIT_EFFECT.IGNORE:
      hit_allowed = true;
      break;

    case ENEMY_HIT_EFFECT.NO_DAMAGE:
      instance_create_layer(hit_pos_x, hit_pos_y, "ObjsHigher_" + get_floor_level_string(floor_level), obj_wall_hit, { play_sound: true });
      hit_allowed_timer = 20;
      break;

    case ENEMY_HIT_EFFECT.DAMAGE:
      enemy_hit_knock_back(false, _damage);
      break;

    case ENEMY_HIT_EFFECT.STUN:
      enemy_hit_knock_back(true, 0);
      break;

    case ENEMY_HIT_EFFECT.STUN_DAMAGE:
      enemy_hit_knock_back(true, 2);
      break;

    case ENEMY_HIT_EFFECT.PUSH_BACK:
      enemy_hit_push_back(hit_link_weapon_class);
      break;

    case ENEMY_HIT_EFFECT.SHOCK_LINK:
      enemy_hit_shock_link();
      break;

    case ENEMY_HIT_EFFECT.FREEZE:
      enemy_update_state(ENEMY_STATE.FROZEN);
      break;

    case ENEMY_HIT_EFFECT.FIRE:
      enemy_update_state(ENEMY_STATE.ON_FIRE);
      break;

    case ENEMY_HIT_EFFECT.STONE:
      enemy_update_state(ENEMY_STATE.STONE);
      instance_create_layer(obj_center_x(), obj_center_y(), "ObjsHigher_" + get_floor_level_string(floor_level), obj_poof);
      sound_play(SND_CANE_MAGIC);
      break;

    case ENEMY_HIT_EFFECT.TRANSFORM:
      enemy_update_state(ENEMY_STATE.TRANSFORMED, hit_link_weapon_index);
      break;
  }

  hit = false;
}

/// @function enemy_hit_knock_back(_stun, _damage)
/// @desc Damages the enemy and knocks it back, breaking it if it was frozen.
/// @self Id.Instance
/// @param {Bool} _stun True to stun the enemy afterwards
/// @param {Real} _damage Energy to take away
function enemy_hit_knock_back(_stun, _damage) {
  var _shards, _poof_x, _poof_y, _sections;
  if (state == ENEMY_STATE.FROZEN) {
    var _layer = "ObjsHigher_" + get_floor_level_string(floor_level);

    switch (object_index) {
      case obj_enemy_guru:
        break;

      default:
        var _spr_w = sprite_get_width(sprite_index);
        var _spr_h = sprite_get_height(sprite_index);
        _shards = ceil((_spr_w * _spr_h) / 28); // The larger the enemy, the more shards

        repeat (_shards) {
          instance_create_layer(x, y_base, _layer, obj_ice_shard, { floor_level: floor_level, z: z });
        }
        _poof_x = x - sprite_get_xoffset(sprite_index) + (_spr_w / 2);
        _poof_y = y - sprite_get_yoffset(sprite_index) + (_spr_h / 2);
        instance_create_layer(_poof_x, _poof_y, layer, obj_poof_no_sound);
        break;

      case obj_enemy_rolling_spike:
        switch (dir) {
          case VERTICAL:
            _sections = W / 16;

            for (var i = 0; i < _sections; i++) {
              _shards = irandom_range(3, 5); // The larger the enemy, the more shards

              var _x = x + (i * 16);
              var _y = y_base + 8;
              repeat (_shards) {
                instance_create_layer(_x, _y, _layer, obj_ice_shard, { floor_level: floor_level, z: z });
              }
              _poof_x = _x;
              _poof_y = _y;
              instance_create_layer(_poof_x, _poof_y, layer, obj_poof_no_sound);
            }
            break;
          case HORIZONTAL:
            _sections = H / 16;

            for (var i = 0; i < _sections; i++) {
              _shards = irandom_range(3, 5); // The larger the enemy, the more shards

              var _x = x + 8;
              var _y = y_base + (i * 16);
              repeat (_shards) {
                instance_create_layer(_x, _y, _layer, obj_ice_shard, { floor_level: floor_level, z: z });
              }
              _poof_x = _x;
              _poof_y = _y;
              instance_create_layer(_poof_x, _poof_y, layer, obj_poof_no_sound);
            }
            break;
        }
        break;
    }

    sound_restart(SND_POT_SHATTER);

    enemy_destroy();
    if (item_holding != -1)
      enemy_destroy_spawn_item(item_holding, size);
    exit;
  }

  if (un_stun_when_hit) {
    un_stun_when_hit = false;
  }

  knock_back_color_frame = 0;
  knock_back_time = knock_back_time_len;

  if (knock_back_enabled) {
    vx = hit_dir_x * knock_back_v;
    vy = hit_dir_y * knock_back_v;
    if (!knock_back_ignore_z_rule)
      vz = -abs(vz); // So enemy moves back down after hit
  }

  energy -= _damage;

  hit_stun = _stun;

  if (hit_play_sound && !sound_is_playing(hit_sound))
    sound_play(hit_sound);

  enemy_update_state(ENEMY_STATE.KNOCK_BACK);
}

/// @function enemy_hit_push_back(_weapon)
/// @desc Pushes the enemy back without interrupting it.
/// @self Id.Instance
/// @param {Enum.LINK_WEAPON_CLASS} _weapon Weapon that hit
function enemy_hit_push_back(_weapon) {
  pushback_time = pushback_time_len;

  switch (_weapon) {
    default:
      pushback_time_len = 10;
      pushback_v = 3;
      break;
    case LINK_WEAPON_CLASS.BOMB:
      pushback_time_len = 15;
      pushback_v = 4;
  }
  vx = hit_dir_x * pushback_v;
  vy = hit_dir_y * pushback_v;

  enemy_update_state(ENEMY_STATE.PUSH_BACK);
}

/// @function enemy_recoil_link()
/// @desc Knocks Link away from an enemy that he just hit with his sword, like heavy enemies do in A Link to the Past.
/// Call it every frame, after the Step event of obj_enemy.
/// @self Id.Instance
function enemy_recoil_link() {
  if (!hit_started || hit_link_weapon_class != LINK_WEAPON_CLASS.SWORD || stop_watch || state == ENEMY_STATE.FROZEN || state == ENEMY_STATE.STONE)
    exit;

  var _dir = point_direction(x, y, obj_link.x, obj_link.y);
  with (obj_link) {
    switch (state) {
      case LINK_STATE.STAR:
      case LINK_STATE.HIT:
      case LINK_STATE.FALLING:
      case LINK_STATE.FALLING_OVER_EDGE:
        break;
      default:
        link_bounce_back(_dir, ENEMY_RECOIL_LINK_SPEED, ENEMY_RECOIL_LINK_FRAMES, false);
    }
  }
}

/// @function enemy_hit_shock_link()
/// @desc Shocks Link for touching an electric enemy. Call it with Link as other.
/// @self Id.Instance
function enemy_hit_shock_link() {
  enemy_update_state(ENEMY_STATE.SHOCK);

  link_shock(other.id, true);

  hit_allowed_timer = 20;
}

/// @function enemy_destroy()
/// @desc Destroys the enemy and counts the kill for the statistics and curse task.
/// @self Id.Instance
function enemy_destroy() {
  instance_destroy(id);
  destroyed = true;
  curse_check_task(CURSE_TASKS.KILL);
  global.stats_to_add[STAT.MONSTERS]++;
}

/// @function enemy_destroy_spawn_item(_item_class, _size, [_spawn_type], [_item_explosion_allowed])
/// @desc Creates the item an enemy leaves behind.
/// @self Id.Instance
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Enum.ENEMY_SIZE} _size Size of the enemy
/// @param {Enum.ITEM_SPAWN_TYPE} [_spawn_type] How the item appears (dropped, lifted, etc.)
/// @param {Bool} [_item_explosion_allowed] True if the drop may turn into an item explosion
function enemy_destroy_spawn_item(_item_class, _size, _spawn_type = ITEM_SPAWN_TYPE.DROP_SHORT, _item_explosion_allowed = true) {
  if (_item_class == -1 || _item_class == noone)
    exit;

  // Check if the spawn item is a stopwatch, if so, make sure there's enough enemies in the room
  if (_item_class == ITEM_CLASS.STOPWATCH) {
    if (!enemy_stopwatch_item_allowed())
      _item_class = probs_random_item_class_pot(true, true);
  }

  if (_size == ENEMY_SIZE.TINY) {
    // Spawn only simple items for tiny enemies, food is ok since only food class 0 will be generated from tiny enemies
    switch (_item_class) {
      case ITEM_CLASS.MAGIC_LARGE:
      case ITEM_CLASS.KINSTONE:
      case ITEM_CLASS.ORB:
      case ITEM_CLASS.GEM:
      case ITEM_CLASS.POP:
        _item_class = probs_random_item_class_pot(true, true);
        break;
    }
  }

  var _rupee_amount = 0;
  var _heart_amount = 0;
  var _magic_amount = 0;

  if (_item_explosion_allowed && (_size == ENEMY_SIZE.LARGE || _size == ENEMY_SIZE.MEDIUM) && !(global.level.Rooms[room_index].template_class == ROOM_TEMPLATE_CLASS.STAIRS && floor_level == UPPER)) { // Don't do item explosion if on upper level of stair template, if they drop over the rail they end up disappearing or getting stuck beneath the upper floor

    if (chance_roll(CHANCE_ENEMY_ITEM_EXPLOSION)) {
      switch (_item_class) {
        default:
          switch (_size) {
            case ENEMY_SIZE.LARGE:
              _rupee_amount = choose(0, 0, 0, 0, irandom_range(2, 12));
              _heart_amount = choose(0, 0, 0, 0, 0, 1, 1, 2);
              _magic_amount = choose(0, 0, 0, 0, 0, 1, 1, 2);
              break;

            case ENEMY_SIZE.MEDIUM:
              _rupee_amount = choose(0, 0, 0, 0, irandom_range(1, 6));
              _heart_amount = choose(0, 0, 0, 0, 0, 1);
              _magic_amount = choose(0, 0, 0, 0, 0, 1);
              break;
          }
          break;

        case ITEM_CLASS.RUPEE:
          switch (_size) {
            case ENEMY_SIZE.LARGE:
              _rupee_amount = irandom_range(5, 25);
              _heart_amount = choose(0, 0, 0, 0, 0, 1, 1, 2);
              _magic_amount = choose(0, 0, 0, 0, 0, 1, 1, 2);
              break;

            case ENEMY_SIZE.MEDIUM:
              _rupee_amount = irandom_range(2, 12);
              _heart_amount = choose(0, 0, 0, 0, 0, 1);
              _magic_amount = choose(0, 0, 0, 0, 0, 1);
              break;
          }
          break;

        case ITEM_CLASS.HEART:
          switch (_size) {
            case ENEMY_SIZE.LARGE:
              _heart_amount = choose(1, 1, 1, 1, 2, 2, 3);
              _rupee_amount = choose(0, 0, 0, 0, irandom_range(2, 12));
              _magic_amount = choose(0, 0, 0, 0, 0, 1, 1, 2);
              break;

            case ENEMY_SIZE.MEDIUM:
              _heart_amount = choose(1, 1, 1, 1, 2);
              _rupee_amount = choose(0, 0, 0, 0, irandom_range(1, 6));
              _magic_amount = choose(0, 0, 0, 0, 0, 1);
              break;
          }
          break;

        case ITEM_CLASS.MAGIC:
          switch (_size) {
            case ENEMY_SIZE.LARGE:
              _magic_amount = choose(1, 1, 1, 2, 2, 3);
              _rupee_amount = choose(0, 0, 0, 0, irandom_range(2, 12));
              _heart_amount = choose(0, 0, 0, 0, 0, 1, 1, 2);
              break;

            case ENEMY_SIZE.MEDIUM:
              _magic_amount = choose(1, 1, 1, 2);
              _rupee_amount = choose(0, 0, 0, 0, irandom_range(1, 6));
              _heart_amount = choose(0, 0, 0, 0, 0, 1);
              break;
          }
          break;
      }
    }
  }

  item_explosion(x, y_base, clamp(floor_level, LOWER, UPPER), item_from_enemy_size(_size), _rupee_amount, _heart_amount, _magic_amount, _item_class, _spawn_type);
}

/// @function enemy_stopwatch_item_allowed()
/// @desc Checks whether a stopwatch would be useful in this room.
/// @self Id.Instance
/// @return {Bool} True if there are at least two enemies it can stop
function enemy_stopwatch_item_allowed() {
  if (global.level.dungeon_template.Rooms[room_index].Section_ID != 0)
    return false;

  if (obj_link.star_active)
    return false;

  if (instance_exists(obj_item_stopwatch) || instance_exists(obj_item_star))
    return false;

  var _enemies_for_stop_watch = 0;
  with (obj_enemy) {
    switch (object_index) {
      case obj_enemy_guru_bar:
        return false;
    }
    if (enemy_good_for_special_attack(id) && state != ENEMY_STATE.FROZEN && size > ENEMY_SIZE.TINY)
      _enemies_for_stop_watch++;
  }

  return _enemies_for_stop_watch >= 2;
}

/// @function enemy_update_state(_new_state, [_variable])
/// @desc Switches the enemy to a new state and sets up everything that state needs.
/// @self Id.Instance
/// @param {Enum.ENEMY_STATE} _new_state State to switch to
/// @param {Any} [_variable] Extra value for states that need one
function enemy_update_state(_new_state, _variable = 0) {
  // An alarm that is already at 0 still runs after the enemy was frozen, and would switch it to another state. So only
  // the states for hitting and destroying it can replace the frozen state
  if (state == ENEMY_STATE.FROZEN) {
    switch (_new_state) {
      default:
        exit;
      case ENEMY_STATE.KNOCK_BACK:
      case ENEMY_STATE.TRANSFORMED:
      case ENEMY_STATE.HIT:
      case ENEMY_STATE.KILLED:
      case ENEMY_STATE.ON_FIRE:
        break;
    }
  }

  state = _new_state;

  var _poof_inst;
  switch (state) {
    case ENEMY_STATE.IDLE:
      enemy_state_idle();
      break;

    case ENEMY_STATE.WAKE:
      enemy_state_wake();
      break;

    case ENEMY_STATE.STANDING:
      enemy_state_stand();
      break;

    case ENEMY_STATE.WALKING:
      enemy_state_walk();
      break;

    case ENEMY_STATE.RUNNING:
      enemy_state_run();
      break;

    case ENEMY_STATE.ALERTED:
      enemy_state_alerted();
      break;

    case ENEMY_STATE.JUMPING:
      enemy_state_jump();
      break;

    case ENEMY_STATE.SHOOTING:
      enemy_state_shoot();
      break;

    case ENEMY_STATE.SLEEP:
      enemy_state_sleep();
      break;

    case ENEMY_STATE.KNOCK_BACK:
      switch (object_index) {
        case obj_enemy_zol:
          image_index = 1;
          break;
      }

      break;

    case ENEMY_STATE.STUNNED:
      switch (object_index) {
        default:
          stun_counter = stun_time;
          stunned_shake = false;
          un_stun_when_hit = true;
          stunned_shake_ini_x = x;
          break;
      }
      break;

    case ENEMY_STATE.SHOCK:
      switch (object_index) {
        case obj_enemy_buzz_blob:
          vx = 0;
          vy = 0;
          shock_counter = 90;
          shock_frame = 0;
          alarm[0] = -1;
          lighting_update_light_visible(room_index, light_index, true);
          lighting_update_light_pos(room_index, light_index, x, y - 7);
          break;

        case obj_enemy_bari:
          vx = 0;
          vy = 0;
          shock_counter = 90;
          alarm[0] = -1;
          break;
      }
      break;

    case ENEMY_STATE.FROZEN:
      switch (object_index) {
        case obj_enemy_guru:
        case obj_enemy_guru_bar:
        case obj_enemy_wallmaster:
          break;
      }

      vx = 0;
      vy = 0;
      stop_watch = true;
      hit_allowed = true;
      frozen_sparkle_counter = frozen_sparkle_time;
      enemy_transform_update();
      _poof_inst = instance_create_layer(obj_center_x(), obj_center_y(), effect_layer(floor_level), instance_exists(obj_poof) ? obj_poof_no_sound : obj_poof);
      _poof_inst.depth = depth - 5;
      sound_restart(SND_CANE_MAGIC);
      sound_restart(SND_CHICKEN_HIT);
      break;

    case ENEMY_STATE.ON_FIRE:
      if (object_index == obj_enemy_guru || object_index == obj_enemy_guru_bar)
        break;

      vx = 0;
      vy = 0;
      on_fire_counter = on_fire_time;
      on_fire_inst = instance_create_layer(x, y - 2, effect_layer(floor_level), obj_fire_effect, { floor_level: floor_level });
      on_fire_inst.sprite_index = spr_fire_effect_long;
      on_fire_inst.depth = depth - 5;
      sound_restart(SND_ENEMY_KILL);
      break;

    case ENEMY_STATE.TRANSFORMED:
      enemy_state_transformed(_variable);
      break;

    case ENEMY_STATE.STONE:
      hit_allowed = true;
      stoned = true;

      enemy_transform_update();

      break;
  }

  enemy_update_sprite(state);
}

/// @function enemy_state_idle()
/// @desc Starts the idle state for this enemy type.
/// @self Id.Instance
function enemy_state_idle() {
  switch (object_index) {
    case obj_enemy_delavant:
      alarm[1] = 60;
      break;

    case obj_enemy_kyameron_emitter:
      alarm[0] = idle_time;
      break;

    case obj_enemy_eyegore:
      image_index = 0;
      obj_set_image_speed(0);
      idle_delay = true;

      alarm[2] = 60;
      break;

    case obj_enemy_geldman:
      x = start_x;
      obj_set_y(start_y);
      allow_spawn = false;
      alarm[2] = 60;
      break;

    case obj_enemy_leever:
      alarm[0] = irandom_range(60, 180);
      break;

    case obj_enemy_soldier_mace:
      travel_speed = 0;
      image_index = 0;
      obj_set_image_speed(0);
      break;

    case obj_enemy_wallmaster:
      vx = 0;
      vy = 0;
      image_index = 1;
      alarm[0] = -1;
      alarm[1] = idle_frames;
      break;

    case obj_enemy_wizzrobe:
      is_visible = false;
      alarm[0] = sleep_delay;
      break;

    case obj_enemy_zol:
      obj_set_image_speed(0);
      break;
  }
}

/// @function enemy_state_wake()
/// @desc Starts the waking-up state for this enemy type.
/// @self Id.Instance
function enemy_state_wake() {
  switch (object_index) {
    case obj_enemy_armos:
      alarm[0] = 60;
      sound_play(SND_PUSH);
      break;

    case obj_enemy_delavant:
      is_visible = true;
      break;

    case obj_enemy_eyegore:
      image_index = 1;
      obj_set_image_speed(1);
      break;

    case obj_enemy_geldman:
      alarm[0] = 40;
      break;

    case obj_enemy_kyameron_emitter:
      alarm[1] = 90;
      break;

    case obj_enemy_leever:
      image_index = 0;
      break;

    case obj_enemy_wizzrobe:
      dir = dir_face_link();
      alarm[1] = spawn_delay;
      break;

    case obj_enemy_zol:
      obj_set_image_speed(1);
      // Link stepped close to Zol, so move Zol to Link's x/y position and then wake.
      // Check the new spawn position at Link's x/y to see if there's another Zol there.
      // If so, then move to position outside of other Zol. This is to prevent more than 1 zol teleporting to the same spot
      var _zol_inst = instance_place(obj_link.x, obj_link.y, obj_enemy_zol);
      if (_zol_inst != noone) {
        var _a = point_direction(x, y, obj_link.x, obj_link.y);
        var _inc_x = lengthdir_x(1, _a);
        var _inc_y = lengthdir_y(1, _a);
        while (!place_meeting(x + _inc_x, y + _inc_y, obj_enemy_zol)) {
          x = x + _inc_x;
          obj_set_y(y + _inc_y);
        }
      } else {
        x = obj_link.x;
        obj_set_y(obj_link.y);
      }
      break;
  }
}

/// @function enemy_state_stand()
/// @desc Starts the standing state for this enemy type.
/// @self Id.Instance
function enemy_state_stand() {
  vx = 0;
  vy = 0;

  switch (object_index) {
    case obj_enemy_buzz:
      if (alttp_logic)
        break;

      alarm[0] = (chance_roll(0.3) ? 1 : irandom_range(30, 90));
      break;

    case obj_enemy_chicken:
      alarm[0] = 60;
      image_index = 0;
      obj_set_image_speed(0);
      break;

    case obj_enemy_goriya:
      alarm[3] = irandom_range(60, 100);
      open_mouth = false;
      break;

    case obj_enemy_hinox:
      obj_set_image_speed(0);
      alarm[1] = 40;
      break;

    case obj_enemy_hover:
      alarm[0] = choose(45, 60, 75, 90);
      break;

    case obj_enemy_keese:
      can_fly = false;
      alarm[0] = (alttp_logic ? KEESE_REST_TIME : 60);
      alarm[2] = -1;

      layer = global.layer_id_objs_highest;
      floor_level = UPPER_LOWER;

      // Check for holes, if on hole, fly away
      var _on_wall_inst = collision_point(x, y_base, obj_wall, false, true);

      if (_on_wall_inst != noone) {
        if (_on_wall_inst.is_hole) {
          enemy_update_state(ENEMY_STATE.WALKING);
          break;
        }
      }

      // Check if on any tiles that may be above floors, if so keep on highest layer
      if (tilemap_get_at_pixel(global.tmid_tiles_ceiling, x, y_base) != 0)
        break;
      if (tilemap_get_at_pixel(global.tmid_tiles_highest, x, y_base) != 0)
        break;
      if (tilemap_get_at_pixel(global.tmid_tiles_higher, x, y_base) != 0)
        break;
      if (tilemap_get_at_pixel(global.tmid_decor_upper, x, y_base) != 0)
        break;
      if (tilemap_get_at_pixel(global.tmid_walls_upper, x, y_base) != 0)
        break;
      if (tilemap_get_at_pixel(global.tmid_stair_monuments_decor, x, y_base) != 0)
        break;
      if (tilemap_get_at_pixel(global.tmid_stair_monuments, x, y_base) != 0)
        break;
      if (tilemap_get_at_pixel(global.tmid_decor_lower, x, y_base) != 0)
        break;
      if (tilemap_get_at_pixel(global.tmid_walls_lower, x, y_base) != 0)
        break;

      // If on upper floor
      if (tilemap_get_at_pixel(global.tmid_floor_upper, x, y_base) != 0) {
        layer = global.layer_id_objs_upper;
        floor_level = UPPER;
        break;
      }

      // If on lower floor
      if (tilemap_get_at_pixel(global.tmid_floor_lower, x, y_base) != 0) {
        layer = global.layer_id_objs_lower;
        floor_level = LOWER;
        break;
      }

      break;

    case obj_enemy_kodongo:
      if (Type == 1 && !obj_link.cape)
        dir = dir_face_link();
      image_index = 0;
      obj_set_image_speed(0);
      alarm[0] = script[# 1, script_pos];
      script_pos = (script_pos + 1) mod script_len;
      break;

    case obj_enemy_octorok:
      obj_set_image_speed(0);
      alarm[1] = 30;
      break;

    case obj_enemy_pikit:
      alarm[0] = stand_pause + irandom_range(-10, 10);
      alarm[1] = can_shoot_pause;
      break;

    case obj_enemy_popo:
      if (alttp_logic)
        break;

      alarm[1] = irandom_range(60, 180);
      break;

    case obj_enemy_rat:
      alarm[0] = irandom_range(30, 160);
      break;

    case obj_enemy_ropa:
      alarm[0] = jump_delay;
      break;

    case obj_enemy_skeleton:
      switch (dir) {
        case DIR_UP:
        case DIR_DOWN:
          next_dir = choose(DIR_LEFT, DIR_RIGHT);
          break;
        case DIR_LEFT:
        case DIR_RIGHT:
          next_dir = choose(DIR_UP, DIR_DOWN);
          break;
      }
      head_dir = next_dir;
      alarm[1] = 32;
      obj_set_image_speed(0);
      break;

    case obj_enemy_snap_dragon:
      alarm[0] = 60;
      obj_set_image_speed(1);
      break;

    case obj_enemy_soldier_simple:
      obj_set_image_speed(0);
      soldier_update_head(soldier_simple_look_side_dir(dir));
      alarm[0] = 20;
      alarm[1] = -1;
      break;

    case obj_enemy_soldier_advanced:
      image_index = 0;
      obj_set_image_speed(0);
      standing_head_checks = 6;
      play_run_sound = true;
      alarm[1] = -1;
      alarm[3] = standin_head_turn_delay;
      alarm[4] = -1;
      break;

    case obj_enemy_soldier_mace:
      travel_speed = 0;
      soldier_update_dir(dir);
      alarm[0] = -1;
      alarm[1] = -1;
      alarm[3] = -1;
      alarm[4] = irandom_range(40, 160);
      obj_set_image_speed(0);
      if (instance_exists(weapon_inst))
        weapon_inst.state = state;
      break;

    case obj_enemy_tektite:
      alarm[0] = irandom_range(30, 90);
      break;

    case obj_enemy_zazak:
      obj_set_image_speed(0);
      soldier_update_head(soldier_simple_look_side_dir(dir));
      alarm[0] = 20;
      alarm[1] = -1;
      alarm[2] = -1;
      alarm[3] = -1;
      break;
  }
}

/// @function enemy_state_walk()
/// @desc Starts the walking state for this enemy type.
/// @self Id.Instance
function enemy_state_walk() {
  switch (object_index) {
    case obj_enemy_armos:
      image_index = 1;
      vz = jump_vz;
      gravity_status = true;
      break;

    case obj_enemy_bari:
      alarm[0] = (alttp_logic ? BARI_SHOCK_DELAY : irandom_range(120, 300));
      break;

    case obj_enemy_buzz:
      if (alttp_logic)
        break;

      gravity_status = true;
      if (choose(0, 1) == 0) {
        hops = irandom_range(1, 4);
        vz = 2;
        travel_speed = walk_speed;
      } else {
        hops = 1;
        vz = 3;
        travel_speed = jump_speed;
      }
      buzz_update_dir(random_dir());

      break;

    case obj_enemy_chicken:
      obj_set_image_speed(0.5);
      hops = irandom_range(2, 8);
      gravity_status = true;
      gravity_amount = -0.2;
      vz = jump_speed;
      chicken_pick_new_dir();
      break;

    case obj_enemy_crab:
      if (alttp_logic)
        break;

      crab_update_dir();
      break;

    case obj_enemy_eyegore:
      image_index = 0;
      obj_set_image_speed(1);
      eyegore_update_dir(dir_face_link());
      break;

    case obj_enemy_geldman:
      var _dir_to_link = point_direction(x, y, obj_link.x, obj_link.y);
      vx = lengthdir_x(travel_speed, _dir_to_link);
      vy = lengthdir_y(travel_speed, _dir_to_link);
      alarm[1] = 120;
      break;

    case obj_enemy_gibdo:
      gibdo_update_dir(dir_face_link());
      alarm[0] = irandom_range(60, 150);
      break;

    case obj_enemy_goriya:
      open_mouth = false;
      if (alttp_logic)
        break;

      goriya_update_dir(random_dir());
      break;

    case obj_enemy_helmasaur:
      if (alttp_logic)
        break;

      helmasaur_update_dir();
      alarm[0] = irandom_range(change_dir_delay_min, change_dir_delay_max);
      break;

    case obj_enemy_hinox:
      obj_set_image_speed(0.5);
      // Pick a direction that's moving away from walls
      var _dir_list = ds_list_create();
      var _buffer_len = 12;
      if (!place_meeting(x - _buffer_len, y, obj_wall) && !place_meeting(x, y - _buffer_len, obj_wall) && !place_meeting(x, y + _buffer_len, obj_wall))
        ds_list_add(_dir_list, DIR_LEFT);
      if (!place_meeting(x + _buffer_len, y, obj_wall) && !place_meeting(x, y - _buffer_len, obj_wall) && !place_meeting(x, y + _buffer_len, obj_wall))
        ds_list_add(_dir_list, DIR_RIGHT);
      if (!place_meeting(x, y - _buffer_len, obj_wall) && !place_meeting(x - _buffer_len, y, obj_wall) && !place_meeting(x + _buffer_len, y, obj_wall))
        ds_list_add(_dir_list, DIR_UP);
      if (!place_meeting(x, y + _buffer_len, obj_wall) && !place_meeting(x - _buffer_len, y, obj_wall) && !place_meeting(x + _buffer_len, y, obj_wall))
        ds_list_add(_dir_list, DIR_DOWN);
      ds_list_shuffle(_dir_list);
      hinox_update_dir(ds_list_size(_dir_list) == 0 ? random_dir() : _dir_list[| 0], walk_speed);
      ds_list_destroy(_dir_list);
      break;

    case obj_enemy_hoarder:
      if (!alttp_logic)
        hoarder_update_dir();
      break;

    case obj_enemy_hover:
      dir = (obj_link.cape ? irandom(359) : point_direction(x, y, obj_link.x, obj_link.y));
      travel_speed = speed_initial;
      vx = lengthdir_x(travel_speed, dir);
      vy = lengthdir_y(travel_speed, dir);
      facing_dir = vx < 0 ? -1 : 1;
      slowdown_speed = choose(0.05, 0.1, 0.2);
      break;

    case obj_enemy_keese:
      if (alttp_logic) {
        keese_start_flight();
      } else {
        dir = point_direction(x, y, obj_link.x, obj_link.y) + irandom_range(-30, 30);
        vx = lengthdir_x(travel_speed, dir);
        vy = lengthdir_y(travel_speed, dir);
        angle_dir = choose(-1, 1);
        alarm[1] = irandom_range(60, 120);
        alarm[2] = irandom_range(5, 45);
      }
      layer = global.layer_id_objs_highest;
      floor_level = UPPER_LOWER;
      break;

    case obj_enemy_kodongo:
      script[# 1, script_pos] = irandom_range(90, 200);
      dir = random_dir();
      enemy_update_v(walk_speed);
      image_index = 0;
      obj_set_image_speed(1);
      alarm[0] = script[# 1, script_pos];
      script_pos = (script_pos + 1) mod script_len;
      break;

    case obj_enemy_leever:
      alarm[1] = irandom_range(200, 400);
      leever_update_dir();
      break;

    case obj_enemy_octorok:
      octorok_update_dir(random_dir());
      obj_set_image_speed(1);
      shot_count = 0;
      alarm[0] = irandom_range(90, 200);
      alarm[1] = -1;
      alarm[2] = -1;
      alarm[3] = -1;
      alarm[4] = -1;
      break;

    case obj_enemy_popo:
      if (alttp_logic)
        break;

      alarm[1] = irandom_range(180, 320);
      var _d = irandom_range(0, 359);
      vx = lengthdir_x(max_speed, _d);
      vy = lengthdir_y(max_speed, _d);
      alarm[2] = move_delay;
      break;

    case obj_enemy_rat:
      rat_update_dir(random_dir());
      break;

    case obj_enemy_rope:
      rope_update_dir(random_dir());
      obj_set_image_speed(0.5);
      break;

    case obj_enemy_skeleton:
      skeleton_update_dir(next_dir);
      alarm[0] = irandom_range(4, 15) * 8;
      obj_set_image_speed(1);
      break;

    case obj_enemy_snap_dragon:
      obj_set_image_speed(0);
      image_index = 0;
      hops = irandom_range(2, 8);
      gravity_status = true;
      vz = jump_speed;
      snap_dragon_update_dir(random_dir());
      break;

    case obj_enemy_soldier_simple:
      obj_set_image_speed(0.5);
      travel_speed = walk_speed;
      soldier_update_dir(head_dir);
      alarm[1] = irandom_range(60, 200);
      break;

    case obj_enemy_soldier_advanced:
      obj_set_image_speed(0.5);
      travel_speed = walk_speed;
      soldier_update_dir(head_dir);
      soldier_update_weapon_sprite();
      alarm[2] = irandom_range(100, 500);
      alarm[4] = irandom_range(60, 400);
      break;

    case obj_enemy_soldier_mace:
      obj_set_image_speed(1);
      travel_speed = walk_speed;
      soldier_advanced_update_running_dir(false);
      strafe = false;
      spin_allowed = true;
      break;

    case obj_enemy_zazak:
      obj_set_image_speed(1);
      soldier_update_dir(head_dir);
      alarm[1] = irandom_range(30, 90);
      break;

    case obj_enemy_zirro:
      dir = chance_roll(0.6) ? dir_face_link() : random_dir(); // Hald the time pick Dir that's towards Link
      var _angle_offset = choose(-1, 0, 1);
      switch (dir) {
        case DIR_LEFT:
          vx = -travel_speed;
          vy = travel_speed * _angle_offset;
          break;
        case DIR_RIGHT:
          vx = travel_speed;
          vy = travel_speed * _angle_offset;
          break;
        case DIR_UP:
          vx = travel_speed * _angle_offset;
          vy = -travel_speed;
          break;
        case DIR_DOWN:
          vx = travel_speed * _angle_offset;
          vy = travel_speed;
          break;
      }
      alarm[0] = 48;
      break;

    case obj_enemy_zol:
      vx = 0;
      vy = 0;
      image_index = 1;
      obj_set_image_speed(0);
      zol_update_dir();
      alarm[0] = 20;
      break;
  }
}

/// @function enemy_state_run()
/// @desc Starts the running state for this enemy type.
/// @self Id.Instance
function enemy_state_run() {
  switch (object_index) {
    case obj_enemy_chicken:
      wall_collide_bounce = false;
      break;

    case obj_enemy_hinox:
      obj_set_image_speed(1);
      hinox_update_dir(dir_face_link(), run_speed);
      alarm[1] = -1;
      alarm[2] = -1;
      break;

    case obj_enemy_rope:
      rope_update_dir(random_dir());
      obj_set_image_speed(1);
      break;

    case obj_enemy_soldier_simple:
      obj_set_image_speed(1);
      travel_speed = run_speed;
      soldier_update_dir(head_dir);
      alarm[1] = irandom_range(60, 120);
      break;

    case obj_enemy_soldier_advanced:
      obj_set_image_speed(1);
      travel_speed = run_speed;
      soldier_advanced_update_running_dir();
      if (play_run_sound)
        sound_restart(SND_ENEMY_CHASE);
      play_run_sound = false;
      alarm[2] = -1;
      alarm[3] = -1;
      alarm[4] = -1;
      alarm[6] = 200;
      break;

    case obj_enemy_soldier_slasher:
      obj_set_image_speed(1);
      travel_speed = run_speed;
      soldier_advanced_update_running_dir();
      strafe = false;
      break;
  }
}

/// @function enemy_state_alerted()
/// @desc Starts the alerted state for this enemy type.
/// @self Id.Instance
function enemy_state_alerted() {
  switch (object_index) {
    case obj_enemy_soldier_simple:
      obj_set_image_speed(0);
      vx = 0;
      vy = 0;
      alarm[0] = -1;
      alarm[1] = -1;
      alarm[2] = 30;
      break;

    case obj_enemy_soldier_advanced:
      obj_set_image_speed(0);
      vx = 0;
      vy = 0;
      alarm[1] = -1;
      alarm[2] = -1;
      alarm[3] = -1;
      alarm[4] = -1;
      alarm[5] = 30;
      break;
  }
}

/// @function enemy_state_jump()
/// @desc Starts the jumping state for this enemy type.
/// @self Id.Instance
function enemy_state_jump() {
  gravity_status = true;

  switch (object_index) {
    case obj_enemy_chicken:
      layer = layer_get_id("Objs_" + get_floor_level_string(floor_level));
      picked_up = false;
      x = obj_link.x;
      z = 18;
      gravity_amount = -0.1;
      vz = 0.75;

      obj_set_y(obj_link.y - 1);
      switch (obj_link.facing) {
        case DIR_UP:
          vy = -speed_throw;
          break;
        case DIR_DOWN:
          vy = speed_throw;
          break;
        case DIR_LEFT:
          vx = -speed_throw;
          break;
        case DIR_RIGHT:
          vx = speed_throw;
          break;
      }
      dir = vx >= 0 ? 1 : -1;
      wall_collide_bounce = true;
      wall_collide_bounce_new_v_factor = 0.25;
      mask_index = spr_enemy_chicken; // It has no mask while Link holds it
      obj_set_image_speed(1);
      sound_play(SND_CHICKEN);
      sound_play(SND_CHICKEN_FLY);
      break;

    case obj_enemy_kyameron_emitter:
      image_index = 0;
      break;

    case obj_enemy_pikit:
      dir = random_dir();
      enemy_update_v(choose(speed1, speed2, speed3));
      vz = jump_speed;
      break;

    case obj_enemy_ropa:
      var _a = (obj_link.cape ? irandom(359) : point_direction(x, y_base, obj_link.x, obj_link.y));
      vx = lengthdir_x(1, _a);
      vy = lengthdir_y(1, _a);
      vz = choose(1, 2, 3);
      layer = global.layer_id_objs_highest;
      break;

    case obj_enemy_skeleton:
      dir = dir_face_link();
      head_dir = dir;
      vz = jump_speed;
      alarm[0] = -1;
      alarm[1] = -1;
      var _d = point_direction(obj_link.x, obj_link.y, x, y);
      vx = lengthdir_x(jump_speed + 0.25, _d);
      vy = lengthdir_y(jump_speed + 0.25, _d);
      layer = global.layer_id_objs_highest;
      sound_play(SND_THROW);

      break;

    case obj_enemy_tektite:
      tektite_update_dir(random_dir());
      layer = global.layer_id_objs_highest;
      vz = jump_z;
      hops = 1;
      break;

    case obj_enemy_zol:
      _a = point_direction(x, y_base, obj_link.x, obj_link.y);
      vx = lengthdir_x(1, _a);
      vy = lengthdir_y(1, _a);
      vz = 2;
      look_dir = vx >= 0 ? 1 : -1;
      image_index = 0;

      break;
  }
}

/// @function enemy_state_shoot()
/// @desc Starts the shooting state for this enemy type.
/// @self Id.Instance
function enemy_state_shoot() {
  switch (object_index) {
    case obj_boss_armos:
      if (obj_boss_armos_c.alttp_logic)
        break;

      obj_boss_armos_c.alarm[5] = -1;
      obj_boss_armos_c.alarm[6] = 8;
      break;

    case obj_enemy_delavant:
      shoot_counter = 0;
      enemy_shoot_red_ball(x, y);
      alarm[2] = shoot_delay;
      break;

    case obj_enemy_hinox:
      vx = 0;
      vy = 0;
      alarm[0] = -1;
      alarm[1] = -1;
      alarm[2] = 40;
      dir = dir_face_link();
      break;

    case obj_enemy_kodongo:
      vx = 0;
      vy = 0;
      fireball_count = 0;
      kodongo_shoot();
      alarm[0] = script[# 1, script_pos];
      script_pos = (script_pos + 1) mod script_len;
      break;

    case obj_enemy_octorok:
      shot_count = octorok_shots();
      alarm[0] = -1;
      alarm[1] = -1;
      alarm[2] = mouth_frame_delay;
      alarm[3] = -1;
      alarm[4] = -1;
      break;

    case obj_enemy_pikit:
      image_index = 0;
      obj_set_image_speed(1);
      shoot = false;
      can_shoot = true;
      alarm[0] = -1;
      alarm[1] = -1;
      break;

    case obj_enemy_skeleton:
      vx = 0;
      vy = 0;
      obj_set_image_speed(0);
      dir = dir_face_link();
      head_dir = dir;
      alarm[2] = 30;
      break;

    case obj_enemy_soldier_mace:
      image_index = 0;
      obj_set_image_speed(0);
      travel_speed = 0;
      alarm[0] = -1;
      alarm[1] = -1;
      if (!weapon_inst.spin) {
        weapon_inst.spin_dist = weapon_inst.spin_dist_start;
        weapon_inst.spin_angle = 0;
        alarm[2] = 60;
        spin_allowed = false;
      } else {
        spin_allowed = true;
      }

      break;

    case obj_enemy_wallmaster:
      var _dir = point_direction(x, y, obj_link.x, obj_link.y - 6);
      vx = lengthdir_x(attack_speed, _dir);
      vy = lengthdir_y(attack_speed, _dir);
      image_index = 0;
      alarm[0] = attack_frames;
      break;

    case obj_enemy_wizzrobe:
      is_visible = true;
      alarm[2] = 8;
      break;

    case obj_enemy_zazak:
      obj_set_image_speed(0);
      soldier_update_dir(dir_face_link());
      switch (dir) {
        case DIR_LEFT:
          head_spr = spr_enemy_zazak_shoot_head_left;
          break;
        case DIR_RIGHT:
          head_spr = spr_enemy_zazak_shoot_head_right;
          break;
        case DIR_DOWN:
          head_spr = spr_enemy_zazak_shoot_head_down;
          break;
      }
      vx = 0;
      vy = 0;
      alarm[0] = -1;
      alarm[1] = -1;
      alarm[2] = 30;
      break;

    case obj_enemy_zirro:
      vx = 0;
      vy = 0;
      alarm[0] = -1;
      alarm[1] = 24;
      zirro_shoot();
      break;
  }
}

/// @function enemy_state_sleep()
/// @desc Starts the sleeping state for this enemy type.
/// @self Id.Instance
function enemy_state_sleep() {
  switch (object_index) {
    case obj_enemy_delavant:
      image_index = image_number - 1;
      obj_set_image_speed(-1);
      dirt_inst.image_index = dirt_inst.image_number - 1;
      break;

    case obj_enemy_eyegore:
      vx = 0;
      vy = 0;
      dir = DIR_DOWN;
      image_index = 2.99;
      obj_set_image_speed(-1);
      alarm[0] = -1;
      break;

    case obj_enemy_geldman:
      alarm[1] = 0;
      image_index = 0;
      vx = 0;
      vy = 0;
      break;

    case obj_enemy_leever:
      image_index = 0;
      vx = 0;
      vy = 0;
      break;

    case obj_enemy_wizzrobe:
      image_index = 0;
      alarm[1] = spawn_delay;
      alarm[2] = -1;
      alarm[3] = -1;
      break;
  }
}

/// @function enemy_state_transformed(_variable)
/// @desc Replaces the enemy with what it was transformed into.
/// @self Id.Instance
/// @param {Any} _variable What the enemy turns into
function enemy_state_transformed(_variable) {
  enemy_destroy();

  enemy_destroy_spawn_item(item_holding, size, ITEM_SPAWN_TYPE.DROP_SCATTER);

  var _floor_level = clamp(floor_level, LOWER, UPPER); // Clamp in case enemy is UPPERLOWER (2)

  switch (_variable - 3) {
    case ENEMY_TRANSFORMATION.BOMB:
      var _bomb_inst = instance_create_layer(x, y_base - 4, "Objs_" + get_floor_level_string(_floor_level), obj_bomb, { floor_level: _floor_level });
      _bomb_inst.z = 8;
      _bomb_inst.vz = 1.25;
      _bomb_inst.state = PICKUP_OBJ_STATE.TRAVELLING;
      _bomb_inst.alarm[0] = BOMB_IGNITE_DELAY_WAND;
      break;

    case ENEMY_TRANSFORMATION.HEART:
      var _heart_piece = -1;

      var _hearts;
      switch (size) {
        case ENEMY_SIZE.TINY:
          _hearts = 1;
          break;
        case ENEMY_SIZE.SMALL:
          _hearts = choose(1, 1, 1, 2);
          break;
        case ENEMY_SIZE.MEDIUM:
          _hearts = choose(1, 1, 1, 2, 2);
          break;
        case ENEMY_SIZE.LARGE:
          _hearts = choose(1, 1, 2, 2, 3);
          if (chance_roll(0.015) && item_allowed(ITEM_CLASS.HEART_PIECE))
            _heart_piece = ITEM_CLASS.HEART_PIECE;
          break;
      }

      item_explosion(x, y_base, _floor_level, ITEM_FROM.ENEMY, 0, _hearts, 0, _heart_piece);

      break;

    case ENEMY_TRANSFORMATION.RUPEES:
      var _gem = -1;
      var _rupees;

      switch (size) {
        case ENEMY_SIZE.TINY:
          _rupees = irandom_range(1, 5);
          break;
        case ENEMY_SIZE.SMALL:
          _rupees = irandom_range(2, 8);
          break;
        case ENEMY_SIZE.MEDIUM:
          _rupees = irandom_range(3, 10);
          break;
        case ENEMY_SIZE.LARGE:
          _rupees = irandom_range(4, 15);
          if (chance_roll(0.05) && item_allowed(ITEM_CLASS.GEM))
            _gem = ITEM_CLASS.GEM;
          break;
      }

      if (object_index == obj_enemy_chicken)
        _rupees = irandom_range(3, 10);

      item_explosion(x, y_base, _floor_level, ITEM_FROM.ENEMY, _rupees,,, _gem);

      break;
  }

  var _poof_inst = instance_create_layer(obj_center_x(), obj_center_y(), effect_layer(_floor_level), obj_poof);
  _poof_inst.depth = depth - 5;
  sound_restart(SND_CANE_MAGIC);
}

/// @function enemy_update_v(_speed)
/// @desc Sets the enemy's velocity from its direction.
/// @self Id.Instance
/// @param {Real} _speed Speed in pixels per frame
function enemy_update_v(_speed) {
  vx = 0;
  vy = 0;
  switch (dir) {
    case DIR_LEFT:
      vx = -_speed;
      break;
    case DIR_RIGHT:
      vx = _speed;
      break;
    case DIR_UP:
      vy = -_speed;
      break;
    case DIR_DOWN:
      vy = _speed;
      break;
  }
}

/// @function enemy_link_in_sight(_dir, _offset, _distance)
/// @desc Checks whether Link is visible in front of the enemy.
/// @self Id.Instance
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
/// @param {Real} _offset How far to look to each side, in pixels
/// @param {Real} _distance How far to look ahead, in pixels
/// @return {Bool} True if the enemy sees Link
function enemy_link_in_sight(_dir, _offset, _distance) {
  if (!sight || floor_level != obj_link.floor_level || obj_link.cape)
    return false;

  // Checks a rectangle in front of enemy of width 2x_Offset at _distance away
  var _sight_x1, _sight_y1, _sight_x2, _sight_y2;
  switch (_dir) {
    case DIR_UP:
      _sight_x1 = x - _offset;
      _sight_y1 = y - _distance;
      _sight_x2 = x + _offset;
      _sight_y2 = y;
      break;
    case DIR_DOWN:
      _sight_x1 = x - _offset;
      _sight_y1 = y;
      _sight_x2 = x + _offset;
      _sight_y2 = y + _distance;
      break;
    case DIR_LEFT:
      _sight_x1 = x - _distance;
      _sight_y1 = y - 6 - _offset;
      _sight_x2 = x;
      _sight_y2 = y - 6 + _offset;
      break;
    case DIR_RIGHT:
      _sight_x1 = x;
      _sight_y1 = y - 6 - _offset;
      _sight_x2 = x + _distance;
      _sight_y2 = y - 6 + _offset;
      break;
  }

  return (collision_rectangle(_sight_x1, _sight_y1, _sight_x2, _sight_y2, obj_link, false, true) != noone);
}

/// @function enemy_reset(_room_index)
/// @desc Puts the enemies of a room back where they started.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function enemy_reset(_room_index) {
  with (obj_enemy) {
    // Skip the following enemies
    switch (object_index) {
      case obj_boss_armos:
      case obj_boss_moldorm:
      case obj_boss_moldorm_body_l:
      case obj_boss_moldorm_body_s:
      case obj_boss_moldorm_tail:
      case obj_enemy_guru:
      case obj_enemy_guru_bar:
      case obj_enemy_kyameron_moving:
      case obj_enemy_wallmaster:
        continue;
    }

    switch (object_index) {
      case obj_enemy_chicken:
        if (instance_exists(obj_link.item_holding)) {
          if (id == obj_link.item_holding.id)
            continue;
        }

        with (id) {
          enemy_update_state(ENEMY_STATE.WALKING);
          scared = false;
        }
        continue;
    }

    if (room_index == _room_index) {
      instance_destroy(id);

      var _inst = instance_create_layer(reset_start_x, reset_start_y, layer, object_index, { floor_level: self.floor_level,
        item_holding: self.item_holding,
        section_id: self.section_id,
        room_index: self.room_index });

      for (var i = 0; i < array_length(save_variables); i++) {
        var _var_name = save_variables[i];
        variable_instance_set(_inst, _var_name, variable_instance_get(id, _var_name));
      }
    }
  }

  with (obj_enemy_guru_bar) {
    if (room_index == _room_index) {
      var _inst = instance_create_layer(reset_start_x, reset_start_y, layer, object_index, { floor_level: self.floor_level,
        item_holding: self.item_holding,
        section_id: self.section_id,
        room_index: self.room_index,
        angle: self.angle,
        gurus_destroyed: self.gurus_destroyed });

      instance_destroy(id);
    }
  }
}

/// @function enemy_set_energy(_energy_index)
/// @desc Sets the enemy's energy and maximum energy.
/// @self Id.Instance
/// @param {Real} _energy_index Row of the hits-to-kill table that sets the enemy's energy
function enemy_set_energy(_energy_index) {
  energy_index = enemy_check_energy_index(_energy_index);
  energy_max = enemy_get_max_energy(energy_index);
  energy = energy_max;
}

/// @function enemy_transform_update()
/// @desc Refreshes an enemy's sprite and light after it turned back from a transformation.
/// @self Id.Instance
function enemy_transform_update() {
  if (variable_instance_exists(id, "light_index"))
    light_index = lighting_destroy_light(room_index, light_index);

  switch (object_index) {
    case obj_enemy_kyameron_emitter:
      sprite_index = spr_enemy_kyameron_emitter;
      break;

    case obj_enemy_zol:
      sprite_index = spr_enemy_zol;
      break;

    case obj_enemy_leever:
      sprite_index = spr_enemy_leever_walking;
      break;

    case obj_enemy_geldman:
      sprite_index = spr_enemy_geldman_walk;
      break;

    case obj_enemy_wizzrobe:
      is_visible = true;
      break;

    case obj_enemy_chicken:
      stop_watch = false;
      break;

    case obj_enemy_beamos:
      beamos_destroy_laser_lights();
      eye_light = lighting_destroy_light(room_index, eye_light);
      beamos_laser_reset();
      break;
  }
}

/// @function enemy_step_state()
/// @desc Runs the states all enemies share, such as stunned, frozen and on fire.
/// @self Id.Instance
function enemy_step_state() {
  switch (state) {
    case ENEMY_STATE.SHOCK:
      shock_counter--;
      if (shock_counter == 0)
        shock_done = true;

      break;

    case ENEMY_STATE.STUNNED:

      stun_counter--;

      if (stun_counter <= 60)
        stunned_shake = true;

      if (stunned_shake) {
        x += stunned_shake_dir;
        if (x >= stunned_shake_ini_x + 1 || x <= stunned_shake_ini_x - 1)
          stunned_shake_dir *= -1;
      }

      if (stun_counter == 0) {
        stunned_start = false;
        stunned_shake = false;
        un_stun_when_hit = false;
        stun_done = true;
      }

      break;

    case ENEMY_STATE.KNOCK_BACK:

      enemy_step_knock_back();

      break;

    case ENEMY_STATE.PUSH_BACK:

      pushback_time--;

      if (pushback_time <= 0) {
        vx = 0;
        vy = 0;
        hit_allowed = true;
        pushback = false;
        pushback_done = true;
      }

      break;

    case ENEMY_STATE.FROZEN:
      switch (object_index) {
        case obj_enemy_guru:
          guru_bar_inst.destroy_gurus = true;
          break;

        default:
          frozen_sparkle_counter--;
          if (frozen_sparkle_counter <= 0) {
            var _sparkle_inst = instance_create_layer(irandom_range(bbox_left, bbox_right), irandom_range(bbox_top, bbox_bottom), effect_layer(floor_level), obj_sparkle);
            _sparkle_inst.depth = depth - 5;
            frozen_sparkle_counter = frozen_sparkle_time;
          }
      }

      break;

    case ENEMY_STATE.ON_FIRE:

      switch (object_index) {
        case obj_enemy_guru:
          if (Type == 1)
            guru_bar_inst.destroy_gurus = true;
          break;

        default:
          on_fire_counter--;
          if (on_fire_counter <= 0) {
            if (item_holding != -1)
              enemy_destroy_spawn_item(item_holding, size);
            enemy_destroy();
          }
      }

      break;
  }
}

/// @function enemy_step_knock_back()
/// @desc Moves an enemy that was knocked back.
/// @self Id.Instance
function enemy_step_knock_back() {
  knock_back_time--;

  knock_back_color_frame = (knock_back_color_frame + 1) mod global.knock_back_color_frames;

  // Play kill sound a few frames in
  if (knock_back_time == knock_back_time_len - 5 && energy <= ENEMY_ENERGY_CONSIDERED_DEAD && !knock_back_ignore_destroy) {
    sound_restart(destroy_sound);
  }

  if (knock_back_time == 10) {
    var _stop = true;

    if (knock_back_ignore_z_rule && z > 0) {
      if (energy <= ENEMY_ENERGY_CONSIDERED_DEAD) {
        gravity_amount = 0;
        knock_back_time = 0;
      } else {
        _stop = false;
      }
    }

    if (_stop) {
      vx = 0;
      vy = 0;
    }
  }

  if (knock_back_time == 0) {
    if (energy <= ENEMY_ENERGY_CONSIDERED_DEAD) {
      if (!knock_back_ignore_destroy) {
        var _inst = instance_create_layer(obj_center_x(), obj_center_y(), "ObjsHighest", destroy_obj, { spawn_item: item_holding, size: size, y_base: y_base });
        _inst.floor_level = floor_level;
      }
      pre_destroyed = true;
      hit_allowed = false;
    } else {
      hit_allowed = true;
      pushback = false;
      if (stop_watch) {
        enemy_update_state(ENEMY_STATE.FROZEN);
        exit;
      } else if (stoned) {
        enemy_update_state(ENEMY_STATE.STONE);
        exit;
      } else if (hit_stun) {
        enemy_update_state(ENEMY_STATE.STUNNED);
        exit;
      }

      knock_back_done = true;
    }
  }

  // Flash colors a bit longer during the destroy_obj phase
  if (knock_back_time <= -8) {
    if (!destroy_ignore)
      enemy_destroy();
  }
}

/// @function enemy_weapon_effect_index(_weapon_class)
/// @desc Works out how this enemy reacts to the weapon right now.
/// @self Id.Instance
/// @param {Enum.LINK_WEAPON_CLASS} _weapon_class Weapon that hit the enemy
function enemy_weapon_effect_index(_weapon_class) {
  switch (object_index) {
    // Extra enemies you can hit when you have blood or master sword
    case obj_enemy_bubble:
    case obj_enemy_moving_spike_block:
    case obj_enemy_medusa:
    case obj_enemy_cannon:
      hit_link_weapon_effect = (sword_level(SWORDS.BLOOD) ? hit_link_weapon_effect[0] : hit_link_weapon_effect[1]);
      break;

    case obj_boss_armos:
      if (id == obj_boss_armos_c.last_armos_inst) {
        hit_link_weapon_effect = _weapon_class == LINK_WEAPON_CLASS.ARROW ? hit_link_weapon_effect[1] : hit_link_weapon_effect[0];
      } else {
        hit_link_weapon_effect = (state == ENEMY_STATE.JUMPING || state == ENEMY_STATE.SHOOTING ? hit_link_weapon_effect[0] : hit_link_weapon_effect[1]);
      }
      break;

    case obj_enemy_bari:
      hit_link_weapon_effect = ((!can_shock || sword_level(SWORDS.DRAGON) || obj_link.cape) ? hit_link_weapon_effect[0] : hit_link_weapon_effect[1]);
      break;
    case obj_enemy_buzz_blob:
      hit_link_weapon_effect = ((sword_level(SWORDS.DRAGON) || obj_link.cape) ? hit_link_weapon_effect[0] : hit_link_weapon_effect[1]);
      break;
    case obj_enemy_eyegore:
      hit_link_weapon_effect = (state == ENEMY_STATE.WALKING ? hit_link_weapon_effect[0] : hit_link_weapon_effect[1]);
      break;
    case obj_enemy_zol:
      hit_link_weapon_effect = ((state != ENEMY_STATE.IDLE && state != ENEMY_STATE.WAKE) ? hit_link_weapon_effect[0] : hit_link_weapon_effect[1]);
      break;

    case obj_enemy_armos:
    case obj_enemy_geldman:
    case obj_enemy_leever:
      hit_link_weapon_effect = (state == ENEMY_STATE.WALKING ? hit_link_weapon_effect[0] : hit_link_weapon_effect[1]);
      break;

    case obj_enemy_guru:
      switch (Type) {
        case 0: // Yellow guru
          hit_link_weapon_effect = (_weapon_class == LINK_WEAPON_CLASS.ICE ? hit_link_weapon_effect[0] : hit_link_weapon_effect[1]);
          break;
        case 1: // Blue guru
          hit_link_weapon_effect = (_weapon_class == LINK_WEAPON_CLASS.FIRE ? hit_link_weapon_effect[0] : hit_link_weapon_effect[1]);
          break;
        case 2: // Red guru
          hit_link_weapon_effect = ENEMY_HIT_EFFECT.IGNORE;
          break;
      }
      break;

    case obj_enemy_delavant:
      hit_link_weapon_effect = (state == ENEMY_STATE.IDLE ? hit_link_weapon_effect[1] : hit_link_weapon_effect[0]);
      break;

    case obj_enemy_helmasaur:
      if (dir == opposite_dir(obj_link.facing) && !sword_level(SWORDS.MASTER)) {
        instance_create_layer(x, y, "ObjsHigher_Upper", obj_wall_hit, { play_sound: true });
        hit_link_weapon_effect = hit_link_weapon_effect[1];
      } else {
        hit_link_weapon_effect = hit_link_weapon_effect[0];
      }
      break;

    case obj_enemy_soldier_advanced:
    case obj_enemy_soldier_slasher:
      hit_link_weapon_effect = (pushback ? hit_link_weapon_effect[1] : hit_link_weapon_effect[0]);
      break;

    case obj_enemy_wizzrobe:
      hit_link_weapon_effect = (state == ENEMY_STATE.SHOOTING ? hit_link_weapon_effect[0] : hit_link_weapon_effect[1]);
      break;

    case obj_boss_aghanim:
      hit_link_weapon_effect = (state == ENEMY_STATE.STANDING || state == ENEMY_STATE.SHOOTING ? hit_link_weapon_effect[0] : hit_link_weapon_effect[1]);
      break;
  }
}

/// @function enemy_get_hit_box([_touching_link])
/// @desc Returns the area in which the enemy is hit and hurts Link with the "ALttP Hitbox" option.
/// @self Id.Instance
/// @param {Bool} [_touching_link] True for the area that touches Link, false for the one that his weapons hit
/// @return {Array<Real>} Left, top, right and bottom edge in room pixels, or undefined if nothing can touch the enemy
function enemy_get_hit_box(_touching_link = false) {
  if ((mask_index == -1 ? sprite_index : mask_index) == spr_empty_mask)
    return undefined;

  if (object_index == obj_enemy_rolling_spike) {
    var _inset_x = (W > H ? ROLLING_SPIKE_HIT_BOX_INSET : 0);
    var _inset_y = (W > H ? 0 : ROLLING_SPIKE_HIT_BOX_INSET);
    return [floor(x) + _inset_x, floor(y) + _inset_y, floor(x) + W - _inset_x, floor(y) + H - _inset_y];
  }

  var _data = global.enemy_hit_boxes[? object_index];
  if (_data == undefined)
    return [bbox_left, bbox_top, bbox_right, bbox_bottom];

  var _index = _data.hit_box;
  if (_touching_link && _index == ENEMY_HIT_BOX.BODY)
    _index = ENEMY_HIT_BOX.BODY_TOUCH;

  var _box = global.alttp_hit_boxes[_index];
  var _left = floor(x) - 8 + _box[0];
  var _top = floor(y) + _data.offset_y + _box[1];
  return [_left, _top, _left + _box[2], _top + _box[3]];
}

/// @function enemy_touches_link(_x, _y)
/// @desc Checks whether the enemy touches Link with the areas of the "ALttP Hitbox" option.
/// @self Id.Instance
/// @param {Real} _x X position of Link
/// @param {Real} _y Y position of Link
/// @return {Bool} True if it does
function enemy_touches_link(_x, _y) {
  var _box = enemy_get_hit_box(true);
  if (_box == undefined)
    return false;

  var _left = floor(_x) + LINK_ALTTP_HIT_BOX_X;
  var _top = floor(_y) + LINK_ALTTP_HIT_BOX_Y;
  return _box[0] <= _left + LINK_ALTTP_HIT_BOX_SIZE && _box[2] >= _left &&
    _box[1] <= _top + LINK_ALTTP_HIT_BOX_SIZE && _box[3] >= _top;
}
