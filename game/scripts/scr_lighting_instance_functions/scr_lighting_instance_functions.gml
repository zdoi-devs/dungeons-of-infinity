/// @function lighting_get_room_status(_room_index)
/// @desc Decides whether a room is dark, from the challenges, the level and chance.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @return {Bool} True if the room needs lighting
function lighting_get_room_status(_room_index) {
  if (!global.global_lighting)
    return false;

  if (global.save_level)
    return true;

  if (global.challenge_options[CHALLENGE_OPTION.DARKNESS] >= CHALLENGE_OPTION_DARKNESS.ALL_DARK)
    return true;

  if (global.level.Index == DUNGEON_LEVEL.VILLAGE)
    return global.village_lighting_map[CURRENT_ROOM.GridY][CURRENT_ROOM.GridX];

  if (global.level.Index == DUNGEON_LEVEL.MINES)
    return CURRENT_ROOM.template_sub_class != ROOM_TEMPLATE_CLASS_MINES.HOUSE;

  if (template_check(_room_index, ROOM_TEMPLATE_CLASS.SPECIAL, ROOM_TEMPLATE_CLASS_SPECIAL.FAIRY) ||
    template_check(_room_index, ROOM_TEMPLATE_CLASS.SPECIAL, ROOM_TEMPLATE_CLASS_SPECIAL.GEM_POND) ||
    template_check(_room_index, ROOM_TEMPLATE_CLASS.SPECIAL, ROOM_TEMPLATE_CLASS_SPECIAL.SHOP)) {
    return false;
  }

  if (template_check(_room_index, ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.BOSS, "Moldorm"))
    return true;

  if (CURRENT_ROOM.template_class == ROOM_TEMPLATE_CLASS.OTHER)
    return false;

  var _p = 0.25 + (global.challenge_options[CHALLENGE_OPTION.DARKNESS] * 0.3);

  switch (global.level.Index) {
    case DUNGEON_LEVEL.START:
    case DUNGEON_LEVEL.AGHANIM2:
      return false;

    case DUNGEON_LEVEL.CASTLE:
      _p = global.challenge_options[CHALLENGE_OPTION.DARKNESS] * 0.45;
      break;

    case DUNGEON_LEVEL.CASTLE_BASEMENT:
    case DUNGEON_LEVEL.CASTLE_JAILS:
      _p += 0.1;
      break;

    case DUNGEON_LEVEL.SEWERS:
    case DUNGEON_LEVEL.WATER_TEMPLE:
    case DUNGEON_LEVEL.AGHANIM1:
      _p += 0.15;
      break;

    case DUNGEON_LEVEL.RUINS:
      _p += 0.2;
      break;

    case DUNGEON_LEVEL.CATACOMBS:
    case DUNGEON_LEVEL.MOLDORMS_LAIR:
      return true;
  }

  return chance_roll(_p);
}

/// @function lighting_create_light(_room_index, _x, _y, _radius, _rgb, [_visible])
/// @desc Adds a light to a room.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @param {Real} _radius Radius of the light
/// @param {Array} _rgb Light color, as [red, green, blue]
/// @param {Bool} [_visible] True if the light starts turned on
/// @return {Real} Index of the light, or -1 if the room cannot hold any more
function lighting_create_light(_room_index, _x, _y, _radius, _rgb, _visible = true) {
  if (_room_index == -1)
    return -1;

  var _light_index = array_pop(CURRENT_ROOM.lights_unused_indexes);

  if (_light_index == undefined) {
    if (CURRENT_ROOM.lights_last_index >= MAX_ROOM_LIGHTS - 1)
      return -1; // No more space for another lights

    _light_index = ++CURRENT_ROOM.lights_last_index;
  }

  lighting_update_light_pos(_room_index, _light_index, _x, _y);
  lighting_update_light_radius(_room_index, _light_index, _radius);
  lighting_update_light_rgb(_room_index, _light_index, _rgb);
  if (!_visible)
    lighting_update_light_visible(_room_index, _light_index, false);

  return _light_index;
}

/// @function lighting_destroy_light(_room_index, _light_index)
/// @desc Removes a light from a room. Store the result in the variable that held the index if the owner
/// lives on.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Real} _light_index Index of the light, as returned by lighting_create_light
/// @return {Real} Always -1
function lighting_destroy_light(_room_index, _light_index) {
  // Reminder to set the object's lightindex back to -1 after you destroy the light if the object doesn't also get destroyed

  if (_light_index == -1)
    return -1;

  // _Light.Status
  lighting_update_light_rgb(_room_index, _light_index, [0.0, 0.0, 0.0]);

  if (_light_index == CURRENT_ROOM.lights_last_index) {
    CURRENT_ROOM.lights_last_index--;
  } else {
    array_push(CURRENT_ROOM.lights_unused_indexes, _light_index);
  }

  return -1; // so we can use light_index = DestroyLight(), which would reset the object's light_index back to -1 if the object doesn't get destroyed after and still needs the light_index variable
}

/// @function lighting_update_light_pos(_room_index, _light_index, _x, _y)
/// @desc Moves a light.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Real} _light_index Index of the light, as returned by lighting_create_light
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
function lighting_update_light_pos(_room_index, _light_index, _x, _y) {
  if (_light_index == -1)
    exit;

  var _array_pos = _light_index * 3;

  CURRENT_ROOM.lights_pos[_array_pos] = _x;
  CURRENT_ROOM.lights_pos[_array_pos + 1] = _y;
  CURRENT_ROOM.lights_changed = true;
}

/// @function lighting_update_light_rgb(_room_index, _light_index, _rgb)
/// @desc Changes the color of a light.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Real} _light_index Index of the light, as returned by lighting_create_light
/// @param {Array} _rgb Light color, as [red, green, blue]
function lighting_update_light_rgb(_room_index, _light_index, _rgb) {
  if (_light_index == -1)
    exit;

  var _array_pos = _light_index * 3;

  CURRENT_ROOM.lights_rgb[_array_pos] = _rgb[0];
  CURRENT_ROOM.lights_rgb[_array_pos + 1] = _rgb[1];
  CURRENT_ROOM.lights_rgb[_array_pos + 2] = _rgb[2];

  CURRENT_ROOM.lights_rgb_old[_array_pos] = _rgb[0];
  CURRENT_ROOM.lights_rgb_old[_array_pos + 1] = _rgb[1];
  CURRENT_ROOM.lights_rgb_old[_array_pos + 2] = _rgb[2];

  CURRENT_ROOM.lights_changed = true;
}

/// @function lighting_update_light_radius(_room_index, _light_index, _radius)
/// @desc Changes the radius of a light.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Real} _light_index Index of the light, as returned by lighting_create_light
/// @param {Real} _radius Radius of the light
function lighting_update_light_radius(_room_index, _light_index, _radius) {
  if (_light_index == -1)
    exit;

  var _array_pos = _light_index * 3;
  CURRENT_ROOM.lights_pos[_array_pos + 2] = _radius;
  CURRENT_ROOM.lights_changed = true;
}

/// @function lighting_update_light_visible(_room_index, _light_index, _status)
/// @desc Turns a light on or off without forgetting its color.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Real} _light_index Index of the light, as returned by lighting_create_light
/// @param {Bool} _status True to turn it on
function lighting_update_light_visible(_room_index, _light_index, _status) {
  if (_light_index == -1)
    exit;

  var _array_pos = _light_index * 3;

  if (_status) {
    CURRENT_ROOM.lights_rgb[_array_pos] = CURRENT_ROOM.lights_rgb_old[_array_pos];
    CURRENT_ROOM.lights_rgb[_array_pos + 1] = CURRENT_ROOM.lights_rgb_old[_array_pos + 1];
    CURRENT_ROOM.lights_rgb[_array_pos + 2] = CURRENT_ROOM.lights_rgb_old[_array_pos + 2];
  } else {
    CURRENT_ROOM.lights_rgb[_array_pos] = 0.0;
    CURRENT_ROOM.lights_rgb[_array_pos + 1] = 0.0;
    CURRENT_ROOM.lights_rgb[_array_pos + 2] = 0.0;
  }

  CURRENT_ROOM.lights_changed = true;
}

/// @function lighting_set_torch(_is_lit)
/// @desc Lights a torch or puts it out at once, without the effect for when Link lights it.
/// @self Id.Instance
/// @param {Bool} _is_lit True to light it
function lighting_set_torch(_is_lit) {
  var _burning_index = lighting_get_burning_index();
  if (_burning_index != -1)
    array_delete(global.level.Rooms[room_index].burning_torches, _burning_index, 1);

  lit = _is_lit;
  Lighting = false;
  sprite_index = (lit ? spr_torch_lit : spr_torch);

  light_r = lit ? light_max_r : 0;
  light_g = lit ? light_max_g : 0;
  light_b = lit ? light_max_b : 0;
  light_strength = (lit ? light_strength_max : 0);
  lighting_update_light_rgb(room_index, light_index, [light_r, light_g, light_b]);
  lighting_update_light_radius(room_index, light_index, light_strength);
}

/// @function lighting_start_burning()
/// @desc Starts the time of a torch that Link has just lit, independent of all other torches.
/// @self Id.Instance
function lighting_start_burning() {
  array_push(global.level.Rooms[room_index].burning_torches, { inst: id, frames: lighting_get_torch_burn_frames() });
}

/// @function lighting_get_burning_index()
/// @desc Finds a torch in the list of burning torches of its room.
/// @self Id.Instance
/// @return {Real} Index in the list, or -1 if the torch has no time running
function lighting_get_burning_index() {
  for (var i = 0; i < array_length(global.level.Rooms[room_index].burning_torches); i++) {
    if (global.level.Rooms[room_index].burning_torches[i].inst == id)
      return i;
  }

  return -1;
}

/// @function lighting_get_torch_burn_frames()
/// @desc Returns how long a torch burns with the ALttP Lighting option. The better lamp makes it last much longer.
/// @return {Real} Frames
function lighting_get_torch_burn_frames() {
  var _lamp_index = global.inventory.ItemData[ITEM_CLASS.LAMP].Index; // -1 if a beam lit the torch and Link has no lamp
  return global.lighting_torch_burn_frames[clamp(_lamp_index, 0, array_length(global.lighting_torch_burn_frames) - 1)];
}
