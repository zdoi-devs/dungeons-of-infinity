/// @function shield_draw()
/// @desc Draws Link's shield.
/// @self Id.Instance
function shield_draw() {
  if (global.inventory.ItemData[ITEM_CLASS.SHIELD].Index < 0)
    exit;

  if (aghanim_taking_items)
    return false;

  if (cape)
    exit;

  switch (state) {
    default:
      exit;
    // continue drawing the shield only if in these states
    case LINK_STATE.IDLE:
    case LINK_STATE.STANDING:
    case LINK_STATE.WALKING:
    case LINK_STATE.SWORD:
    case LINK_STATE.SWORD_POKE:
    case LINK_STATE.HOOKSHOT:
    case LINK_STATE.BOOMERANG:
    case LINK_STATE.ROD:
    case LINK_STATE.TREASURE_OPENING:
    case LINK_STATE.INVENTORY:
    case LINK_STATE.DIALOGUE:
    case LINK_STATE.AUTO_MOVE:
    case LINK_STATE.DASH:

      break;
  }

  if (item_holding != noone && instance_exists(item_holding))
    exit; // If holding an item don't draw shield

  var _pos_x, _pos_y;
  if (obj_camera.room_transition == DIR_NONE || obj_camera.open_transition) { // You can spot the larger shields at Link's feet when he's waiting at a door for the camera to finish transitoning, so don't draw the shield during the transition
    var _img_ind = floor(image_index);
    switch (state) {
      default:
        shield_dir = facing;
        break;

      // For these weapons he's holding the shield at a different orientation than his facing dir
      case LINK_STATE.BOOMERANG:
        switch (facing) {
          case DIR_UP:
            shield_dir = (_img_ind == 0 ? DIR_UP : DIR_RIGHT);
            break;
          case DIR_DOWN:
            shield_dir = (_img_ind == 0 ? DIR_DOWN : DIR_LEFT);
            break;
          case DIR_LEFT:
          case DIR_RIGHT:
            shield_dir = DIR_UP;
            break;
        }
        break;

      case LINK_STATE.STANDING:
      case LINK_STATE.INVENTORY:
      case LINK_STATE.IDLE:
      case LINK_STATE.WALKING:
      case LINK_STATE.AUTO_MOVE:
      case LINK_STATE.DASH:
        if (sword_charge == 0) {
          shield_dir = facing;
          break;
        }
      case LINK_STATE.SWORD:
      case LINK_STATE.SWORD_POKE:
      case LINK_STATE.HOOKSHOT:
      case LINK_STATE.ROD:
        switch (facing) {
          case DIR_UP:
            shield_dir = DIR_RIGHT;
            break;
          case DIR_DOWN:
            shield_dir = DIR_LEFT;
            break;
          case DIR_LEFT:
          case DIR_RIGHT:
            shield_dir = DIR_UP;
            break;
        }
        break;
    }

    var _state = (state == LINK_STATE.IDLE || state == LINK_STATE.TREASURE_OPENING || state == LINK_STATE.INVENTORY || state == LINK_STATE.DIALOGUE ? LINK_STATE.STANDING : (state == LINK_STATE.AUTO_MOVE || state == LINK_STATE.DASH ? LINK_STATE.WALKING : state));

    if (wall_poke_frame != -1) {
      _pos_x = x + shield_offset_x[LINK_STATE.SWORD_POKE][facing][_img_ind];
      _pos_y = y + shield_offset_y[LINK_STATE.SWORD_POKE][facing][_img_ind];
    } else if (sword_charge > 0) {
      switch (state) {
        case LINK_STATE.STANDING:
        case LINK_STATE.INVENTORY:
        case LINK_STATE.IDLE:
          _pos_x = x + shield_offset_x_sword_charge_stand[facing][_img_ind];
          _pos_y = y + shield_offset_y_sword_charge_stand[facing][_img_ind];
          break;
        default:
          _pos_x = x + shield_offset_x_sword_charge_walk[facing][_img_ind];
          _pos_y = y + shield_offset_y_sword_charge_walk[facing][_img_ind];
          break;
      }
    } else {
      _pos_x = x + shield_offset_x[_state][facing][_img_ind];
      _pos_y = y + shield_offset_y[_state][facing][_img_ind];
    }

    draw_sprite(shield_sprite[global.inventory.ItemData[ITEM_CLASS.SHIELD].Index][shield_dir], 0, _pos_x, _pos_y);
  }
}

/// @function shield_hit(_inst, _x, _y)
/// @desc Checks whether Link's shield blocks an attack.
/// @self Id.Instance
/// @param {Id.Instance} _inst Projectile or enemy that hits
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @return {Bool} True if it is blocked
function shield_hit(_inst, _x, _y) {
  if (global.inventory.ItemData[ITEM_CLASS.SHIELD].Index == -1)
    return false;

  if (state == LINK_STATE.HIT || invincible || cape || item_holding != noone)
    return false;

  if (state != LINK_STATE.STANDING && state != LINK_STATE.WALKING && state != LINK_STATE.AUTO_MOVE && state != LINK_STATE.DASH)
    return false;

  switch (_inst.object_index) {
    case obj_bone:
    case obj_rock:
    case obj_red_ball:
      if (global.inventory.ItemData[ITEM_CLASS.SHIELD].Index < 0)
        return false;
      break;

    case obj_enemy_fireball:
      if (global.inventory.ItemData[ITEM_CLASS.SHIELD].Index < 1)
        return false;
      break;

    case obj_beam:
    case obj_enemy_fireball2:
      if (global.inventory.ItemData[ITEM_CLASS.SHIELD].Index < 2)
        return false;
      break;

    case obj_enemy_beamos:
      if (global.inventory.ItemData[ITEM_CLASS.SHIELD].Index < 3)
        return false;
      break;
  }

  var _shield_hit = false;

  var _d = point_direction(x, y - 6, _x, _y);

  // Adjust shield when holding sword out since Link holds it to his side
  var _facing = facing;
  if (sword_charge > 0) {
    switch (facing) {
      case DIR_UP:
        _facing = DIR_RIGHT;
        break;
      case DIR_DOWN:
        _facing = DIR_LEFT;
        break;
      case DIR_LEFT:
      case DIR_RIGHT:
        _facing = DIR_UP;
        break;
    }
  }

  // In A Link to the Past, the shield has an area of its own for these, in front of Link
  if (global.alttp_hitbox && _inst.object_index == obj_red_ball) {
    var _ball_box;
    with (_inst)
      _ball_box = projectile_get_hit_box(x, y);

    var _area = global.shield_hit_boxes[_facing];
    var _left = floor(x) + _area[0];
    var _top = floor(y) + _area[1];
    return hit_boxes_touch(_ball_box, [_left, _top, _left + _area[2], _top + _area[3]]) &&
      !hit_boxes_touch(_ball_box, link_get_hit_box(x, y));
  }

  switch (_facing) {
    case DIR_UP:
      if (_d >= 20 && _d <= 160)
        _shield_hit = true;
      break;
    case DIR_DOWN:
      if (_d >= 200 && _d <= 340)
        _shield_hit = true;
      break;
    case DIR_LEFT:
      if (_d >= 110 && _d <= 250)
        _shield_hit = true;
      break;
    case DIR_RIGHT:
      if ((_d >= 0 && _d <= 70) || (_d >= 290 && _d < 360))
        _shield_hit = true;
      break;
  }

  return _shield_hit;
}
