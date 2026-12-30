/// @description obj_inventory Create Event - Inventory screen

depth = -1000;

var _bags = global.inventory.Bags;
var _main_bag = _bags[INVENTORY_BAG.MAIN];
var _selected = global.inventory.SlotSelected;

X = obj_camera.X + _main_bag.X;
Y = obj_camera.Y + _main_bag.Y;

_main_bag.Status = INVENTORY_BAG_STATUS.OPENING;
_main_bag.Position = 0;

open_speed = 0.10;

inventory_update_bag_counts();

// If the selector is inside a special bag that is empty now, move it out, to the slot that shows the bag
switch (_selected[0]) {
  case INVENTORY_BAG.FOOD:
  case INVENTORY_BAG.BOMBS:
  case INVENTORY_BAG.PENDANTS:
  case INVENTORY_BAG.GEMS:
    if (bag_count[_selected[0]] == 0) {
      global.inventory.SlotSelected[1] = global.inventory.SlotSelected[0];
      global.inventory.SlotSelected[0] = INVENTORY_BAG.MAIN;
    }
    break;
}

inventory_update();

// The first row of the main bag shows the other bags. Only those that Link owns can be selected
var _item_data = global.inventory.ItemData;
_main_bag.Slots[INVENTORY_BAG.GEAR].Enabled = true;
_main_bag.Slots[INVENTORY_BAG.FOOD].Enabled = _item_data[ITEM_CLASS.FOOD_BAG].Owns[0];
_main_bag.Slots[INVENTORY_BAG.BOMBS].Enabled = _item_data[ITEM_CLASS.BOMB_BAG].Owns[0];
_main_bag.Slots[INVENTORY_BAG.PENDANTS].Enabled = _item_data[ITEM_CLASS.PENDANT_BAG].Owns[0];
_main_bag.Slots[INVENTORY_BAG.GEMS].Enabled = _item_data[ITEM_CLASS.GEM_BAG].Owns[0];

// Open the bag the selector is in or on, and close any other bag that is still open
var _bag_index_selected = global.inventory.SlotSelected[0];
var _open_bag_index = _bag_index_selected == INVENTORY_BAG.MAIN ? global.inventory.SlotSelected[1] : _bag_index_selected;

for (var _bag_index = 0; _bag_index < INVENTORY_BAGS; _bag_index++) {
  if (_bag_index == INVENTORY_BAG.MAIN)
    continue;

  var _is_open = _bag_index == _open_bag_index;
  _bags[_bag_index].Status = _is_open ? INVENTORY_BAG_STATUS.OPEN : INVENTORY_BAG_STATUS.CLOSED;
  _bags[_bag_index].Position = _is_open ? 1 : 0;
}

hover_debounce = true; // True until the slot under the selector was equipped by "Equip on hover"

#region Item menu
// Row of actions at the bottom of the main bag. The arrays below are indexed by INVENTORY_ACTION.

menu_enable = false;
menu_selection_index = 0;

menu_item_labels = [text_get("inventory.equip"), text_get("inventory.use"), text_get("inventory.drop"), text_get("inventory.info")];
menu_items = array_length(menu_item_labels);
menu_item_enabled = array_create(menu_items, true);

// All labels are joined into one text, which is drawn in grey. The possible actions are then drawn over
// it in white, so remember where each label starts
menu_str = "";
menu_item_pos = array_create(menu_items, 0);
menu_item_w = array_create(menu_items, 0);
draw_set_font(global.font_small);
for (var i = 0; i < menu_items; i++) {
  if (i > 0)
    menu_str += string_repeat(" ", 3);
  menu_item_pos[i] = string_width(menu_str);
  menu_item_w[i] = string_width(menu_item_labels[i]);
  menu_str += menu_item_labels[i];
}
menu_x = X + ((_main_bag.W - string_width(menu_str)) / 2) + 1;
menu_text_y = Y + _main_bag.H - 13;

#endregion

// Holding strafe fans out every bag at once
fan = INVENTORY_FAN_STATUS.NONE;
fan_x_offset = INVENTORY_SLOT_W + 12;
fan_position = 0; // 0 is closed, 1 is fully fanned out

audio_play_sound(snd_pickup, 1, false);

#region Info dialogue

db_script = 0;
db_init = false;
db_started = false;

/// @function db_script_function_inventory_item_info()
/// @desc Returns the name and description of the selected item.
/// @return {String} The text
function db_script_function_inventory_item_info() {
  var _slot = global.inventory.Bags[global.inventory.SlotSelected[0]].Slots[global.inventory.SlotSelected[1]];
  return text_get("item.info_box", [item_name(_slot.ItemClass, _slot.ItemIndex, _slot.Amount), item_info(_slot.ItemClass, _slot.ItemIndex)]);
}

db_script_info = ds_grid_create(3, 2);
db_script_info[# 0, 0] = DB_SCRIPT_CODE.DIALOGUE; db_script_info[# 1, 0] = method(self, db_script_function_inventory_item_info); db_script_info[# 2, 0] = 1;
db_script_info[# 0, 1] = DB_SCRIPT_CODE.END; db_script_info[# 1, 1] = 0;

#endregion

global.paused = true;
