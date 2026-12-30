/// @function bow_set()
/// @desc Picks the bow sprite and arrow type from the equipped bow.
/// @self Id.Instance
function bow_set() {
  bow_sprite = spr_bow;
  bow_arrow = BOW.NORMAL;

  if (INVENTORY_ITEM_IS_EQUIPED) {
    switch (INVENTORY_EQUIPED_ITEM.ItemIndex) {
      case BOW.SPREAD:
        bow_sprite = spr_bow_spread;
        bow_arrow = BOW.SPREAD;
        break;
    }
  }
}

/// @function arrow_create()
/// @desc Shoots the arrow, or spread of arrows, of the current bow.
/// @self Id.Instance
function arrow_create() {
  var _a;
  switch (bow_arrow) {
    default:
      instance_create_layer(x, y, "ObjsHigher_" + get_floor_level_string(floor_level), obj_arrow);
      break;

    case BOW.SPREAD:

      _a = instance_create_layer(x, y, "ObjsHigher_" + get_floor_level_string(floor_level), obj_arrow);
      _a.Index = 2;

      var _v = 1.25;

      _a = instance_create_layer(x, y, "ObjsHigher_" + get_floor_level_string(floor_level), obj_arrow);
      _a.Index = 2;

      switch (facing) {
        case DIR_UP:
        case DIR_DOWN:
          _a.vx -= _v;
          break;
        case DIR_LEFT:
        case DIR_RIGHT:
          _a.vy -= _v;
          break;
      }

      _a = instance_create_layer(x, y, "ObjsHigher_" + get_floor_level_string(floor_level), obj_arrow);
      _a.Index = 2;

      switch (facing) {
        case DIR_UP:
        case DIR_DOWN:
          _a.vx += _v;
          break;
        case DIR_LEFT:
        case DIR_RIGHT:
          _a.vy += _v;
          break;
      }

      break;
  }
}
