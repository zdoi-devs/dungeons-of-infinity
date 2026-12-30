/// @description obj_shop Create Event - Shop: its items, prices and dialogue

// Feather disable GM2064

tile_w = shop_w / 8;
tile_h = shop_h / 8;

shop_keeper_inst = noone;

Slots = 0;
Inventory = 0;

items_sold = 0;

floor_level = get_floor_level_id(x, y);
floor_level_str = get_floor_level_string(floor_level);

Slots = shop_get_slot_count();

Inventory = array_create(Slots, noone);

//

var _shop_keeper_index;
if (shop_type == SHOP_TYPES.VARIOUS) {
  shop_keeper_inst = instance_create_layer(x + (shop_w / 2), y + 21, "Objs_" + floor_level_str, obj_shop_keeper, { shop_type: shop_type });

  if (global.level.Index == DUNGEON_LEVEL.MINES) {
    shop_keeper_inst.sprite_index = spr_shop_keeper_mines;
  } else if (global.level.Index == DUNGEON_LEVEL.AGHANIM1 && !global.shopkeeper_justin) {
    shop_keeper_inst.sprite_index = spr_shop_keeper_justin;
    global.shopkeeper_justin = true;
  } else {
    if (ds_list_size(global.unused_shop_keepers) > 0) {
      // Pick first shop keeper index from shuffled list, then delete it from the list so it's not picked twice
      _shop_keeper_index = global.unused_shop_keepers[| 0];
      ds_list_delete(global.unused_shop_keepers, 0);
    } else {
      // If all shop keepers were used, just pick random one
      _shop_keeper_index = irandom_range(0, SHOP_KEEPER_IDS - 2);
    }
    shop_keeper_inst.sprite_index = asset_get_index("spr_shop_keeper" + string(_shop_keeper_index));
  }

  shop_keeper_inst.shop_inst = id;

  // torches
  if (global.level.Rooms[room_index].Lighting && global.challenge_options[CHALLENGE_OPTION.DARKNESS] != CHALLENGE_OPTION_DARKNESS.NO_LIGHTS) {
    var _torch1 = instance_create_layer(x, y, "ObjsDoors_" + floor_level_str, obj_torch, { room_index: room_index, lit: true });
    var _torch2 = instance_create_layer(x + shop_w - 16, y, "ObjsDoors_" + floor_level_str, obj_torch, { room_index: room_index, lit: true });
    if (Slots == 2) {
      // Dim the lights a bit if there's only 2 slots, otherwise it's too bright
      var _new_rgb = _torch1.light_max_rgb - 0.075;
      lighting_update_light_rgb(room_index, _torch1.light_index, [_new_rgb, _new_rgb, _new_rgb]);
      lighting_update_light_rgb(room_index, _torch2.light_index, [_new_rgb, _new_rgb, _new_rgb]);
    }
    if (Slots > 3) {
      // Dim the lights a bit if there's only 2 slots, otherwise it's too bright
      var _new_rgb = _torch1.light_max_rgb + 0.1;
      lighting_update_light_rgb(room_index, _torch1.light_index, [_new_rgb, _new_rgb, _new_rgb]);
      lighting_update_light_rgb(room_index, _torch2.light_index, [_new_rgb, _new_rgb, _new_rgb]);
    }
  }
}

// Create and place items

var _item_list = ds_list_create(); // Keep track of items created to send to shop_create_item function which will pick items so that certrain classes that only allow 1 won't be picked multiple times
for (var _slot_index = 0; _slot_index < Slots; _slot_index++) {
  var _item_inst = shop_create_item(_slot_index);
}
ds_list_destroy(_item_list);

shop_space_items();

db_init = false;
db_started = false;

#region DialogueBox

dialogue_shop_not_enough_rupees = "Sorry kid, you don't have enough rupees. Come back when you have more.";
dialogue_shop_already_own = "You already own that item.";
dialogue_shop_downgrade = "You can't downgrade your item.";
dialogue_shop_cursed = "Beat it kid!";
dialogue_shop_max_keys = "You can't hold any more keys.";
dialogue_shop_max_hearts = "You already have maximum heart containers.";
dialogue_shop_max_slots = "You already have maximum inventory slots.";

/// @function db_script_function_shop_item_name()
/// @desc Returns the name and price of the item Link is looking at.
/// @return {String} The text
function db_script_function_shop_item_name() {
  return item_name(obj_link.shop_item_look.class, obj_link.shop_item_look.Index, obj_link.shop_item_look.Amount) + ": " + string(obj_link.shop_item_look.price_modified) + " rupees";
}

/// @function db_script_function_shop_item_info()
/// @desc Returns the description of the item Link is looking at.
/// @return {String} The text
function db_script_function_shop_item_info() {
  return item_info(obj_link.shop_item_look.class, obj_link.shop_item_look.Index);
}

/// @function db_script_function_shop_check_cost()
/// @desc Checks whether the item is too expensive.
/// @return {Bool} True if Link cannot afford it
function db_script_function_shop_check_cost() {
  return global.inventory.ItemData[ITEM_CLASS.RUPEE].Amount < obj_link.shop_item_look.price_modified;
}

/// @function db_script_function_shop_check_hearts()
/// @desc Checks whether the item is a heart container Link has no room for.
/// @return {Bool} True if he cannot buy it
function db_script_function_shop_check_hearts() {
  if (obj_link.shop_item_look.class == ITEM_CLASS.HEART_PIECE) {
    return global.inventory.ItemData[ITEM_CLASS.HEART_PIECE].Amount >= CHALLENGE_MAX_HEARTS;
  } else {
    return false;
  }
}

/// @function db_script_function_shop_check_slots()
/// @desc Checks whether the item is an inventory slot and all are unlocked.
/// @return {Bool} True if he cannot buy it
function db_script_function_shop_check_slots() {
  if (obj_link.shop_item_look.class == ITEM_CLASS.BAG_SLOT) {
    return inventory_find_locked_slot() == -1;
  } else {
    return false;
  }
}

/// @function db_script_function_shop_check_cursed()
/// @desc Checks whether a curse stops the shop from selling.
/// @return {Bool} True if it does
function db_script_function_shop_check_cursed() {
  return curse_check(CURSE_EFFECTS.SHOPS_NO_SELL);
}

/// @function db_script_function_shop_check_already_own()
/// @desc Checks whether Link already owns the item.
/// @return {Bool} True if he does
function db_script_function_shop_check_already_own() {
  var _item_class = obj_link.shop_item_look.class;
  var _item_index = obj_link.shop_item_look.Index;

  switch (global.item_data[_item_class].Type) {
    case ITEM_TYPE.INV_UPG:
      if (_item_index == global.inventory.ItemData[_item_class].Index)
        return true;
      break;
    case ITEM_TYPE.INV_BOOL:
    case ITEM_TYPE.INV_CHRG:
      if (global.inventory.ItemData[_item_class].Owns[_item_index])
        return true;
      break;
  }

  return false;
}

/// @function db_script_function_shop_check_downgrade()
/// @desc Checks whether the item is worse than the one Link has.
/// @return {Bool} True if it is
function db_script_function_shop_check_downgrade() {
  var _item_class = obj_link.shop_item_look.class;
  var _item_index = obj_link.shop_item_look.Index;

  return global.item_data[_item_class].Type == ITEM_TYPE.INV_UPG && _item_index < global.inventory.ItemData[_item_class].Index;
}

var _h = 23;

db_script = ds_grid_create(5, _h);
var i = 0;
var _a = 0; // A=address
db_script[# 0, _a] = DB_SCRIPT_CODE.IF_GOTO; db_script[# ++i, _a] = method(self, db_script_function_shop_check_cursed); db_script[# ++i, _a] = 7; db_script[# ++i, _a] = _a + 1; i = 0; _a++;
db_script[# 0, _a] = DB_SCRIPT_CODE.DIALOGUE_BUY; db_script[# ++i, _a] = method(self, db_script_function_shop_item_name); db_script[# ++i, _a] = _a + 1; db_script[# ++i, _a] = _h - 2; db_script[# ++i, _a] = _h - 3; i = 0; _a++;
db_script[# 0, _a] = DB_SCRIPT_CODE.IF_GOTO; db_script[# ++i, _a] = method(self, db_script_function_shop_check_already_own); db_script[# ++i, _a] = 9; db_script[# ++i, _a] = _a + 1; i = 0; _a++;
db_script[# 0, _a] = DB_SCRIPT_CODE.IF_GOTO; db_script[# ++i, _a] = method(self, db_script_function_shop_check_downgrade); db_script[# ++i, _a] = 11; db_script[# ++i, _a] = _a + 1; i = 0; _a++;
db_script[# 0, _a] = DB_SCRIPT_CODE.IF_GOTO; db_script[# ++i, _a] = method(self, db_script_function_shop_check_hearts); db_script[# ++i, _a] = 13; db_script[# ++i, _a] = _a + 1; i = 0; _a++;
db_script[# 0, _a] = DB_SCRIPT_CODE.IF_GOTO; db_script[# ++i, _a] = method(self, db_script_function_shop_check_slots); db_script[# ++i, _a] = 15; db_script[# ++i, _a] = _a + 1; i = 0; _a++;
db_script[# 0, _a] = DB_SCRIPT_CODE.IF_GOTO; db_script[# ++i, _a] = method(self, db_script_function_shop_check_cost); db_script[# ++i, _a] = 17; db_script[# ++i, _a] = _h - 1; i = 0; _a++;
db_script[# 0, _a] = DB_SCRIPT_CODE.ERROR; db_script[# ++i, _a] = _a + 1; i = 0; _a++;
db_script[# 0, _a] = DB_SCRIPT_CODE.DIALOGUE_NO_SOUND; db_script[# ++i, _a] = dialogue_shop_cursed; db_script[# ++i, _a] = _h - 2; i = 0; _a++;
db_script[# 0, _a] = DB_SCRIPT_CODE.ERROR; db_script[# ++i, _a] = _a + 1; i = 0; _a++;
db_script[# 0, _a] = DB_SCRIPT_CODE.DIALOGUE_NO_SOUND; db_script[# ++i, _a] = dialogue_shop_already_own; db_script[# ++i, _a] = _h - 2; i = 0; _a++;
db_script[# 0, _a] = DB_SCRIPT_CODE.ERROR; db_script[# ++i, _a] = _a + 1; i = 0; _a++;
db_script[# 0, _a] = DB_SCRIPT_CODE.DIALOGUE_NO_SOUND; db_script[# ++i, _a] = dialogue_shop_downgrade; db_script[# ++i, _a] = _h - 2; i = 0; _a++;
db_script[# 0, _a] = DB_SCRIPT_CODE.ERROR; db_script[# ++i, _a] = _a + 1; i = 0; _a++;
db_script[# 0, _a] = DB_SCRIPT_CODE.DIALOGUE_NO_SOUND; db_script[# ++i, _a] = dialogue_shop_max_hearts; db_script[# ++i, _a] = _h - 2; i = 0; _a++;
db_script[# 0, _a] = DB_SCRIPT_CODE.ERROR; db_script[# ++i, _a] = _a + 1; i = 0; _a++;
db_script[# 0, _a] = DB_SCRIPT_CODE.DIALOGUE_NO_SOUND; db_script[# ++i, _a] = dialogue_shop_max_slots; db_script[# ++i, _a] = _h - 2; i = 0; _a++;
db_script[# 0, _a] = DB_SCRIPT_CODE.ERROR; db_script[# ++i, _a] = _a + 1; i = 0; _a++;
db_script[# 0, _a] = DB_SCRIPT_CODE.DIALOGUE_NO_SOUND; db_script[# ++i, _a] = dialogue_shop_not_enough_rupees; db_script[# ++i, _a] = _h - 2; i = 0; _a++;
db_script[# 0, _a] = DB_SCRIPT_CODE.ERROR; db_script[# ++i, _a] = _a + 1; i = 0; _a++;
db_script[# 0, _a] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, _a] = method(self, db_script_function_shop_item_info); db_script[# ++i, _a] = 1; i = 0; _a++;
db_script[# 0, _a] = DB_SCRIPT_CODE.END; db_script[# ++i, _a] = 0; i = 0; _a++;
db_script[# 0, _a] = DB_SCRIPT_CODE.END; db_script[# ++i, _a] = 1;

#endregion
