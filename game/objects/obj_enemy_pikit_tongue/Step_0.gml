/// @description obj_enemy_pikit_tongue Step Event

if (!instance_exists(parent_inst)) {
  instance_destroy(id);
  exit;
}

PAUSE_OBJ;

if (parent_inst.state != ENEMY_STATE.SHOOTING) {
  if (alarm[0] > -1)
    alarm[0]++;
  if (alarm[1] > -1)
    alarm[1]++;
  exit;
}

with (item_inst) {
  x = other.x;
  y = other.y + 8;
}

if (obj_link.invincible || obj_link.cape || obj_link.state == LINK_STATE.FALLING)
  exit;

if (item_grabbed || dist < grab_dist)
  exit;

if (!place_meeting(x, y, obj_link))
  exit;

// Pick an item from Link's inventory

var _item_choices_class = -1;
var _item_choices_index = 0;
var _item_choices_amount = 1;

var _rupees_allowed = global.inventory.ItemData[ITEM_CLASS.RUPEE].Amount > 0;
// Inf. Bombs / Inf. Arrows cheats
var _bombs_allowed = global.inventory.ItemData[ITEM_CLASS.BOMBS].Amount[0] > 0 && !cheat_on("Cheat_Inf_Bombs");
var _arrows_allowed = global.inventory.ItemData[ITEM_CLASS.ARROWS].Amount[0] > 0 && !cheat_on("Cheat_Inf_Arrows");

var _took_inventory_item = false;

var _inventory_slots_with_items = ds_list_create();

pikit_list_items(_inventory_slots_with_items);

if (ds_list_size(_inventory_slots_with_items) > 0 && (chance_roll(0.4) || (!_rupees_allowed && !_bombs_allowed && !_arrows_allowed))) {
  ds_list_shuffle(_inventory_slots_with_items);

  var _inventory_slot = _inventory_slots_with_items[| 0];

  var _slot = global.inventory.Bags[_inventory_slot[0]].Slots[_inventory_slot[1]];

  _item_choices_class = _slot.ItemClass;
  _item_choices_index = _slot.ItemIndex;

  switch (global.item_data[_item_choices_class].Type) {
    case ITEM_TYPE.INV_CHRG:
      _item_choices_amount = _slot.Amount;
      break;
    default:
      _item_choices_amount = 1;
      break;
  }

  _took_inventory_item = true;
}

ds_list_destroy(_inventory_slots_with_items);

if (!_took_inventory_item) {
  var _item_list = ds_list_create();

  if (_rupees_allowed)
    ds_list_add(_item_list, ITEM_CLASS.RUPEE, ITEM_CLASS.RUPEE, ITEM_CLASS.RUPEE);
  if (_bombs_allowed)
    ds_list_add(_item_list, ITEM_CLASS.BOMBS);
  if (_arrows_allowed)
    ds_list_add(_item_list, ITEM_CLASS.ARROWS);

  if (ds_list_size(_item_list) == 0) {
    ds_list_destroy(_item_list);
    exit;
  }

  ds_list_shuffle(_item_list);

  _item_choices_class = _item_list[| 0];
  _item_choices_index = 0;

  switch (_item_choices_class) {
    case ITEM_CLASS.RUPEE:
      _item_choices_amount = choose(1, 1, 5, 5, 10, 20, 40);
      if (_item_choices_amount > global.inventory.ItemData[ITEM_CLASS.RUPEE].Amount)
        _item_choices_amount = 1;
      break;
    case ITEM_CLASS.BOMBS:
      _item_choices_amount = choose(1, 2, 3);
      if (_item_choices_amount > global.inventory.ItemData[ITEM_CLASS.BOMBS].Amount[0])
        _item_choices_amount = 1;
      break;
    case ITEM_CLASS.ARROWS:
      _item_choices_amount = choose(1, 1, 2, 2, 3, 5, 8, 10);
      if (_item_choices_amount > global.inventory.ItemData[ITEM_CLASS.ARROWS].Amount[0])
        _item_choices_amount = 1;
      break;
  }

  ds_list_destroy(_item_list);
}

if (_item_choices_class == -1)
  exit;

item_inst = item_spawn(_item_choices_class, x, y + 8, ITEM_FROM.ENEMY, ITEM_SPAWN_TYPE.NONE, obj_link.floor_level, false);
item_inst.Amount = _item_choices_amount;

pikit_steal_item(_item_choices_class, _item_choices_index, _item_choices_amount);

item_inst.show_shadow = false;
item_inst.get_when_link_collides = false;

item_grabbed = true;
