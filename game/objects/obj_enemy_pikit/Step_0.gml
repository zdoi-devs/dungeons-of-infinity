/// @description obj_enemy_pikit Step Event

event_inherited();

var _drop_item = false;

if (destroyed) {
  if (swallowed_item_class != -1) {
    var _dropped_item = item_spawn(swallowed_item_class, x, y, ITEM_FROM.ENEMY, ITEM_SPAWN_TYPE.DROP_SHORT, floor_level, false);

    with (_dropped_item) {
      setup = false;
      get_show_dialogue = false;
      Amount = other.swallowed_item_amount;
      if (class == ITEM_CLASS.RUPEE)
        show_amount = (Amount > 5);
      item_set_index(other.swallowed_item_index);
    }
  }

  _drop_item = true;
}

if (state == ENEMY_STATE.KNOCK_BACK || state == ENEMY_STATE.FROZEN || state == ENEMY_STATE.ON_FIRE || state == ENEMY_STATE.STONE)
  _drop_item = true;

if (_drop_item) {
  with (tongue_inst) {
    if (item_grabbed && instance_exists(item_inst)) {
      var _dropped_item = item_spawn(item_inst.class, item_inst.x, item_inst.y, item_inst.from, ITEM_SPAWN_TYPE.DROP_SHORT, other.floor_level, false);
      _dropped_item.setup = false;
      _dropped_item.get_show_dialogue = false;
      _dropped_item.layer = other.layer;
      _dropped_item.Amount = item_inst.Amount;
      with (_dropped_item) {
        if (class == ITEM_CLASS.RUPEE)
          show_amount = (Amount > 5);
        item_set_index(other.item_inst.Index);
      }
      instance_destroy(item_inst);
    }
    instance_destroy(self);
  }
}

if (destroyed)
  exit;

if (knock_back_done || stun_done) {
  if (instance_exists(tongue_inst)) {
    sprite_index = spr_enemy_pikit_shooting;
    state = ENEMY_STATE.SHOOTING;
    shoot = true;
    if (tongue_inst.item_grabbed)
      tongue_inst.item_release = true;
  } else {
    enemy_update_state(ENEMY_STATE.SHOOTING);
  }
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.STANDING:

    if (can_shoot && distance_to_object(obj_link) <= 32 && floor_level == obj_link.floor_level) {
      if (obj_link.cape || obj_link.state == LINK_STATE.FALLING)
        break;

      enemy_update_state(ENEMY_STATE.SHOOTING);
    }
    break;

  case ENEMY_STATE.JUMPING:

    if (jump_landed) {
      enemy_update_state(ENEMY_STATE.STANDING);
    }
    break;

  case ENEMY_STATE.SHOOTING:
    if (!shoot && image_index >= 1.5) {
      obj_set_image_speed(0);
      image_index = 1;
      tongue_inst = instance_create_layer(x, y - 5, "Objs_" + get_floor_level_string(x, y), obj_enemy_pikit_tongue);
      tongue_inst.depth = depth - 5;
      tongue_inst.angle = (floor((point_direction(tongue_inst.x, tongue_inst.y, obj_link.x, obj_link.y - 6) + 22.5) / 45) * 45) mod 360;
      tongue_inst.parent_inst = id;
      tongue_inst.floor_level = floor_level;
      switch (tongue_inst.angle) {
        case 0:
          tongue_inst.offset_x = 4;
          break;
        case 45:
          tongue_inst.offset_x = 4;
          tongue_inst.offset_y = -4;
          break;
        case 90:
          tongue_inst.offset_y = -4;
          break;
        case 135:
          tongue_inst.offset_x = -4;
          tongue_inst.offset_y = -4;
          break;
        case 180:
          tongue_inst.offset_x = -4;
          break;
        case 225:
          tongue_inst.offset_x = -4;
          tongue_inst.offset_y = 4;
          break;
        case 270:
          tongue_inst.offset_y = 4;
          break;
        case 315:
          tongue_inst.offset_x = 4;
          tongue_inst.offset_y = 4;
          break;
      }
      shoot = true;
    } else if (shoot && !instance_exists(tongue_inst)) {
      obj_set_image_speed(1);
      if (image_index >= 2.75) {
        enemy_update_state(ENEMY_STATE.STANDING);
        shoot = false;
        can_shoot = false;
        alarm[1] = can_shoot_pause;
      }
    }
    break;
}
