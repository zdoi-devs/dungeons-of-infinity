// Feather disable GM2064

/// @function item_is_non_duplicatable_class_type(_item_class)
/// @desc Checks whether Link can have only one of an item, so it must not exist twice.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @return {Bool} True for upgrades, charged items and items that are owned or not
function item_is_non_duplicatable_class_type(_item_class) {
  return global.item_data[_item_class].Type == ITEM_TYPE.INV_BOOL || global.item_data[_item_class].Type == ITEM_TYPE.INV_UPG || global.item_data[_item_class].Type == ITEM_TYPE.INV_CHRG;
}

/// @function item_non_duplicatable_list_add(_item_class, _item_index)
/// @desc Records that an item exists, so no second one appears.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} _item_index Variant of the item inside its class (e.g. a SWORDS or POTION value)
function item_non_duplicatable_list_add(_item_class, _item_index) {
  var _grid_h = ds_grid_height(global.non_duplicatable_items_that_exist);

  ds_grid_resize(global.non_duplicatable_items_that_exist, 2, _grid_h + 1);
  ds_grid_add(global.non_duplicatable_items_that_exist, 0, _grid_h, _item_class);
  ds_grid_add(global.non_duplicatable_items_that_exist, 1, _grid_h, _item_index);
}

/// @function item_non_duplicatable_list_remove(_item_class, _item_index)
/// @desc Removes an item from the list of items that exist.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} _item_index Variant of the item inside its class (e.g. a SWORDS or POTION value)
function item_non_duplicatable_list_remove(_item_class, _item_index) {
  // Find if item is in list, if so remove it
  var _item_row = item_non_duplicatable_list_find(_item_class, _item_index);
  if (_item_row != -1)
    ds_grid_delete_row(global.non_duplicatable_items_that_exist, _item_row);
}

/// @function item_non_duplicatable_list_find(_item_class, [_item_index])
/// @desc Finds an item in the list of items that exist.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} [_item_index] Variant of the item, or -1 for any
/// @return {Real} Row of the item, or -1
function item_non_duplicatable_list_find(_item_class, _item_index = -1) {
  // return row # if Obj/Index is in NonDuplicatableList

  var _grid_h = ds_grid_height(global.non_duplicatable_items_that_exist);

  for (var i = 0; i < _grid_h; i++) {
    if (_item_index == -1) {
      // If itemindex not specified, just look for objindex
      if (_item_class == global.non_duplicatable_items_that_exist[# 0, i])
        return i;
    } else {
      if (_item_class == global.non_duplicatable_items_that_exist[# 0, i] && _item_index == global.non_duplicatable_items_that_exist[# 1, i])
        return i;
    }
  }

  return -1;
}
