// Feather disable GM2064

/// @function item_get(_item_class, [_item_index], [_amount])
/// @desc Gives Link an item: pickups take effect right away, everything else goes into the inventory.
/// @self Id.Instance
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} [_item_index] Variant of the item inside its class (e.g. a SWORDS or POTION value)
/// @param {Real} [_amount] Amount to apply
/// @return {Bool} False if there is no room for it
function item_get(_item_class, _item_index = 0, _amount = 1) {
  var _got_item = global.item_data[_item_class].Type == ITEM_TYPE.PICKUP ? item_consume(_item_class, _item_index, _amount) : inventory_add(_item_class, _item_index, _amount);

  return _got_item;
}

/// @function item_consume(_item_class, [_item_index], [_amount])
/// @desc Applies the effect of an item, such as healing or adding rupees.
/// @self Id.Instance
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} [_item_index] Variant of the item inside its class (e.g. a SWORDS or POTION value)
/// @param {Real} [_amount] Amount to apply
/// @return {Bool} True if the item was used up
function item_consume(_item_class, _item_index = 0, _amount = 1) {
  var _item_consumed = true;

  switch (_item_class) {
    case ITEM_CLASS.RUPEE:
      var _rupee_multiplier = pendant_check(PENDANT.WEALTH) ? WEALTH_MULTIPLIER : 1;

      var _rupee_amount = ceil(_amount * _rupee_multiplier);

      curse_check_task(CURSE_TASKS.COLLECT, ITEM_CLASS.RUPEE, _rupee_amount);

      if (curse_check(CURSE_EFFECTS.RUPEES_NO_VALUE) && !global.curse_treasure_rupees)
        _rupee_amount = 0;
      global.curse_treasure_rupees = false;

      rupees_add(_rupee_amount);

      global.stats_to_add[STAT.RUPEES] += _rupee_amount;

      break;

    case ITEM_CLASS.HEART:
      curse_check_task(CURSE_TASKS.COLLECT, ITEM_CLASS.HEART);

      var _curse_hearts_hurt = curse_check(CURSE_EFFECTS.HEARTS_REDUCE_HEALTH);

      if (_curse_hearts_hurt && (obj_link.invincible || obj_link.state == LINK_STATE.STAR))
        break;

      if (_curse_hearts_hurt) {
        health_add(-0.5);
        if (obj_link.state == LINK_STATE.DEAD)
          break;
        link_update_state(LINK_STATE.HIT);
        link_bounce_back(0, 0, 10, false);
      } else {
        health_add(1);
      }
      break;

    case ITEM_CLASS.BAG_SLOT:
      add_inventory_slot();
      break;

    case ITEM_CLASS.HEART_PIECE:
      curse_check_task(CURSE_TASKS.COLLECT, ITEM_CLASS.HEART_PIECE);
      heart_piece_add();
      break;

    case ITEM_CLASS.FAIRY:
      health_add(8);
      audio_play_sound_stopall(snd_fairy_get);
      break;

    case ITEM_CLASS.ARROWS:
      var _arrows = global.inventory.ItemData[_item_class];
      var _max_amount = inventory_max_amount(_item_class);
      if (_amount > 0 && _arrows.Amount[0] == _max_amount)
        return false;
      _arrows.Amount[0] = min(_arrows.Amount[0] + _amount, _max_amount);
      break;

    case ITEM_CLASS.KEY:
      // Inf. Keys cheat
      if (cheat_on("Cheat_Inf_Keys"))
        break;

      var _keys = global.inventory.ItemData[ITEM_CLASS.KEY];
      _keys.Amount += _amount;
      if (_keys.Amount > MAX_KEYS)
        _keys.Amount = MAX_KEYS;
      if (_keys.Amount <= 0)
        _keys.Amount = 0;
      break;

    case ITEM_CLASS.SPECIAL_KEY:
      inventory_delete_item_class(ITEM_CLASS.SPECIAL_KEY);
      break;

    case ITEM_CLASS.MAGIC:
      magic_add(MAGIC_AMOUNT_BASE_UNIT);
      break;

    case ITEM_CLASS.MAGIC_LARGE:
      magic_add(MAGIC_AMOUNT_HALF);
      break;

    case ITEM_CLASS.FOOD:
      health_add(food_hearts(_item_index));
      if (_item_index == FOOD.GOLDEN_EGG)
        item_consume(ITEM_CLASS.RUPEE, 0, GOLDEN_EGG_RUPEES);
      break;

    case ITEM_CLASS.POP:
      health_add(POP_HEARTS);
      break;

    case ITEM_CLASS.POTION:
      switch (_item_index) {
        case POTION.HEALTH:
          health_add(CHALLENGE_MAX_HEARTS);
          break;
        case POTION.MAGIC:
          magic_add(MAGIC_AMOUNT_MAX);
          break;
        case POTION.HEALTH_MAGIC:
          health_add(CHALLENGE_MAX_HEARTS);
          magic_add(MAGIC_AMOUNT_MAX);
          break;
        case POTION.MILK:
          health_add(MILK_HEARTS);
          break;
        case POTION.ANTIDOTE:
          msg_box("Oof, tastes awful! You are now uncursed!",, snd_antidote, curse_done);
          break;
      }
      break;

    case ITEM_CLASS.STOPWATCH:
      with (obj_enemy) {
        switch (object_index) {
          case obj_enemy_wallmaster:
            continue;
        }

        if (state == ENEMY_STATE.FROZEN || state == ENEMY_STATE.ON_FIRE)
          continue;

        enemy_update_state(ENEMY_STATE.FROZEN);
      }
      with (obj_enemy_guru_bar) {
        enemy_update_state(ENEMY_STATE.FROZEN);
      }
      with (obj_enemy_beamos) {
        beamos_destroy_laser_lights();
      }
      break;

    case ITEM_CLASS.STAR:
      with (obj_link)
        link_update_state(LINK_STATE.STAR);
      break;

    default:
      _item_consumed = false;
      break;
  }

  return _item_consumed;
}

/// @function item_over_hole()
/// @desc Checks whether the caller's center is over a hole.
/// @self Id.Instance
/// @return {Bool} True over a hole
function item_over_hole() {
  return (tilemap_get_at_pixel(global.tmid_floor_lower, obj_center_x(), obj_center_y()) == 0);
}

/// @function item_fall_in_hole()
/// @desc Destroys the caller with a sparkle and falling sound.
/// @self Id.Instance
function item_fall_in_hole() {
  instance_create_layer(obj_center_x(), obj_center_y(), "ObjsHigher_Upper", obj_sparkle);
  audio_play_sound_stopall(snd_fall);
  instance_destroy(id);
}

/// @function item_check_pond_water()
/// @desc Checks whether the caller landed in a gem pond, and throws it in if so.
/// @self Id.Instance
/// @return {Bool} True if it landed in a pond
function item_check_pond_water() {
  if (z >= 1)
    return false;

  var _pond_inst = noone;
  with (obj_gem_pond_water) {
    if (point_in_rectangle(other.x, other.y, x, y, X2, Y2)) {
      _pond_inst = instance_position(x, y, id);
      break;
    }
  }

  if (_pond_inst != noone) {
    instance_create_layer(x, y, "Objs_" + floor_level_str, obj_water_splash, { pal_index: (_pond_inst.tile_gid == TEMPLATE_OBJ_GID.WISH_POND ? 1 : 0) });

    switch (object_index) {
      case obj_gem:
        _pond_inst.gems_in_water[Index]++;
        if (_pond_inst.tile_gid == TEMPLATE_OBJ_GID.GEM_POND && gems_in_pond(_pond_inst) >= 2) {
          instance_create_layer(_pond_inst.x + (_pond_inst.W / 2), _pond_inst.y + (_pond_inst.H / 2), "Objs_" + floor_level_str, obj_zora, { gem_combo: get_gem_combo(_pond_inst) });
        }
        break;
      case obj_wish_stone:
        if (_pond_inst.tile_gid == TEMPLATE_OBJ_GID.WISH_POND) {
          instance_create_layer(_pond_inst.x + (_pond_inst.W / 2), _pond_inst.y + (_pond_inst.H / 2), "System", obj_fairy_queen, { room_index });
          with (obj_link)
            link_update_state(LINK_STATE.IDLE);
          global.paused = true;
        }
        break;
    }
    instance_destroy(id);
    return true;
  }

  return false;
}

/// @function item_check_water()
/// @desc Updates whether the caller is standing in water, with a splash when it lands.
/// @self Id.Instance
function item_check_water() {
  if (z > 2) {
    in_water = false;
    exit;
  }

  var _in_water = on_water_tile(floor_level == UPPER ? global.tmid_water_upper : global.tmid_water_lower, x, y_base);

  if (in_water && !_in_water) {
    in_water = false;
  } else if (!in_water && _in_water) {
    in_water = true;
    if (obj_camera.in_view(x, y_base) && !instance_exists(obj_inventory)) {
      audio_play_sound_stopall(snd_water_walk);
    }
  }
}

/// @function item_check_floor_level_switch()
/// @desc Moves the caller to the lower floor when it drops off the upper one.
/// @self Id.Instance
function item_check_floor_level_switch() {
  if (z <= 13 && floor_level == UPPER) {
    var _floor_level_base = get_floor_level_id(x, y_base);
    var _floor_level_centre = get_floor_level_id(obj_center_x(), obj_center_y());

    if (_floor_level_base == _floor_level_centre) { // Item base could be on lower floor while centre is on Upper causing item to go under upper floor partially, so only switch if both points are on the same floor level
      floor_level = get_floor_level_id(x, y_base);
      floor_level_str = get_floor_level_string(floor_level);
      layer = layer_get_id("Objs_" + floor_level_str);
    }
  }
}

/// @function item_set_index(_new_index)
/// @desc Sets the variant of an item and shows the matching frame.
/// @self Id.Instance
/// @param {Real} _new_index Variant to set
function item_set_index(_new_index) {
  Index = _new_index;
  image_index = Index;
}

/// @function item_spawn_animation_start()
/// @desc Prepares the movement an item makes when it appears.
/// @self Id.Instance
function item_spawn_animation_start() {
  if (spawn_animation_init) {
    switch (spawn_type) {
      case ITEM_SPAWN_TYPE.DROP_SHORT:
        z = 2;
        vz = 1.75;
        g = -0.14;
        spawn_bounces = 1;
        break;

      case ITEM_SPAWN_TYPE.DROP_HIGH:
        z = 16;
        g = -0.14;
        spawn_bounces = 2;
        break;

      case ITEM_SPAWN_TYPE.DROP_VERY_HIGH:
        z = 32;
        g = -0.14;
        spawn_bounces = 2;
        break;

      case ITEM_SPAWN_TYPE.DROP_SCATTER:

        vz = 2.75;
        g = -0.2;
        spawn_bounces = 2;
        var _angle = irandom(359);
        var _speed = random_range(0.2, 0.6);
        vx = lengthdir_x(_speed, _angle);
        vy = lengthdir_y(_speed, _angle);
        break;

      case ITEM_SPAWN_TYPE.DROP_SKY:
        x = global.current_room.x + 128;
        obj_set_y(global.current_room.y + 128);
        z = 128;
        vz = -2;
        break;

      case ITEM_SPAWN_TYPE.DROP_ZORA:
        vz = 3.4;
        g = -0.2;
        spawn_bounces = 2;
        vx = random_range(-0.1, 0.1);
        vy = random_range(0.9, 1.1);
        break;

      case ITEM_SPAWN_TYPE.FLOAT:
        vz = 0.25;
        z_end = 8;
        Lighting = false;
        shadow_spr = spr_empty_mask;
        get_sound = noone;
        global.paused = true;
        break;
    }

    spawn_animation = true;
    spawn_animation_init = false;
  }
}

/// @function item_spawn_animation_step()
/// @desc Moves an item that is appearing.
/// @self Id.Instance
/// @return {Bool} True if the caller has to stop here
function item_spawn_animation_step() {
  if (spawn_animation) {
    if (spawn_type == ITEM_SPAWN_TYPE.DROP_SKY && global.paused)
      return true;

    wall_collision(collided_wall_list, vx, 0, obj_wall);
    wall_collide_x = (ds_list_size(collided_wall_list) > 0);
    if (wall_collide_x)
      vx *= -1;

    wall_collision(collided_wall_list, 0, vy, obj_wall);
    wall_collide_y = (ds_list_size(collided_wall_list) > 0);
    if (wall_collide_y)
      vy *= -1;

    x += vx;
    vz += g;
    z += vz;

    switch (spawn_type) {
      case ITEM_SPAWN_TYPE.DROP_SKY:
        if (z <= 8)
          get_allowed = true;
        break;

      case ITEM_SPAWN_TYPE.APPEAR:
        alpha += 0.005;
        if (alpha >= 1) {
          alpha = 1;
          spawn_animation_finish = true;
        } else {
          return true;
        }
        break;
    }

    switch (spawn_type) {
      case ITEM_SPAWN_TYPE.FLOAT:
      case ITEM_SPAWN_TYPE.DROP_SHORT:
      case ITEM_SPAWN_TYPE.DROP_ZORA:
      case ITEM_SPAWN_TYPE.DROP_SKY:
        break;

      default:

        if (item_over_hole() && z <= 1) {
          item_fall_in_hole();
          return true;
        }

        if (item_check_pond_water())
          return true;

        item_check_floor_level_switch();

        break;
    }

    if (z <= 0) {
      z = 0;

      if (spawn_bounces == 0) {
        spawn_animation = false;
        spawn_animation_finish = true;
      } else {
        spawn_bounces--;
        get_allowed = true;
        vz = -vz * 0.6;
      }
    }

    if (z >= z_end) {
      z = z_end;
      vz = 0;
      alarm[0] = 60;
      spawn_animation = false;
    }

    obj_set_y(y_base + vy);
  }

  return false;
}

/// @function item_spawn_animation_end()
/// @desc Makes an item ready to be picked up once it has appeared.
/// @self Id.Instance
function item_spawn_animation_end() {
  if (spawn_animation_finish) {
    switch (spawn_type) {
      case ITEM_SPAWN_TYPE.DROP_SHORT:
      case ITEM_SPAWN_TYPE.DROP_HIGH:
      case ITEM_SPAWN_TYPE.DROP_SCATTER:
      case ITEM_SPAWN_TYPE.DROP_SKY:
        layer = layer_get_id("Objs_" + get_floor_level_string(floor_level));
        break;

      case ITEM_SPAWN_TYPE.FLOAT:

        var _from_any_treasure = from_any_treasure(from);

        if (_from_any_treasure && class != ITEM_CLASS.KEY) {
          treasure_limiter_update(class);
          item_get_dialogue(class, Index, Amount);
        }

        var _item_got = item_get(class, Index, Amount);

        if (_item_got)
          curse_get_item_uncurse_msg(class, Index);

        instance_destroy(id);

        // If there's no inventory space from treasure item, then drop it behind Link
        if (_from_any_treasure && !_item_got) {
          var _drop_pos = item_drop_pos();
          var _item_inst = item_drop(_drop_pos[0], _drop_pos[1], class, Index, Amount, ITEM_FROM.TREASURE);
          _item_inst.get_show_dialogue = false;
        }

        if (from_any_treasure_chest(from)) {
          curse_check_task(CURSE_TASKS.TREASURES);
        }

        if (!instance_exists(obj_dialogue_box)) {
          with (obj_link)
            link_update_state(LINK_STATE.STANDING);
          global.paused = false;
        }

        break;
    }

    spawn_animation_finish = false;
    spawning = false;
  }
}
