// Feather disable GM2064

/// @function rod_shoot()
/// @desc Fires the equipped rod.
/// @self Id.Instance
function rod_shoot() {
  var _item_index = INVENTORY_EQUIPED_ITEM.ItemIndex;
  var _floor_level_str = get_floor_level_string(floor_level);
  var _rod_layer_name = (facing == DIR_UP ? "ObjsDoors_" : "ObjsHigher_");

  var _weapon_inst = instance_create_layer(x, y, _rod_layer_name + _floor_level_str, obj_rod_cane, { Index: _item_index, facing: facing, floor_level: floor_level });

  var _beam_inst;
  switch (_item_index) {
    case ROD.STONE:
    case ROD.ICE:
    case ROD.FIRE:
      _beam_inst = instance_create_layer(x, y, "ObjsHigher_" + _floor_level_str, obj_rod_beam, { floor_level: floor_level });
      break;
    case ROD.BOMB:
    case ROD.HEART:
    case ROD.WEALTH:
      _beam_inst = instance_create_layer(x, y, "ObjsHigher_" + _floor_level_str, obj_cane_beam, { floor_level: floor_level });
      break;
  }

  _beam_inst.Index = _item_index;
  with (_beam_inst) {
    rod_set_light_index();
  }

  switch (facing) {
    case DIR_LEFT:
      _weapon_inst.x = x - 19;
      _weapon_inst.y = y - 24;
      break;
    case DIR_RIGHT:
      _weapon_inst.x = x - 2;
      _weapon_inst.y = y - 24;
      break;
    case DIR_UP:
      _weapon_inst.x = x - 10;
      _weapon_inst.y = y - 28;
      break;
    case DIR_DOWN:
      _weapon_inst.x = x;
      _weapon_inst.y = y - 26;
      break;
  }

  with (_beam_inst) {
    dir = obj_link.facing;
    switch (dir) {
      case DIR_LEFT:
        x -= 16;
        obj_set_y(y_base - 5);
        vx = -travel_speed;
        break;
      case DIR_RIGHT:
        x += 16;
        obj_set_y(y_base - 5);
        vx = travel_speed;
        break;
      case DIR_UP:
        x -= 6;
        obj_set_y(y_base - 24);
        vy = -travel_speed;
        layer = layer_get_id("ObjsFloor_" + _floor_level_str);
        alarm[11] = 3;
        break;
      case DIR_DOWN:
        x += 4;
        obj_set_y(y_base + 2);
        vy = travel_speed;
        break;
    }
  }
}

/// @function rod_set_light_index()
/// @desc Creates the light of a rod projectile, in the color of its element.
/// @self Id.Instance
function rod_set_light_index() {
  switch (Index) {
    case ROD.STONE:
      light_index = lighting_create_light(global.current_room_index, x, y, 0.55, [0.7, 0.7, 0.7]);
      break;
    case ROD.ICE:
    case ROD.BOMB:
      light_index = lighting_create_light(global.current_room_index, x, y, 0.55, [0.1, 0.3, 0.8]);
      break;
    case ROD.FIRE:
      light_index = lighting_create_light(global.current_room_index, x, y, 0.55, [0.8, 0.3, 0.1]);
      break;
    case ROD.HEART:
      light_index = lighting_create_light(global.current_room_index, x, y, 0.55, [0.8, 0.1, 0.2]);
      break;
    case ROD.WEALTH:
      light_index = lighting_create_light(global.current_room_index, x, y, 0.55, [0.1, 0.8, 0.3]);
      break;
  }
}
