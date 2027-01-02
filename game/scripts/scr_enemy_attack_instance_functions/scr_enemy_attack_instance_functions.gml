// Feather disable GM2064

/// @function enemy_shoot_red_ball(_x, _y)
/// @desc Shoots a red energy ball at Link.
/// @self Id.Instance
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
function enemy_shoot_red_ball(_x, _y) {
  var _inst = instance_create_layer(_x, _y, "ObjsHigher_" + floor_level_str, obj_red_ball);
  var _angle = point_direction(_x, _y, obj_link.x, obj_link.y - 6);
  _inst.vx = lengthdir_x(2, _angle);
  _inst.vy = lengthdir_y(2, _angle);

  if (obj_camera.in_view(_x, _y))
    sound_play(SND_MEDUSA);
}

/// @function hinox_shoot()
/// @desc Throws a bomb in the direction the Hinox is facing.
/// @self Id.Instance
function hinox_shoot() {
  var _layer = "ObjsHigher_" + get_floor_level_string(x, y);

  var _bomb_inst;
  switch (dir) {
    case DIR_LEFT:
      _bomb_inst = instance_create_layer(x - 7, y, _layer, obj_bomb);
      break;
    case DIR_RIGHT:
      _bomb_inst = instance_create_layer(x + 7, y, _layer, obj_bomb);
      break;
    case DIR_UP:
      _bomb_inst = instance_create_layer(x + 13, y, _layer, obj_bomb);
      break;
    case DIR_DOWN:
      _bomb_inst = instance_create_layer(x - 13, y, _layer, obj_bomb);
      break;
  }
  var _link_pos_x = obj_link.x + irandom_range(-12, 12) + (obj_link.vx * 40);
  var _link_pos_y = obj_link.y + irandom_range(-12, 12) + (obj_link.vy * 40);

  var _bomb_dir = point_direction(_bomb_inst.x, _bomb_inst.y, _link_pos_x, _link_pos_y);
  var _bomb_speed = clamp(point_distance(_bomb_inst.x, _bomb_inst.y, _link_pos_x, _link_pos_y) / 40, 0.5, 5);

  with (_bomb_inst) {
    vx = lengthdir_x(_bomb_speed, _bomb_dir);
    vy = lengthdir_y(_bomb_speed, _bomb_dir);
    floor_level = other.floor_level;
    pickup_obj_init_throw();
    obj_set_image_speed(0);
    alarm[0] = 30;
    red = true;
  }

  dir = dir_face_pos(_link_pos_x, _link_pos_y);
}

/// @function octorok_shoot()
/// @desc Spits a rock in the direction the Octorok is facing.
/// @self Id.Instance
function octorok_shoot() {
  var _inst = noone;

  switch (dir) {
    case DIR_LEFT:
      _inst = instance_create_layer(x - 11, y + 2, "ObjsHigher_" + get_floor_level_string(floor_level), obj_rock);
      _inst.vx = -_inst.travel_speed;
      break;
    case DIR_RIGHT:
      _inst = instance_create_layer(x + 11, y + 2, "ObjsHigher_" + get_floor_level_string(floor_level), obj_rock);
      _inst.vx = _inst.travel_speed;
      break;
    case DIR_UP:
      _inst = instance_create_layer(x, y - 8, "ObjsHigher_" + get_floor_level_string(floor_level), obj_rock);
      _inst.vy = -_inst.travel_speed;
      break;
    case DIR_DOWN:
      _inst = instance_create_layer(x, y + 6, "ObjsHigher_" + get_floor_level_string(floor_level), obj_rock);
      _inst.vy = _inst.travel_speed;
      break;
  }

  with (_inst) {
    damage = 1.25 + (other.Type * 0.5);
  }

  shot_count--;
  alarm[3] = shot_delay;
}

/// @function octorok_shots()
/// @desc Picks how many rocks the Octorok spits in a row.
/// @self Id.Instance
/// @return {Real} Number of rocks
function octorok_shots() {
  switch (Type) {
    case 0:
      return choose(1, 4);
    case 1:
      return choose(4, 8);
  }
}

/// @function zazak_shoot()
/// @desc Shoots a fireball in the direction the Zazak is facing.
/// @self Id.Instance
function zazak_shoot() {
  var _floor_level_str = get_floor_level_string(x, y);
  var _layer = "ObjsHigher_" + _floor_level_str;

  var _inst;
  switch (dir) {
    case DIR_LEFT:
      _inst = instance_create_layer(x - 8, y - 10, _layer, obj_enemy_fireball2);
      _inst.vx = -_inst.travel_speed;
      _inst.rot = 180;
      break;
    case DIR_RIGHT:
      _inst = instance_create_layer(x + 8, y - 10, _layer, obj_enemy_fireball2);
      _inst.vx = _inst.travel_speed;
      _inst.rot = 0;
      break;
    case DIR_UP:
      _inst = instance_create_layer(x, y - 18, _layer, obj_enemy_fireball2);
      _inst.vy = -_inst.travel_speed;
      _inst.rot = 90;
      _inst.layer = layer_get_id("ObjsDoors_" + _floor_level_str);
      hit_allowed_timer = 3;
      break;
    case DIR_DOWN:
      _inst = instance_create_layer(x, y - 6, _layer, obj_enemy_fireball2);
      _inst.vy = _inst.travel_speed;
      _inst.rot = 270;
      break;
  }
}

/// @function zirro_shoot()
/// @desc Throws a bomb towards Link, unless he is invisible.
/// @self Id.Instance
function zirro_shoot() {
  if (obj_link.cape)
    exit;

  var _bomb_inst;
  switch (dir_face_link()) {
    case DIR_UP:
      _bomb_inst = instance_create_layer(x, y_base - 12, "ObjsHighest", obj_enemy_zirro_bomb);
      _bomb_inst.vy = -_bomb_inst.travel_speed;
      break;
    case DIR_DOWN:
      _bomb_inst = instance_create_layer(x, y_base, "ObjsHighest", obj_enemy_zirro_bomb);
      _bomb_inst.vy = _bomb_inst.travel_speed;
      break;
    case DIR_LEFT:
      _bomb_inst = instance_create_layer(x - 6, y_base, "ObjsHighest", obj_enemy_zirro_bomb);
      _bomb_inst.vx = -_bomb_inst.travel_speed;
      _bomb_inst.z = 18;
      break;
    case DIR_RIGHT:
      _bomb_inst = instance_create_layer(x + 6, y_base, "ObjsHighest", obj_enemy_zirro_bomb);
      _bomb_inst.vx = _bomb_inst.travel_speed;
      _bomb_inst.z = 18;
      break;
  }
}

/// @function goriya_shoot()
/// @desc Shoots a fireball in the direction the Goriya is facing.
/// @self Id.Instance
function goriya_shoot() {
  var _inst;
  switch (dir) {
    case DIR_LEFT:
      _inst = instance_create_layer(x - 8, y - 7, "ObjsHigher_" + get_floor_level_string(floor_level), obj_enemy_fireball2);
      _inst.vx = -_inst.travel_speed;
      _inst.rot = 180;
      break;
    case DIR_RIGHT:
      _inst = instance_create_layer(x + 8, y - 7, "ObjsHigher_" + get_floor_level_string(floor_level), obj_enemy_fireball2);
      _inst.vx = _inst.travel_speed;
      _inst.rot = 0;
      break;
    case DIR_UP:
      _inst = instance_create_layer(x, y - 18, "ObjsHigher_" + get_floor_level_string(floor_level), obj_enemy_fireball2);
      _inst.vy = -_inst.travel_speed;
      _inst.rot = 90;
      _inst.depth = depth + 1;
      hit_allowed_timer = 3;
      break;
    case DIR_DOWN:
      _inst = instance_create_layer(x, y + 2, "ObjsHigher_" + get_floor_level_string(floor_level), obj_enemy_fireball2);
      _inst.vy = _inst.travel_speed;
      _inst.rot = 270;
      break;
  }

  if (obj_camera.in_view(x, y))
    sound_play(SND_FIREBALL);

  can_shoot = false;
  alarm[2] = 45;
}

/// @function goriya_aim_alttp()
/// @desc Makes the red Goriya shoot while it walks, like the red Mimic of A Link to the Past: as soon as it faces Link
/// and is in line with him, and again and again for as long as that lasts. Call it every frame that it walks.
/// @self Id.Instance
function goriya_aim_alttp() {
  var _distance_x = floor(obj_link.x) - floor(x);
  var _distance_y = floor(obj_link.y) - floor(y) + 1; // Link's position is a pixel higher in the original

  // It is enough to be in line on one axis, and the longer distance decides where Link is
  var _in_line = (_distance_x >= -MIMIC_SIGHT_SIZE && _distance_x < MIMIC_SIGHT_SIZE) ||
    (_distance_y >= -MIMIC_SIGHT_SIZE && _distance_y < MIMIC_SIGHT_SIZE);
  var _link_dir;
  if (abs(_distance_x) >= abs(_distance_y))
    _link_dir = (_distance_x < 0 ? DIR_LEFT : DIR_RIGHT);
  else
    _link_dir = (_distance_y < 0 ? DIR_UP : DIR_DOWN);

  if (!_in_line || _link_dir != dir) {
    aim_frames = 0;
    exit;
  }

  if (aim_frames mod MIMIC_SHOT_INTERVAL == 0) {
    open_mouth = true;
    alarm[0] = MIMIC_MOUTH_FRAMES;
    alarm[1] = MIMIC_SHOT_DELAY;
  }
  aim_frames++;
}

/// @function kodongo_shoot()
/// @desc Breathes fire in the direction the Kodongo is facing.
/// @self Id.Instance
function kodongo_shoot() {
  var _var_struct = { floor_level: floor_level, item_holding: noone, section_id: 0, _room_index: 0 };

  var _inst = noone;

  switch (dir) {
    case DIR_LEFT:
      _inst = instance_create_layer(x - 8, y - 5, "ObjsHigher_" + get_floor_level_string(floor_level), obj_enemy_fireball, _var_struct);
      _inst.vx = -_inst.travel_speed;
      break;
    case DIR_RIGHT:
      _inst = instance_create_layer(x + 8, y - 5, "ObjsHigher_" + get_floor_level_string(floor_level), obj_enemy_fireball, _var_struct);
      _inst.vx = _inst.travel_speed;
      break;
    case DIR_UP:
      _inst = instance_create_layer(x, y - 14, "ObjsHigher_" + get_floor_level_string(floor_level), obj_enemy_fireball, _var_struct);
      _inst.vy = -_inst.travel_speed;
      break;
    case DIR_DOWN:
      _inst = instance_create_layer(x, y + 6, "ObjsHigher_" + get_floor_level_string(floor_level), obj_enemy_fireball, _var_struct);
      _inst.vy = _inst.travel_speed;
      break;
  }

  with (_inst) {
    damage = 1.5 + (other.Type * 0.5);
  }

  fireball_count++;

  if (fireball_count >= 3 + Type)
    enemy_update_state(script[# 0, script_pos]);
  else
    alarm[1] = fireball_delay;
}

/// @function pikit_list_items(_inventory_slots_with_items)
/// @desc Lists the inventory slots that hold an item the pikit can steal.
/// @param {Id.DsList} _inventory_slots_with_items Slots that hold an item the enemy can steal
function pikit_list_items(_inventory_slots_with_items) {
  for (var _bag_index = 0; _bag_index < INVENTORY_BAGS; _bag_index++) {
    var _bag = global.inventory.Bags[_bag_index];

    if (!_bag.Owns)
      continue;

    for (var _slot_index = 0; _slot_index < _bag.SlotCount; _slot_index++) {
      var _slot = _bag.Slots[_slot_index];

      if (_slot.Locked || _slot.Ignore)
        continue;

      switch (_slot.ItemClass) {
        case -1:
        case ITEM_CLASS.SWORD:
        case ITEM_CLASS.LAMP:
        case ITEM_CLASS.TUNIC:
          continue;
        case ITEM_CLASS.BOMBS:
        case ITEM_CLASS.ARROWS:
          if (cheat_on(_slot.ItemClass == ITEM_CLASS.BOMBS ? "Cheat_Inf_Bombs" : "Cheat_Inf_Arrows"))
            continue;
          break;
      }

      ds_list_add(_inventory_slots_with_items, [_bag_index, _slot_index]);
    }
  }
}

/// @function pikit_steal_item(_item_choices_class, _item_choices_index, _item_choices_amount)
/// @desc Takes the picked item away from Link.
/// @self Id.Instance
/// @param {Enum.ITEM_CLASS} _item_choices_class Item to steal
/// @param {Real} _item_choices_index Index of the item in its class
/// @param {Real} _item_choices_amount How many to steal
function pikit_steal_item(_item_choices_class, _item_choices_index, _item_choices_amount) {
  switch (global.item_data[_item_choices_class].Type) {
    case ITEM_TYPE.PICKUP:
      switch (_item_choices_class) {
        case ITEM_CLASS.RUPEE:
          with (item_inst) {
            setup = false;
            rupee_init(Amount);
            rupees_add(-Amount, false);
          }
          break;

        case ITEM_CLASS.ARROWS: // Arrows are a pickup item if quiver is owned
          item_inst.setup = false;
          item_consume(_item_choices_class, 0, -_item_choices_amount);
          break;
      }
      break;

    case ITEM_TYPE.INV_NO_STK:
    case ITEM_TYPE.INV_STK:

      switch (_item_choices_class) {
        case ITEM_CLASS.ARROWS: // Arrows are a stack item if quiver is not owned
          item_inst.setup = false;
          inventory_add(_item_choices_class, 0, -_item_choices_amount, inventory_find_item(_item_choices_class));
          break;

        default:

          inventory_add(_item_choices_class, _item_choices_index, -1, inventory_find_item(_item_choices_class, _item_choices_index));
          with (item_inst) {
            item_set_index(_item_choices_index);
          }

          break;
      }
      break;

    case ITEM_TYPE.INV_BOOL:
    case ITEM_TYPE.INV_CHRG:
      with (item_inst) {
        item_set_index(_item_choices_index);
      }
      inventory_delete_item_index(_item_choices_class, _item_choices_index);
      break;

    case ITEM_TYPE.INV_UPG:
      with (item_inst) {
        item_set_index(_item_choices_index);
      }
      inventory_delete_item_class(_item_choices_class);
      break;
  }
}
