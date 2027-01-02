/// @function kinstone_main_set_index(_index)
/// @desc Sets the color of the kinstone door and its light.
/// @self Id.Instance
/// @param {Enum.KINSTONE_COLOR} _index Color to set
function kinstone_main_set_index(_index) {
  item_set_index(_index);

  var _r = 0;
  var _g = 0;
  var _b = 0;
  switch (image_index) {
    case KINSTONE_COLOR.GREEN:
      _g = 0.5;
      _r = 0.15;
      _b = 0.15;
      break;
    case KINSTONE_COLOR.BLUE:
      _b = 0.6;
      _r = 0.2;
      _g = 0.2;
      break;
    case KINSTONE_COLOR.RED:
      _r = 0.65;
      _g = 0.25;
      _b = 0.25;
      break;
    case KINSTONE_COLOR.GOLD:
      _r = 0.6;
      _g = 0.5;
      _b = 0.1;
      break;
  }

  lighting_update_light_rgb(room_index, light_index, [_r, _g, _b]);
}

/// @function kinstone_update()
/// @desc Lets the kinstone float up and down and updates its light.
/// @self Id.Instance
function kinstone_update() {
  sprite_y = base_y - (4 * dsin(t)) - 4;
  t = (t + 5) mod 360;

  lighting_update_light_radius(room_index, light_index, 1.0 + ((base_y - sprite_y) / 30.0));
}

/// @function kinstone_step_fuse_done()
/// @desc Gives the reward once both kinstone halves are joined.
/// @self Id.Instance
function kinstone_step_fuse_done() {
  var _contents_from;
  switch (Index) {
    case KINSTONE_COLOR.GREEN:
      _contents_from = ITEM_FROM.KINSTONE_GREEN;
      break;
    case KINSTONE_COLOR.BLUE:
      _contents_from = ITEM_FROM.KINSTONE_BLUE;
      break;
    case KINSTONE_COLOR.RED:
      _contents_from = ITEM_FROM.KINSTONE_RED;
      break;
    case KINSTONE_COLOR.GOLD:
      _contents_from = ITEM_FROM.KINSTONE_GOLD;
      break;
  }
  var _treasure_inst = treasure_create(room_index, x - 16, y + 18, RANDOM_ITEM, true,,, _contents_from, _contents_from);
  _treasure_inst = treasure_create(room_index, x, y + 18, RANDOM_ITEM, true,,, _contents_from, _contents_from);

  lighting_update_light_rgb(room_index, light_index, [treasure_light_color, treasure_light_color, treasure_light_color]);

  var _slot = inventory_find_item(ITEM_CLASS.KINSTONE, Index);
  inventory_add(ITEM_CLASS.KINSTONE, Index, -1, _slot);

  // If the kinstone exists in the map items list, then delete it
  var i = ds_list_find_index(global.large_map_items, id);
  if (i != -1)
    ds_list_delete(global.large_map_items, i);

  global.paused = false;

  state = KINSTONE_STATE.TREASURE_LIGHT;

  with (obj_link)
    link_update_state(LINK_STATE.STANDING);

  alarm[3] = 90;
}
