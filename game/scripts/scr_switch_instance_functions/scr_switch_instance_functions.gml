// Feather disable GM2064

/// @function crystal_create(_room_index, _x, _y)
/// @desc Creates a crystal switch.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @return {Id.Instance} The switch
function crystal_create(_room_index, _x, _y) {
  var _floor_level_str = get_floor_level_string(_x, _y);
  var _layer = "ObjsFloor_" + _floor_level_str;
  var _inst = instance_create_layer(_x + 8, _y + 16, _layer, obj_crystal_switch, { room_index: _room_index });
  _inst.wall_inst = wall_obj_create(_layer, _x, _y, 2, 2);
  _inst.wall_inst.floor_level = get_floor_level_id(_floor_level_str);

  if (global.switch_add) {
    CURRENT_ROOM.switch_inst.hidden_obj_inst = _inst;
    _inst.visible = false;
    _inst.is_switch_crystal = true;
    _inst.wall_inst.block_link = false;
    _inst.wall_inst.block_enemies = false;
    _inst.wall_inst.block_projectiles = false;
    _inst.wall_inst.is_hidden_obj = true;
    _inst.alarm[1] = -1; // Sparkle alarm
  } else {
    crystal_create_light(_inst);

    // Add crystal to large map items so we can draw the icon if Link has a compass
    ds_list_add(global.large_map_items, _inst);
  }

  return _inst;
}

/// @function crystal_update_light_color()
/// @desc Shows the active color on the crystal and its light.
/// @self Id.Instance
function crystal_update_light_color() {
  image_index = global.level.switch_block_active_color;

  switch (image_index) {
    case 0:
      lighting_update_light_rgb(room_index, light_id, red_color);
      break;
    case 1:
      lighting_update_light_rgb(room_index, light_id, blue_color);
      break;
  }
}

/// @function switch_activate(_action, _inst)
/// @desc Runs the action of a switch in the current room.
/// @self Id.Instance
/// @param {Enum.SWITCH_ACTION} _action Action to run
/// @param {Id.Instance} _inst Hidden object to reveal, or noone
/// @return {Bool} True if it did something
function switch_activate(_action, _inst) {
  switch (_action) {
    case SWITCH_ACTION.OPEN_DOORS:
      var _doors_opened = false;
      with (obj_door) {
        if (room_index == global.current_room_index && Status == DOOR_STATUS.CLOSED && !entrance) {
          open = true;
          _doors_opened = true;
        }
      }

      // Like in A Link to the Past, torches play the secret sound, and other switches a click in the center
      if (_doors_opened) {
        if (object_index == obj_torch)
          sound_play(SND_SECRET);
        else
          sound_play(SND_CRYSTAL_HIT, false, 1, 1, 0);
      }
      return true;

    case SWITCH_ACTION.REVEAL_HIDDEN_OBJ:

      if (_inst == noone)
        break; // For safe measure. If this function is called to reveal a treasure, the inst should always be given

      _inst.visible = true;
      sound_play(SND_CHEST_APPEAR);

      switch (global.level.Rooms[_inst.room_index].switch_inst.hidden_obj_type) {
        case SWITCH_HIDDEN_OBJ_TYPE.TREASURE:

          _inst.wall_inst.block_link = true;
          _inst.wall_inst.block_projectiles = true;
          _inst.wall_inst.block_enemies = true;
          _inst.is_switch_treasure = false;
          treasure_set_sprite_index(_inst);

          return true;

        case SWITCH_HIDDEN_OBJ_TYPE.CRYSTAL:

          _inst.wall_inst.block_link = true;
          _inst.wall_inst.block_projectiles = true;
          _inst.wall_inst.block_enemies = true;
          _inst.is_switch_crystal = false;
          _inst.sprite_index = spr_crystal_switch; // Crystal might be a block in disguise, so switch sprite index on reveal
          crystal_create_light(_inst);
          _inst.alarm[1] = 1;
          ds_list_add(global.large_map_items, _inst);
          return true;

        case SWITCH_HIDDEN_OBJ_TYPE.WARP:
          _inst.is_switch_warp = false;
          for (var i = 0; i < 3; i++) {
            lighting_update_light_visible(room_index, _inst.light_index[i], true);
          }
          ds_list_add(global.large_map_items, _inst);
          return true;

        case SWITCH_HIDDEN_OBJ_TYPE.DOOR:

          return true;
      }

      break;
  }

  return false;
}
