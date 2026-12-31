/// @function pickup_obj_reveal_contents()
/// @desc Releases whatever is hidden in or under the object, and removes its wall.
/// @self Id.Instance
function pickup_obj_reveal_contents() {
  if (wall_obj != noone)
    instance_destroy(wall_obj);

  if (contents_obj != -1) {
    if (contents_obj == ITEM_CLASS.STOPWATCH) {
      if (!enemy_stopwatch_item_allowed())
        contents_obj = probs_random_item_class_pot(true, true);
    }
    var _item_inst = item_spawn(contents_obj, contents_obj_x, contents_obj_y, ITEM_FROM.POT, ITEM_SPAWN_TYPE.DROP_SHORT, floor_level);
    _item_inst.layer = global.layer_id_objs_highest;
    _item_inst.visible = true;
    contents_obj = -1;
  }
}

/// @function pickup_obj_init_throw()
/// @desc Starts the flight of an object Link has thrown.
/// @self Id.Instance
function pickup_obj_init_throw() {
  wall_collided = false;
  bounces = 2;

  z = 18;
  vz = vz_init;

  mask_index = sprite_index; // It was set to empty mask when Link picked up item, so set it back

  state = PICKUP_OBJ_STATE.TRAVELLING;
}

/// @function pickup_obj_check_room_index()
/// @desc Keeps the room of a carried object up to date, moving its light to the new room.
/// @self Id.Instance
function pickup_obj_check_room_index() {
  if (id == obj_link.item_holding) {
    var _y = y - 5;

    var _room_index = dungeon_get_room_index(x, _y);

    if (room_index != _room_index) {
      if (light_index != -1) {
        lighting_destroy_light(room_index, light_index);
        light_index = lighting_create_light(_room_index, x, _y, light_strength, [light_r, light_g, light_b]);
      }
      room_index = _room_index;
    }
  }
}

/// @function pickup_obj_reset_to_item(_item_obj)
/// @desc Turns a thrown or placed object back into an item on the floor.
/// @self Id.Instance
/// @param {Asset.GMObject} _item_obj Item object to look up
function pickup_obj_reset_to_item(_item_obj) {
  var _item_inst = instance_create_layer(x, y_base, "Objs_" + floor_level_str, _item_obj, { from: from });

  with (_item_inst) {
    floor_level = other.floor_level;
    item_set_index(other.Index);
  }

  instance_destroy(id);
}

/// @function pot_create(_room_index, _x, _y, _item_class, [_in_section])
/// @desc Creates a pot with its wall, and the floor switch below it if one is due.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Bool} [_in_section] True to stay inside the room's active section
/// @return {Id.Instance} The pot
function pot_create(_room_index, _x, _y, _item_class, _in_section = false) {
  var _floor_level_str = get_floor_level_string(_x, _y);
  var _floor_level = get_floor_level_id(_floor_level_str);

  var _water_level_tmid = get_floor_level_tmid("Tiles_Water", _x, _y);
  var _decor_level_tmid = get_floor_level_tmid("Tiles_Decor", _x, _y);

  var _layer_doors = "ObjsDoors_" + _floor_level_str;
  var _layer_floor = "ObjsFloor_" + _floor_level_str;

  // Floor base
  if (global.xmas)
    draw_tile_block(_decor_level_tmid, _x, _y, 9, 2, 2, 2);
  else
    draw_tile_block(_water_level_tmid, _x, _y, 1, 2, 2, 2);

  if (global.switch_add && (CURRENT_ROOM.switch_inst.Type == SWITCH_TYPE.FLOOR_SWITCH || CURRENT_ROOM.switch_inst.Type == SWITCH_TYPE.FLOOR_SWITCH_MONUMENT)) {
    CURRENT_ROOM.switch_inst.inst = instance_create_layer(_x, _y, _layer_floor, obj_floor_switch);
    CURRENT_ROOM.switch_inst.inst.action = CURRENT_ROOM.switch_inst.action;
    CURRENT_ROOM.switch_inst.inst.room_index = _room_index;
    global.switch_add = false;
    _item_class = -1;
  }

  var _pot_inst = instance_create_layer(_x + 8, _y + 12, _layer_doors, obj_pot);
  if (_item_class != -1)
    _pot_inst.contents_obj = _item_class;

  _pot_inst.Index = (global.xmas ? choose(2, 3) : global.level.pot_style);
  _pot_inst.floor_level = _floor_level;
  _pot_inst.in_section = _in_section;

  var _wall_inst = wall_obj_create(_layer_floor, _x, _y, 2, 2);
  _wall_inst.floor_level = _floor_level;
  _wall_inst.block_items = false;
  _wall_inst.block_projectiles = false;

  _pot_inst.wall_obj = _wall_inst; // Save wall inst so we can destroy it after pot is grabbed

  return _pot_inst;
}

/// @function pickup_obj_step_travelling()
/// @desc Moves a thrown object, and breaks it on what it hits.
/// @self Id.Instance
/// @return {Bool} True if the caller has to stop here
function pickup_obj_step_travelling() {
  if (destroyed_by_exit_room && dungeon_get_room_index(x, y_base) != room_index) {
    state = PICKUP_OBJ_STATE.IDLE;
    instance_destroy(id);
    return true;
  }

  vz += g;
  z += vz;

  x += vx;
  obj_set_y(y_base + vy);

  draw_shadow = true;

  var _collision_inst = check_projectile_collision(floor_level);
  if (_collision_inst != noone) {
    if (destroy_on_contact) {
      state = PICKUP_OBJ_STATE.DESTROYED;
      return false;
    }
  }

  if (item_over_hole() && z <= 1) {
    item_fall_in_hole();
    return true;
  }

  if (item_check_pond_water())
    return true;

  item_check_floor_level_switch();

  if (bounces > 0 && z <= 0) {
    z = 0;

    if (destroy_on_contact) {
      state = PICKUP_OBJ_STATE.DESTROYED;
      return false;
    }

    vx /= 3;
    vy /= 3;
    vz = bounces * 0.5;
    bounces--;

    if (bounces <= 0) {
      bounces = 0;
      vx = 0;
      vy = 0;
      state = PICKUP_OBJ_STATE.STOPPED;
      layer = layer_get_id("Objs_" + floor_level_str);
      mask_index = sprite_index;
      return false;
    }
  }

  if (!wall_collided && check_wall_collide) {
    var _wall_inst = instance_place(x, y_base, obj_wall);

    if (_wall_inst != noone) {
      if (_wall_inst.block_items && (floor_level == _wall_inst.floor_level || (floor_level == LOWER && _wall_inst.floor_level == UPPER) || _wall_inst.floor_level == UPPER_LOWER)) {
        var _hit_speed = sqrt(abs(vx) + abs(vy)) * .8;

        if (_wall_inst.Position == DIR_LEFT) {
          vx = _hit_speed * (vx < 0 ? wall_bounce_factor : 1);
          vy = 0;
        } else if (_wall_inst.Position == DIR_RIGHT) {
          vx = -_hit_speed * (vx > 0 ? wall_bounce_factor : 1);
          vy = 0;
        } else if (_wall_inst.Position == DIR_TOP) {
          vy = _hit_speed * (vy < 0 ? wall_bounce_factor : 1);
          vx = 0;
        } else if (_wall_inst.Position == DIR_BOTTOM) {
          vy = -_hit_speed * (vy > 0 ? wall_bounce_factor : 1);
          vx = 0;
        } else if (_wall_inst.Position == DIR_TOP_LEFT) {
          vx = _hit_speed;
          vy = _hit_speed;
        } else if (_wall_inst.Position == DIR_TOP_RIGHT) {
          vx = -_hit_speed;
          vy = _hit_speed;
        } else if (_wall_inst.Position == DIR_BOTTOM_LEFT) {
          vx = _hit_speed;
          vy = -_hit_speed;
        } else if (_wall_inst.Position == DIR_BOTTOM_RIGHT) {
          vx = -_hit_speed;
          vy = -_hit_speed;
        } else if (_wall_inst.Position == DIR_NONE) {
          vx *= -wall_bounce_factor;
          vy *= -wall_bounce_factor;
        }

        wall_collided = true;
        if (destroy_on_contact) {
          state = PICKUP_OBJ_STATE.DESTROYED;
          return false;
        }
      }
    }
  }

  return false;
}
