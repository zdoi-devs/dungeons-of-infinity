/// @description obj_inventory Create Event - Inventory screen

depth = -1000;

X = obj_camera.X + global.inventory.Bags[INVENTORY_BAG.MAIN].X;
Y = obj_camera.Y + global.inventory.Bags[INVENTORY_BAG.MAIN].Y;

global.inventory.Bags[INVENTORY_BAG.MAIN].Status = INVENTORY_BAG_STATUS.OPENING;
global.inventory.Bags[INVENTORY_BAG.MAIN].Position = 0;

open_speed = 0.10;

bag_count[INVENTORY_BAG.FOOD] = inventory_count_bag_items(INVENTORY_BAG.FOOD);
bag_count[INVENTORY_BAG.BOMBS] = inventory_count_bag_items(INVENTORY_BAG.BOMBS);
bag_count[INVENTORY_BAG.PENDANTS] = inventory_count_bag_items(INVENTORY_BAG.PENDANTS);
bag_count[INVENTORY_BAG.GEMS] = inventory_count_bag_items(INVENTORY_BAG.GEMS);

// If cursor is inside special bag and there's no items, then move cursor outside of bag
switch (global.inventory.SlotSelected[0]) {
  case INVENTORY_BAG.FOOD:
  case INVENTORY_BAG.BOMBS:
  case INVENTORY_BAG.PENDANTS:
  case INVENTORY_BAG.GEMS:
    if (bag_count[global.inventory.SlotSelected[0]] == 0) {
      global.inventory.SlotSelected[1] = global.inventory.SlotSelected[0];
      global.inventory.SlotSelected[0] = INVENTORY_BAG.MAIN;
    }
    break;
}

inventory_update();

// Disable top row slots that don't have items, enable the rest.
var i;
for (i = 0; i < global.inventory.Bags[INVENTORY_BAG.MAIN].Columns; i++) {
  var _slot = global.inventory.Bags[INVENTORY_BAG.MAIN].Slots[i];

  switch (i) {
    default:
      _slot.Enabled = false;
      break;
    case INVENTORY_BAG.GEAR:
      _slot.Enabled = true;
      break;
    case INVENTORY_BAG.FOOD:
      _slot.Enabled = global.inventory.ItemData[ITEM_CLASS.FOOD_BAG].Owns[0];
      break;
    case INVENTORY_BAG.BOMBS:
      _slot.Enabled = global.inventory.ItemData[ITEM_CLASS.BOMB_BAG].Owns[0];
      break;
    case INVENTORY_BAG.PENDANTS:
      _slot.Enabled = global.inventory.ItemData[ITEM_CLASS.PENDANT_BAG].Owns[0];
      break;
    case INVENTORY_BAG.GEMS:
      _slot.Enabled = global.inventory.ItemData[ITEM_CLASS.GEM_BAG].Owns[0];
      break;
  }
}

// Make sure to close any bag that's still open and isn't selected
var _bag_index_selected = global.inventory.SlotSelected[0];
var _slot_index_selected = global.inventory.SlotSelected[1];

for (var _bag_index = 0; _bag_index < INVENTORY_BAGS; _bag_index++) {
  if (_bag_index == INVENTORY_BAG.MAIN)
    continue;

  var _bag = global.inventory.Bags[_bag_index];

  var _open_bag = (_bag_index_selected == INVENTORY_BAG.MAIN && _slot_index_selected == _bag_index) || (_bag_index_selected != INVENTORY_BAG.MAIN && _bag_index_selected == _bag_index);

  if (_open_bag) {
    _bag.Status = INVENTORY_BAG_STATUS.OPEN;
    _bag.Position = 1;
  } else {
    _bag.Status = INVENTORY_BAG_STATUS.CLOSED;
    _bag.Position = 0;
  }
}

hover_debounce = true;
menu_enable = false;

menu_items = 4;
menu_item_grid = ds_grid_create(2, menu_items); // x0 = menu caption, x1 = enable status
i = 0;
menu_item_grid[# 0, i] = text_get("inventory.equip"); menu_item_grid[# 1, i] = true;
menu_item_grid[# 0, ++i] = text_get("inventory.use"); menu_item_grid[# 1, i] = true;
menu_item_grid[# 0, ++i] = text_get("inventory.drop"); menu_item_grid[# 1, i] = true;
menu_item_grid[# 0, ++i] = text_get("inventory.info"); menu_item_grid[# 1, i] = true;

menu_seperator = string_repeat(" ", 3);
menu_str = "";
menu_item_pos[0] = 0;
draw_set_font(global.font_small);
for (i = 0; i < menu_items; i++) {
  menu_item_w[i] = string_width(menu_item_grid[# 0, i]);
  menu_str += (menu_item_grid[# 0, i] + (i < menu_items - 1 ? menu_seperator : ""));
  menu_item_pos[i + 1] = string_width(menu_str);
}
menu_str_w = string_width(menu_str);
menu_x = X + ((global.inventory.Bags[INVENTORY_BAG.MAIN].W - menu_str_w) / 2) + 1;
menu_text_y = Y + global.inventory.Bags[INVENTORY_BAG.MAIN].H - 13;

menu_selection_index = 0;

fan = INVENTORY_FAN_STATUS.NONE;
fan_x_offset = INVENTORY_SLOT_W + 12;
fan_position = 0;

audio_play_sound(snd_pickup, 1, false);

db_script = 0;
db_init = false;
db_started = false;

//------INFO------

/// @function db_script_function_inventory_item_info()
/// @desc Returns the name and description of the selected item.
/// @return {String} The text
function db_script_function_inventory_item_info() {
  var _bag_index = global.inventory.SlotSelected[0];
  var _slot_index = global.inventory.SlotSelected[1];

  var _bag = global.inventory.Bags[_bag_index];
  var _slot = _bag.Slots[_slot_index];

  var _item_class = _slot.ItemClass;
  var _item_index = _slot.ItemIndex;
  var _item_amount = _slot.Amount;

  return text_get("item.info_box", [item_name(_item_class, _item_index, _item_amount), item_info(_item_class, _item_index)]);
}

db_script_info = ds_grid_create(3, 2);
i = 0;

var _addr = 0; db_script_info[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE; db_script_info[# ++i, _addr] = method(self, db_script_function_inventory_item_info); db_script_info[# ++i, _addr] = 1; i = 0;
_addr = 1; db_script_info[# 0, _addr] = DB_SCRIPT_CODE.END; db_script_info[# ++i, _addr] = 0; i = 0;

global.paused = true;
