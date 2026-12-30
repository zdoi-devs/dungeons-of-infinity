#macro MAGIC_AMOUNT_MAX 64
#macro MAGIC_AMOUNT_QUARTER (MAGIC_AMOUNT_HALF / 2)
#macro MAGIC_AMOUNT_HALF (MAGIC_AMOUNT_MAX / 2)
#macro MAGIC_AMOUNT_BASE_UNIT (MAGIC_AMOUNT_MAX / 16)

#macro MAX_ARROWS 40
#macro MAX_ARROWS_QUIVER 80
#macro MAX_BOMBS 8
#macro MAX_BOMBS_BAG 16
#macro MAX_KEYS 9

global.starting_gear = STARTING_GEAR.NONE;
#macro STARTING_GEAR_RUPEES 100
#macro STARTING_GEAR_ORBS 10
#macro STARTING_GEAR_ANTIDOTES 1

#macro INVENTORY_EQUIPED_ITEM global.inventory.Bags[global.inventory.SlotEquiped[0]].Slots[global.inventory.SlotEquiped[1]]
#macro INVENTORY_EQUIPED_SLOT [global.inventory.SlotEquiped[0], global.inventory.SlotEquiped[1]]
#macro INVENTORY_SELECTED_SLOT [global.inventory.SlotSelected[0], global.inventory.SlotSelected[1]]
#macro INVENTORY_ITEM_IS_EQUIPED (global.inventory.SlotEquiped[0] != -1 && global.inventory.SlotEquiped[1] != -1)
#macro INVENTORY_NO_ITEM_IS_EQUIPED (global.inventory.SlotEquiped[0] == -1 || global.inventory.SlotEquiped[1] == -1)

global.inventory_inst = noone;

enum INVENTORY_BAG {
  GEAR,
  FOOD,
  BOMBS,
  PENDANTS,
  GEMS,
  MAIN
}

enum INVENTORY_BAG_STATUS {
  CLOSED,
  OPENING,
  OPEN,
  CLOSING
}

#macro INVENTORY_BAGS 6
#macro INVENTORY_SLOT_W 22
#macro INVENTORY_DIALOGUE_BOX_BUFFER 16

enum INVENTORY_FAN_STATUS {
  NONE,
  OPEN,
  CLOSE
}

global.inventory_draw_bag_order = [INVENTORY_BAG.FOOD, INVENTORY_BAG.PENDANTS, INVENTORY_BAG.BOMBS, INVENTORY_BAG.GEAR, INVENTORY_BAG.GEMS, INVENTORY_BAG.MAIN];

/// @function inventory_init_data()
/// @desc Creates the inventory: its bags, positions, selector map and item data.
function inventory_init_data() {
  global.inventory = new inventory_init();

  var _main_x = round((CAM_W - global.inventory.Bags[INVENTORY_BAG.MAIN].W) / 2);
  var _main_y = round((CAM_H - global.inventory.Bags[INVENTORY_BAG.MAIN].H - DIALOGUE_BOX_H - INVENTORY_DIALOGUE_BOX_BUFFER) / 2) + 16;

  inventory_set_position(INVENTORY_BAG.MAIN, _main_x, _main_y, _main_x, _main_y);

  inventory_set_position(INVENTORY_BAG.GEAR, global.inventory.Bags[INVENTORY_BAG.MAIN].X,
    global.inventory.Bags[INVENTORY_BAG.MAIN].Y,
    global.inventory.Bags[INVENTORY_BAG.MAIN].X - global.inventory.Bags[INVENTORY_BAG.GEAR].W,
    global.inventory.Bags[INVENTORY_BAG.MAIN].Y);

  inventory_set_position(INVENTORY_BAG.FOOD, global.inventory.Bags[INVENTORY_BAG.MAIN].X,
    global.inventory.Bags[INVENTORY_BAG.MAIN].Y,
    global.inventory.Bags[INVENTORY_BAG.MAIN].X,
    global.inventory.Bags[INVENTORY_BAG.MAIN].Y - global.inventory.Bags[INVENTORY_BAG.PENDANTS].H);

  var _bomb_x = global.inventory.Bags[INVENTORY_BAG.MAIN].X + ((global.inventory.Bags[INVENTORY_BAG.MAIN].W - global.inventory.Bags[INVENTORY_BAG.BOMBS].W) / 2);
  inventory_set_position(INVENTORY_BAG.BOMBS, _bomb_x,
    global.inventory.Bags[INVENTORY_BAG.MAIN].Y,
    _bomb_x,
    global.inventory.Bags[INVENTORY_BAG.MAIN].Y - global.inventory.Bags[INVENTORY_BAG.BOMBS].H);

  var _pendant_x = global.inventory.Bags[INVENTORY_BAG.MAIN].X + global.inventory.Bags[INVENTORY_BAG.MAIN].W - global.inventory.Bags[INVENTORY_BAG.PENDANTS].W;
  inventory_set_position(INVENTORY_BAG.PENDANTS, _pendant_x,
    global.inventory.Bags[INVENTORY_BAG.MAIN].Y,
    _pendant_x,
    global.inventory.Bags[INVENTORY_BAG.MAIN].Y - global.inventory.Bags[INVENTORY_BAG.PENDANTS].H);

  inventory_set_position(INVENTORY_BAG.GEMS, global.inventory.Bags[INVENTORY_BAG.MAIN].X + global.inventory.Bags[INVENTORY_BAG.MAIN].W - global.inventory.Bags[INVENTORY_BAG.GEMS].W,
    global.inventory.Bags[INVENTORY_BAG.MAIN].Y,
    global.inventory.Bags[INVENTORY_BAG.MAIN].X + global.inventory.Bags[INVENTORY_BAG.MAIN].W,
    global.inventory.Bags[INVENTORY_BAG.MAIN].Y);

  var _main_bag = global.inventory.Bags[INVENTORY_BAG.MAIN];

  _main_bag.H += 10; // Add space for menu

  // Set first row of main bag to ignore which will be skipped when finding an empty slot to store items
  for (var i = 0; i < _main_bag.Columns; i++) {
    _main_bag.Slots[i].Ignore = true;
  }

  // Lock last row of main bag
  for (var i = 0; i < _main_bag.Columns * 2; i++) {
    var _slot = _main_bag.Slots[_main_bag.Columns + i];
    _slot.Locked = true;
  }

  global.inventory.Bags[INVENTORY_BAG.MAIN].Owns = true;
  global.inventory.Bags[INVENTORY_BAG.GEAR].Owns = true;

  global.inventory.DialogueBox_Y = _main_bag.Y + _main_bag.H + INVENTORY_DIALOGUE_BOX_BUFFER - 8;

  global.inventory.CurseBox_X = round((CAM_W - DIALOGUE_BOX_W_CURSE) / 2);
  global.inventory.CurseBox_Y = global.inventory.DialogueBox_Y + round((DIALOGUE_BOX_H - DIALOGUE_BOX_H_CURSE) / 2);

  // For every slot, give it the next slot for all directions the selector can move
  // UP							DOWN						LEFT						RIGHT
  global.inventory_slot_map[INVENTORY_BAG.GEAR][0] = [[INVENTORY_BAG.GEAR, 4], [INVENTORY_BAG.GEAR, 2], [INVENTORY_BAG.GEAR, 1], [INVENTORY_BAG.GEAR, 1]];
  global.inventory_slot_map[INVENTORY_BAG.GEAR][1] = [[INVENTORY_BAG.GEAR, 5], [INVENTORY_BAG.GEAR, 3], [INVENTORY_BAG.GEAR, 0], [INVENTORY_BAG.MAIN, 0]];
  global.inventory_slot_map[INVENTORY_BAG.GEAR][2] = [[INVENTORY_BAG.GEAR, 0], [INVENTORY_BAG.GEAR, 4], [INVENTORY_BAG.GEAR, 3], [INVENTORY_BAG.GEAR, 3]];
  global.inventory_slot_map[INVENTORY_BAG.GEAR][3] = [[INVENTORY_BAG.GEAR, 1], [INVENTORY_BAG.GEAR, 5], [INVENTORY_BAG.GEAR, 2], [INVENTORY_BAG.MAIN, 5]];
  global.inventory_slot_map[INVENTORY_BAG.GEAR][4] = [[INVENTORY_BAG.GEAR, 2], [INVENTORY_BAG.GEAR, 0], [INVENTORY_BAG.GEAR, 5], [INVENTORY_BAG.GEAR, 5]];
  global.inventory_slot_map[INVENTORY_BAG.GEAR][5] = [[INVENTORY_BAG.GEAR, 3], [INVENTORY_BAG.GEAR, 1], [INVENTORY_BAG.GEAR, 4], [INVENTORY_BAG.MAIN, 10]];

  global.inventory_slot_map[INVENTORY_BAG.FOOD][0] = [[INVENTORY_BAG.FOOD, 0], [INVENTORY_BAG.MAIN, 0], [INVENTORY_BAG.FOOD, 2], [INVENTORY_BAG.FOOD, 1]];
  global.inventory_slot_map[INVENTORY_BAG.FOOD][1] = [[INVENTORY_BAG.FOOD, 1], [INVENTORY_BAG.MAIN, 1], [INVENTORY_BAG.FOOD, 0], [INVENTORY_BAG.FOOD, 2]];
  global.inventory_slot_map[INVENTORY_BAG.FOOD][2] = [[INVENTORY_BAG.FOOD, 2], [INVENTORY_BAG.MAIN, 2], [INVENTORY_BAG.FOOD, 1], [INVENTORY_BAG.FOOD, 0]];

  global.inventory_slot_map[INVENTORY_BAG.BOMBS][0] = [[INVENTORY_BAG.BOMBS, 0], [INVENTORY_BAG.MAIN, 2], [INVENTORY_BAG.BOMBS, 0], [INVENTORY_BAG.BOMBS, 0]];

  global.inventory_slot_map[INVENTORY_BAG.PENDANTS][0] = [[INVENTORY_BAG.PENDANTS, 0], [INVENTORY_BAG.MAIN, 2], [INVENTORY_BAG.PENDANTS, 2], [INVENTORY_BAG.PENDANTS, 1]];
  global.inventory_slot_map[INVENTORY_BAG.PENDANTS][1] = [[INVENTORY_BAG.PENDANTS, 1], [INVENTORY_BAG.MAIN, 3], [INVENTORY_BAG.PENDANTS, 0], [INVENTORY_BAG.PENDANTS, 2]];
  global.inventory_slot_map[INVENTORY_BAG.PENDANTS][2] = [[INVENTORY_BAG.PENDANTS, 2], [INVENTORY_BAG.MAIN, 4], [INVENTORY_BAG.PENDANTS, 1], [INVENTORY_BAG.PENDANTS, 0]];

  global.inventory_slot_map[INVENTORY_BAG.GEMS][0] = [[INVENTORY_BAG.GEMS, 4], [INVENTORY_BAG.GEMS, 2], [INVENTORY_BAG.MAIN, 4],  [INVENTORY_BAG.GEMS, 1]];
  global.inventory_slot_map[INVENTORY_BAG.GEMS][1] = [[INVENTORY_BAG.GEMS, 5], [INVENTORY_BAG.GEMS, 3], [INVENTORY_BAG.GEMS, 0],  [INVENTORY_BAG.GEMS, 0]];
  global.inventory_slot_map[INVENTORY_BAG.GEMS][2] = [[INVENTORY_BAG.GEMS, 0], [INVENTORY_BAG.GEMS, 4], [INVENTORY_BAG.MAIN, 9],  [INVENTORY_BAG.GEMS, 3]];
  global.inventory_slot_map[INVENTORY_BAG.GEMS][3] = [[INVENTORY_BAG.GEMS, 1], [INVENTORY_BAG.GEMS, 5], [INVENTORY_BAG.GEMS, 2],  [INVENTORY_BAG.GEMS, 2]];
  global.inventory_slot_map[INVENTORY_BAG.GEMS][4] = [[INVENTORY_BAG.GEMS, 2], [INVENTORY_BAG.GEMS, 0], [INVENTORY_BAG.MAIN, 14], [INVENTORY_BAG.GEMS, 5]];
  global.inventory_slot_map[INVENTORY_BAG.GEMS][5] = [[INVENTORY_BAG.GEMS, 3], [INVENTORY_BAG.GEMS, 1], [INVENTORY_BAG.GEMS, 4],  [INVENTORY_BAG.GEMS, 4]];

  // UP											//DOWN										  //LEFT										//RIGHT
  global.inventory_slot_map[INVENTORY_BAG.MAIN][0] = [[INVENTORY_BAG.MAIN,     10, INVENTORY_BAG.MAIN, 10], [INVENTORY_BAG.MAIN, 5, INVENTORY_BAG.MAIN, 5], [INVENTORY_BAG.GEAR, 1, INVENTORY_BAG.MAIN, 4], [INVENTORY_BAG.MAIN, 1, INVENTORY_BAG.MAIN, 1]];
  global.inventory_slot_map[INVENTORY_BAG.MAIN][1] = [[INVENTORY_BAG.FOOD,     1,  INVENTORY_BAG.MAIN, 11], [INVENTORY_BAG.MAIN, 6, INVENTORY_BAG.MAIN, 6], [INVENTORY_BAG.MAIN, 0, INVENTORY_BAG.MAIN, 0], [INVENTORY_BAG.MAIN, 2, INVENTORY_BAG.MAIN, 2]];
  global.inventory_slot_map[INVENTORY_BAG.MAIN][2] = [[INVENTORY_BAG.BOMBS,    0,  INVENTORY_BAG.MAIN, 12], [INVENTORY_BAG.MAIN, 7, INVENTORY_BAG.MAIN, 7], [INVENTORY_BAG.MAIN, 1, INVENTORY_BAG.MAIN, 1], [INVENTORY_BAG.MAIN, 3, INVENTORY_BAG.MAIN, 3]];
  global.inventory_slot_map[INVENTORY_BAG.MAIN][3] = [[INVENTORY_BAG.PENDANTS, 1,  INVENTORY_BAG.MAIN, 13], [INVENTORY_BAG.MAIN, 8, INVENTORY_BAG.MAIN, 8], [INVENTORY_BAG.MAIN, 2, INVENTORY_BAG.MAIN, 2], [INVENTORY_BAG.MAIN, 4, INVENTORY_BAG.MAIN, 4]];
  global.inventory_slot_map[INVENTORY_BAG.MAIN][4] = [[INVENTORY_BAG.MAIN,     14, INVENTORY_BAG.MAIN, 14], [INVENTORY_BAG.MAIN, 9, INVENTORY_BAG.MAIN, 9], [INVENTORY_BAG.MAIN, 3, INVENTORY_BAG.MAIN, 3], [INVENTORY_BAG.GEMS, 0, INVENTORY_BAG.MAIN, 0]];

  global.inventory_slot_map[INVENTORY_BAG.MAIN][5] = [[INVENTORY_BAG.MAIN, 0], [INVENTORY_BAG.MAIN, 10], [INVENTORY_BAG.MAIN, 9], [INVENTORY_BAG.MAIN, 6]];
  global.inventory_slot_map[INVENTORY_BAG.MAIN][6] = [[INVENTORY_BAG.MAIN, 1], [INVENTORY_BAG.MAIN, 11], [INVENTORY_BAG.MAIN, 5], [INVENTORY_BAG.MAIN, 7]];
  global.inventory_slot_map[INVENTORY_BAG.MAIN][7] = [[INVENTORY_BAG.MAIN, 2], [INVENTORY_BAG.MAIN, 12], [INVENTORY_BAG.MAIN, 6], [INVENTORY_BAG.MAIN, 8]];
  global.inventory_slot_map[INVENTORY_BAG.MAIN][8] = [[INVENTORY_BAG.MAIN, 3], [INVENTORY_BAG.MAIN, 13], [INVENTORY_BAG.MAIN, 7], [INVENTORY_BAG.MAIN, 9]];
  global.inventory_slot_map[INVENTORY_BAG.MAIN][9] = [[INVENTORY_BAG.MAIN, 4], [INVENTORY_BAG.MAIN, 14], [INVENTORY_BAG.MAIN, 8], [INVENTORY_BAG.MAIN, 5]];

  global.inventory_slot_map[INVENTORY_BAG.MAIN][10] = [[INVENTORY_BAG.MAIN, 5], [INVENTORY_BAG.MAIN, 0], [INVENTORY_BAG.MAIN, 14], [INVENTORY_BAG.MAIN, 11]];
  global.inventory_slot_map[INVENTORY_BAG.MAIN][11] = [[INVENTORY_BAG.MAIN, 6], [INVENTORY_BAG.MAIN, 1], [INVENTORY_BAG.MAIN, 10], [INVENTORY_BAG.MAIN, 12]];
  global.inventory_slot_map[INVENTORY_BAG.MAIN][12] = [[INVENTORY_BAG.MAIN, 7], [INVENTORY_BAG.MAIN, 2], [INVENTORY_BAG.MAIN, 11], [INVENTORY_BAG.MAIN, 13]];
  global.inventory_slot_map[INVENTORY_BAG.MAIN][13] = [[INVENTORY_BAG.MAIN, 8], [INVENTORY_BAG.MAIN, 3], [INVENTORY_BAG.MAIN, 12], [INVENTORY_BAG.MAIN, 14]];
  global.inventory_slot_map[INVENTORY_BAG.MAIN][14] = [[INVENTORY_BAG.MAIN, 9], [INVENTORY_BAG.MAIN, 4], [INVENTORY_BAG.MAIN, 13], [INVENTORY_BAG.MAIN, 10]];
}

/// @function inventory_init()
/// @desc The whole inventory: every bag, the item data and the selection.
/// @constructor
function inventory_init() constructor {
  Bags = array_create(INVENTORY_BAGS);

  Bags[INVENTORY_BAG.GEAR]     = new inventory_init_bag(3, 2);
  Bags[INVENTORY_BAG.FOOD]     = new inventory_init_bag(1, 3);
  Bags[INVENTORY_BAG.BOMBS]    = new inventory_init_bag(1, 1);
  Bags[INVENTORY_BAG.PENDANTS] = new inventory_init_bag(1, 3);
  Bags[INVENTORY_BAG.GEMS]     = new inventory_init_bag(3, 2);
  Bags[INVENTORY_BAG.MAIN]     = new inventory_init_bag(3, 5);

  DialogueBox_Y = 0;
  CurseBox_X = 0;
  CurseBox_Y = 0;

  ItemData = array_create(ITEM_CLASSES);

  for (var _item_class = 0; _item_class < ITEM_CLASSES; _item_class++) {
    var _item_type = global.item_data[_item_class].Type;

    var _obj_index = obj_index_from_item_class(_item_class);
    var _indexes = sprite_get_number(object_get_sprite(_obj_index));

    switch (_item_type) {
      case ITEM_TYPE.PICKUP:
        ItemData[_item_class] = { Amount: 0 };
        break;

      case ITEM_TYPE.INV_BOOL:
        ItemData[_item_class] = { Owns: array_create(_indexes) };
        break;

      case ITEM_TYPE.INV_UPG:
        ItemData[_item_class] = { Owns: false, Index: -1, Index_Min: -1, Index_Max: _indexes - 1 };
        break;

      case ITEM_TYPE.INV_STK:
        ItemData[_item_class] = { Amount: array_create(_indexes) };
        break;

      case ITEM_TYPE.INV_CHRG:
        ItemData[_item_class] = { Owns: array_create(_indexes) };
        break;
    }
  }

  SlotSelected[0] = INVENTORY_BAG.MAIN;
  SlotSelected[1] = Bags[INVENTORY_BAG.MAIN].Columns;

  SlotEquiped[0] = -1;
  SlotEquiped[1] = -1;
}

/// @function inventory_init_bag(_rows, _columns)
/// @desc One inventory bag: its size, position and slots.
/// @constructor
/// @param {Real} _rows Rows of slots
/// @param {Real} _columns Columns of slots
function inventory_init_bag(_rows, _columns) constructor {
  X = 0;
  Y = 0;

  X1 = 0;
  Y1 = 0;
  X2 = 0;
  Y2 = 0;

  Rows = _rows;
  Columns = _columns;

  W = 12 + (INVENTORY_SLOT_W * Columns);
  H = 12 + (INVENTORY_SLOT_W * Rows);

  SlotCount = Rows * Columns;

  Slots = [];
  for (var i = 0; i < SlotCount; i++) {
    array_push(Slots, new inventory_init_bag_slot());
  }

  Owns = false;

  Status = INVENTORY_BAG_STATUS.CLOSED;
  Position = 0; // Value between 0-1, where 0 is fully closed, 1 is fully opened
}

/// @function inventory_init_bag_slot()
/// @desc One inventory slot.
/// @constructor
function inventory_init_bag_slot() constructor {
  X = 0;
  Y = 0;
  self.ItemClass = -1; // "self." needed: name clashes with enum ITEM_CLASS
  ItemIndex = -1;
  Amount = 0;
  Enabled = true; // False means cursor can't be moved on slot
  Locked = false; // If true, can't access the menu or add items to slot
  Ignore = false; // Ignore when finding slot to put item into. Bags are ignored
}
