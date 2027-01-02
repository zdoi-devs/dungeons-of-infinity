// Feather disable GM2064

/// @function sword_collision(_obj, [_list])
/// @desc Finds what Link's sword is touching, including the spin attack and the star.
/// @self Id.Instance
/// @param {Asset.GMObject} _obj Object to test against
/// @param {Id.DsList} [_list] List to add every instance to, or noone to return only one
/// @return {Id.Instance} The instance, or noone
function sword_collision(_obj, _list = noone) {
  if (obj_link.state == LINK_STATE.DASH && obj_link.dash_charge < 0)
    return sword_dash_collision(_obj, _list);

  // The star is not in A Link to the Past. Curtains, pots and bushes are not checked with areas there
  if (global.alttp_hitbox && obj_link.state != LINK_STATE.STAR &&
    (_obj == obj_enemy || _obj == obj_bone || _obj == obj_crystal_switch))
    return sword_hit_box_collision(_obj, _list);

  switch (obj_link.state) {
    default:
      if (obj_link.sword_charge == 0)
        break;
    case LINK_STATE.SWORD:
      if (_list == noone) {
        return obj_collision(x, y, _obj, floor_level);
      } else {
        obj_collision_list(_list, x, y, _obj, floor_level);
      }
      break;

    case LINK_STATE.STAR:
    case LINK_STATE.SWORD_SPIN:
      if (_list == noone) {
        return obj_collision_circle(star_collision_x, star_collision_y, star_collision_radius, _obj, floor_level);
      } else {
        obj_collision_circle_list(_list, star_collision_x, star_collision_y, star_collision_radius, _obj, floor_level);
      }
      break;
  }

  return noone;
}

/// @function sword_hit_box_collision(_obj, [_list])
/// @desc Finds what Link's sword is touching with the "ALttP Hitbox" option.
/// @self Id.Instance
/// @param {Asset.GMObject} _obj Object to test against
/// @param {Id.DsList} [_list] List to add every instance to, or noone to return only one
/// @return {Id.Instance} The instance, or noone
function sword_hit_box_collision(_obj, _list = noone) {
  var _found = (_list == noone ? ds_list_create() : _list);
  obj_collision_hit_box_list(_found, sword_get_hit_box(), _obj, floor_level);
  var _inst = (ds_list_empty(_found) ? noone : _found[| 0]);
  if (_list == noone)
    ds_list_destroy(_found);

  return _inst;
}

/// @function sword_find_soldier_weapon()
/// @desc Returns a soldier's weapon that Link's sword is touching.
/// @self Id.Instance
/// @return {Id.Instance} The weapon, or noone
function sword_find_soldier_weapon() {
  var _is_dashing = (obj_link.state == LINK_STATE.DASH && obj_link.dash_charge < 0);
  if (!global.alttp_hitbox || obj_link.state == LINK_STATE.STAR || _is_dashing)
    return obj_collision(x, y, obj_soldier_weapon, floor_level);

  var _sword_box = sword_get_hit_box();
  with (obj_soldier_weapon) {
    if (collision_check_floor_level(other.floor_level, id) && hit_boxes_touch(_sword_box, soldier_weapon_get_hit_box()))
      return id;
  }

  return noone;
}

/// @function sword_dash_collision(_obj, [_list])
/// @desc Finds what Link's sword is touching while he runs. It hits everything in the 16x16 pixels in front of
/// him, like in A Link to the Past.
/// @self Id.Instance
/// @param {Asset.GMObject} _obj Object to test against
/// @param {Id.DsList} [_list] List to add every instance to, or noone to return only one
/// @return {Id.Instance} The instance, or noone
function sword_dash_collision(_obj, _list = noone) {
  var _x1 = obj_link.x - 8;
  var _y1 = obj_link.y - 13;
  switch (obj_link.facing) {
    case DIR_UP:
      _y1 -= 16;
      break;
    case DIR_DOWN:
      _y1 += 8;
      break;
    case DIR_LEFT:
      _x1 -= 8;
      break;
    case DIR_RIGHT:
      _x1 += 8;
      break;
  }

  var _found = (_list == noone ? ds_list_create() : _list);
  obj_collision_rectangle_list(_found, _x1, _y1, _x1 + 15, _y1 + 15, _obj, floor_level);
  var _inst = (ds_list_empty(_found) ? noone : _found[| 0]);
  if (_list == noone)
    ds_list_destroy(_found);

  return _inst;
}

/// @function sword_reset_charge([_destroy_sword])
/// @desc Cancels the charge of the sword.
/// @self Id.Instance
/// @param {Bool} [_destroy_sword] True to remove the sword as well
function sword_reset_charge(_destroy_sword = true) {
  sword_charge = 0;
  sword_charge_play_sound = true;
  if (_destroy_sword)
    instance_destroy(obj_sword);
}

/// @function sword_swing_left(_img_index, _lx, _ly)
/// @desc Places the sword for each frame of a swing to the left.
/// @self Id.Instance
/// @param {Real} _img_index Current frame of Link's animation
/// @param {Real} _lx Link's x position
/// @param {Real} _ly Link's y position
function sword_swing_left(_img_index, _lx, _ly) {
  depth = obj_link.depth + 5;
  if (_img_index == 0) {
    image_index = 0;
    x = _lx - 1;
    y = _ly - 8;
    image_xscale = -1;
    depth = depth_behind_link;
  }
  if (_img_index == 1) {
    image_index = 1;
    x = _lx - 6;
    y = _ly - 7;
    image_xscale = -1;
    depth = depth_behind_link;
  }
  if (_img_index == 2) {
    image_index = 2;
    x = _lx - 8;
    y = _ly - 6;
    image_xscale = -1;
    depth = depth_behind_link;
  }
  if (_img_index == 3) {
    image_index = 3;
    x = _lx - 13;
    y = _ly - 6;
    image_xscale = -1;
    depth = depth_behind_link;
  }
  if (_img_index == 4) {
    image_index = 1;
    x = _lx - 9;
    y = _ly - 8;
    image_angle = 90;
    depth = depth_behind_link;
  }
  if (_img_index >= 5 && _img_index <= 8) {
    image_index = 0;
    x = _lx - 14;
    y = _ly - 4;
    image_angle = 90;
    depth = depth_in_front_of_link;
  }
  if (_img_index == 9) {
    image_index = 1;
    x = _lx - 9;
    y = _ly;
    image_xscale = -1;
    image_angle = 90;
    depth = depth_in_front_of_link;
  }
  if (_img_index == 10) {
    image_index = 2;
    x = _lx - 6;
    y = _ly + 4;
    image_xscale = -1;
    image_angle = 90;
    depth = depth_in_front_of_link;
  }
  if (_img_index >= 11) {
    image_index = 3;
    x = _lx - 1;
    y = _ly + 7;
    image_xscale = -1;
    image_angle = 90;
    depth = depth_in_front_of_link;
  }
  strike_x = _lx - 22;
  strike_y = _ly - 5;
}

/// @function sword_swing_right(_img_index, _lx, _ly)
/// @desc Places the sword for each frame of a swing to the right.
/// @self Id.Instance
/// @param {Real} _img_index Current frame of Link's animation
/// @param {Real} _lx Link's x position
/// @param {Real} _ly Link's y position
function sword_swing_right(_img_index, _lx, _ly) {
  if (_img_index == 0) {
    image_index = 0;
    x = _lx + 1;
    y = _ly - 8;
    depth = depth_behind_link;
  }
  if (_img_index == 1) {
    image_index = 1;
    x = _lx + 6;
    y = _ly - 7;
    depth = depth_behind_link;
  }
  if (_img_index == 2) {
    image_index = 2;
    x = _lx + 8;
    y = _ly - 6;
    depth = depth_behind_link;
  }
  if (_img_index == 3) {
    image_index = 3;
    x = _lx + 13;
    y = _ly - 6;
    depth = depth_behind_link;
  }
  if (_img_index == 4) {
    image_index = 1;
    x = _lx + 10;
    y = _ly - 7;
    image_yscale = -1;
    image_angle = 90;
    depth = depth_behind_link;
  }
  if (_img_index >= 5 && _img_index <= 8) {
    image_index = 0;
    x = _lx + 14;
    y = _ly - 4;
    image_yscale = -1;
    image_angle = 90;
    depth = depth_in_front_of_link;
  }
  if (_img_index == 9) {
    image_index = 1;
    x = _lx + 9;
    y = _ly;
    image_angle = -90;
    depth = depth_in_front_of_link;
  }
  if (_img_index == 10) {
    image_index = 2;
    x = _lx + 6;
    y = _ly + 4;
    image_angle = -90;
    depth = depth_in_front_of_link;
  }
  if (_img_index >= 11) {
    image_index = 3;
    x = _lx + 1;
    y = _ly + 7;
    image_angle = -90;
    depth = depth_in_front_of_link;
  }
  strike_x = _lx + 22;
  strike_y = _ly - 5;
}

/// @function sword_swing_up(_img_index, _lx, _ly)
/// @desc Places the sword for each frame of an upward swing.
/// @self Id.Instance
/// @param {Real} _img_index Current frame of Link's animation
/// @param {Real} _lx Link's x position
/// @param {Real} _ly Link's y position
function sword_swing_up(_img_index, _lx, _ly) {
  depth = depth_behind_link;
  if (_img_index == 0) {
    image_index = 0;
    x = _lx + 5;
    y = _ly - 7;
    image_xscale = -1;
    image_angle = -90;
  }
  if (_img_index == 1) {
    image_index = 1;
    x = _lx + 3;
    y = _ly - 11;
    image_xscale = -1;
    image_angle = -90;
  }
  if (_img_index == 2) {
    image_index = 2;
    x = _lx + 1;
    y = _ly - 15;
    image_xscale = -1;
    image_angle = -90;
  }
  if (_img_index == 3) {
    image_index = 3;
    x = _lx;
    y = _ly - 21;
    image_xscale = -1;
    image_angle = -90;
  }
  if (_img_index == 4) {
    image_index = 1;
    x = _lx - 1;
    y = _ly - 17;
  }
  if (_img_index >= 5 && _img_index <= 8) {
    image_index = 0;
    x = _lx - 5;
    y = _ly - 21;
  }
  if (_img_index == 9) {
    image_index = 1;
    x = _lx - 9;
    y = _ly - 15;
    image_xscale = -1;
  }
  if (_img_index == 10) {
    image_index = 2;
    x = _lx - 11;
    y = _ly - 10;
    image_xscale = -1;
  }
  if (_img_index >= 11) {
    image_index = 3;
    x = _lx - 14;
    y = _ly - 6;
    image_xscale = -1;
  }
  strike_x = _lx - 4;
  strike_y = _ly - 28;
}

/// @function sword_swing_down(_img_index, _lx, _ly)
/// @desc Places the sword for each frame of a downward swing.
/// @self Id.Instance
/// @param {Real} _img_index Current frame of Link's animation
/// @param {Real} _lx Link's x position
/// @param {Real} _ly Link's y position
function sword_swing_down(_img_index, _lx, _ly) {
  depth = depth_in_front_of_link;
  if (_img_index == 0) {
    image_index = 0;
    x = _lx - 2;
    y = _ly - 5;
    image_xscale = -1;
    image_angle = 90;
  }
  if (_img_index == 1) {
    image_index = 1;
    x = _lx - 1;
    y = _ly - 2;
    image_xscale = -1;
    image_angle = 90;
  }
  if (_img_index == 2) {
    image_index = 2;
    x = _lx;
    y = _ly + 1;
    image_xscale = -1;
    image_angle = 90;
  }
  if (_img_index == 3) {
    image_index = 3;
    x = _lx + 1;
    y = _ly + 5;
    image_xscale = -1;
    image_angle = 90;
  }
  if (_img_index == 4) {
    image_index = 1;
    x = _lx + 1;
    y = _ly + 1;
    image_angle = 180;
  }
  if (_img_index >= 5 && _img_index <= 8) {
    image_index = 0;
    x = _lx + 4;
    y = _ly + 5;
    image_angle = 180;
  }
  if (_img_index == 9) {
    image_index = 1;
    x = _lx + 8;
    y = _ly - 1;
    image_xscale = -1;
    image_angle = 180;
  }
  if (_img_index == 10) {
    image_index = 2;
    x = _lx + 10;
    y = _ly - 3;
    image_xscale = -1;
    image_angle = 180;
  }
  if (_img_index >= 11) {
    image_index = 3;
    x = _lx + 14;
    y = _ly - 5;
    image_xscale = -1;
    image_angle = 180;
  }
  strike_x = _lx + 4;
  strike_y = _ly + 12;
}

/// @function sword_poke_place(_img_index, _lx, _ly)
/// @desc Places the sword for each frame of a poke.
/// @self Id.Instance
/// @param {Real} _img_index Current frame of Link's animation
/// @param {Real} _lx Link's x position
/// @param {Real} _ly Link's y position
function sword_poke_place(_img_index, _lx, _ly) {
  switch (obj_link.facing) {
    case DIR_DOWN:
      switch (_img_index) {
        case 0:
          x = _lx + 7;
          y = _ly - 5;
          image_index = 0;
          image_angle = 180;
          break;

        case 1:
          x = _lx + 2;
          y = _ly + 1;
          image_index = 1;
          image_angle = 180;
          break;

        case 2:
          x = _lx + 6;
          y = _ly - 1;
          image_index = 0;
          image_angle = 180;
          break;
      }
      break;

    case DIR_UP:

      depth = depth_behind_link;

      switch (_img_index) {
        case 0:
          x = _lx - 7;
          y = _ly - 9;
          image_index = 0;
          break;

        case 1:
          x = _lx - 3;
          y = _ly - 12;
          image_index = 1;
          break;

        case 2:
          x = _lx - 7;
          y = _ly - 4;
          image_index = 0;
          break;
      }
      break;

    case DIR_RIGHT:

      depth = depth_in_front_of_link;
      image_index = 0;
      image_xscale = -1;
      image_angle = -90;
      switch (_img_index) {
        case 0:
          x = _lx + 4;
          y = _ly - 2;
          break;
        case 1:
          x = _lx + 9;
          y = _ly - 5;
          break;

        case 2:
          x = _lx;
          y = _ly - 5;
          break;
      }
      break;

    case DIR_LEFT:

      depth = depth_in_front_of_link;
      image_index = 0;
      image_angle = 90;
      image_xscale = -1;
      switch (_img_index) {
        case 0:
          x = _lx - 4;
          y = _ly - 2;
          break;

        case 1:
          x = _lx - 9;
          y = _ly - 5;
          break;

        case 2:
          x = _lx;
          y = _ly - 5;
          break;
      }
      break;
  }
}

/// @function sword_star_place(_img_index, _lx, _ly)
/// @desc Places the sword for each frame of the star spin.
/// @self Id.Instance
/// @param {Real} _img_index Current frame of Link's animation
/// @param {Real} _lx Link's x position
/// @param {Real} _ly Link's y position
/// @return {Bool} True when the sword can hit something
function sword_star_place(_img_index, _lx, _ly) {
  image_index = 1;
  var _check_collision = true;
  depth = depth_in_front_of_link;

  switch (_img_index) {
    case 0: // Down 1
      x = _lx + 8;
      y = _ly - 7;
      image_xscale = -1;
      image_angle = -90;
      break;

    case 1: // Down 2
      x = _lx + 8;
      y = _ly - 2;
      image_angle = -90;
      break;
    case 2: // Left 1
      x = _lx + 3;
      y = _ly + 1;
      image_xscale = -1;
      image_angle = 180;
      break;
    case 3: // Left 2
      x = _lx - 4;
      y = _ly + 1;
      image_angle = 180;
      break;
    case 4: // Up 1
      x = _lx - 8;
      y = _ly - 2;
      image_xscale = -1;
      image_angle = 90;
      break;
    case 5: // Up 2
      x = _lx - 8;
      y = _ly - 9;
      image_angle = 90;
      break;
    case 6: // Right 1
      x = _lx - 5;
      y = _ly - 12;
      image_xscale = -1;
      depth = depth_behind_link;
      break;

    case 7: // Right 2
      x = _lx + 3;
      y = _ly - 12;
      depth = depth_behind_link;
      break;
  }

  return _check_collision;
}

/// @function sword_spin_left(_img_index, _lx, _ly, _check_collision)
/// @desc Places the sword for each frame of a spin attack that starts facing left.
/// @self Id.Instance
/// @param {Real} _img_index Current frame of Link's animation
/// @param {Real} _lx Link's x position
/// @param {Real} _ly Link's y position
/// @param {Bool} _check_collision True when the sword can hit something
/// @return {Bool} True when the sword can hit something
function sword_spin_left(_img_index, _lx, _ly, _check_collision) {
  switch (_img_index) {
    case 0:
      _check_collision = false;
    case 3:
    case 12:
      x = _lx + 10;
      y = _ly - 10;
      depth = depth_behind_link;
      break;

    case 1:
    case 2:
      x = _lx + 1;
      y = _ly - 14;
      image_xscale = -1;
      depth = depth_behind_link;
      _check_collision = false;
      break;

    case 4: // Down 1
      x = _lx + 8;
      y = _ly - 7;
      image_xscale = -1;
      image_angle = -90;
      break;

    case 5: // Down 2
      x = _lx + 8;
      y = _ly - 2;
      image_angle = -90;
      break;
    case 6: // Left 1
      x = _lx + 3;
      y = _ly + 1;
      image_xscale = -1;
      image_angle = 180;
      break;
    case 7: // Left 2
      x = _lx - 4;
      y = _ly + 1;
      image_angle = 180;
      break;
    case 8: // Up 1
      x = _lx - 8;
      y = _ly - 2;
      image_xscale = -1;
      image_angle = 90;
      break;
    case 9: // Up 2
      x = _lx - 8;
      y = _ly - 9;
      image_angle = 90;
      break;
    case 10: // Right 1
      x = _lx - 5;
      y = _ly - 12;
      image_xscale = -1;
      depth = depth_behind_link;
      break;

    case 11: // Right 2
      x = _lx + 3;
      y = _ly - 12;
      depth = depth_behind_link;
      break;
  }

  return _check_collision;
}

/// @function sword_spin_right(_img_index, _lx, _ly, _check_collision)
/// @desc Places the sword for each frame of a spin attack that starts facing right.
/// @self Id.Instance
/// @param {Real} _img_index Current frame of Link's animation
/// @param {Real} _lx Link's x position
/// @param {Real} _ly Link's y position
/// @param {Bool} _check_collision True when the sword can hit something
/// @return {Bool} True when the sword can hit something
function sword_spin_right(_img_index, _lx, _ly, _check_collision) {
  switch (_img_index) {
    case 0:
      _check_collision = false;
    case 3:
    case 12:
      x = _lx - 10;
      y = _ly - 4;
      image_angle = 180;
      depth = depth_in_front_of_link;
      break;

    case 1:
    case 2:
      x = _lx;
      y = _ly - 1;
      image_xscale = -1;
      image_angle = 180;
      depth = depth_in_front_of_link;
      _check_collision = false;
      break;
    case 4: // Up 1
      x = _lx - 8;
      y = _ly - 2;
      image_xscale = -1;
      image_angle = 90;
      break;
    case 5: // Up 2
      x = _lx - 8;
      y = _ly - 9;
      image_angle = 90;
      break;
    case 6: // Right 1
      x = _lx - 5;
      y = _ly - 12;
      image_xscale = -1;
      depth = depth_behind_link;
      break;

    case 7: // Right 2
      x = _lx + 3;
      y = _ly - 12;
      depth = depth_behind_link;
      break;
    case 8: // Down 1
      x = _lx + 8;
      y = _ly - 7;
      image_xscale = -1;
      image_angle = -90;
      break;

    case 9: // Down 2
      x = _lx + 8;
      y = _ly - 2;
      image_angle = -90;
      break;
    case 10: // Left 1
      x = _lx + 3;
      y = _ly + 1;
      image_xscale = -1;
      image_angle = 180;
      break;
    case 11: // Left 2
      x = _lx - 4;
      y = _ly + 1;
      image_angle = 180;
      break;
  }

  return _check_collision;
}

/// @function sword_spin_up(_img_index, _lx, _ly, _check_collision)
/// @desc Places the sword for each frame of a spin attack that starts facing up.
/// @self Id.Instance
/// @param {Real} _img_index Current frame of Link's animation
/// @param {Real} _lx Link's x position
/// @param {Real} _ly Link's y position
/// @param {Bool} _check_collision True when the sword can hit something
/// @return {Bool} True when the sword can hit something
function sword_spin_up(_img_index, _lx, _ly, _check_collision) {
  switch (_img_index) {
    case 0:
      _check_collision = false;
    case 3:
    case 12:
      x = _lx - 5;
      y = _ly - 12;
      image_angle = 90;
      depth = depth_behind_link;
      break;

    case 1:
    case 2:
      x = _lx - 7;
      y = _ly - 3;
      image_xscale = -1;
      image_angle = 90;
      depth = depth_behind_link;
      _check_collision = false;
      break;

    case 4: // Right 1
      x = _lx - 5;
      y = _ly - 12;
      image_xscale = -1;
      depth = depth_behind_link;
      break;

    case 5: // Right 2
      x = _lx + 3;
      y = _ly - 12;
      depth = depth_behind_link;
      break;

    case 6: // Down 1
      x = _lx + 8;
      y = _ly - 7;
      image_xscale = -1;
      image_angle = -90;
      break;

    case 7: // Down 2
      x = _lx + 8;
      y = _ly - 2;
      image_angle = -90;
      break;
    case 8: // Left 1
      x = _lx + 3;
      y = _ly + 1;
      image_xscale = -1;
      image_angle = 180;
      break;
    case 9: // Left 2
      x = _lx - 4;
      y = _ly + 1;
      image_angle = 180;
      break;
    case 10: // Up 1
      x = _lx - 8;
      y = _ly - 2;
      image_xscale = -1;
      image_angle = 90;
      break;
    case 11: // Up 2
      x = _lx - 8;
      y = _ly - 9;
      image_angle = 90;
      break;
  }

  return _check_collision;
}

/// @function sword_spin_down(_img_index, _lx, _ly, _check_collision)
/// @desc Places the sword for each frame of a spin attack that starts facing down.
/// @self Id.Instance
/// @param {Real} _img_index Current frame of Link's animation
/// @param {Real} _lx Link's x position
/// @param {Real} _ly Link's y position
/// @param {Bool} _check_collision True when the sword can hit something
/// @return {Bool} True when the sword can hit something
function sword_spin_down(_img_index, _lx, _ly, _check_collision) {
  switch (_img_index) {
    case 0:
      _check_collision = false;
    case 3:
    case 12:
      x = _lx + 4;
      y = _ly + 1;
      image_angle = -90;
      depth = depth_behind_link;
      break;

    case 1:
    case 2:
      x = _lx + 8;
      y = _ly - 9;
      image_xscale = -1;
      image_angle = -90;
      depth = depth_behind_link;
      _check_collision = false;
      break;

    case 4: // Left 1
      x = _lx + 3;
      y = _ly + 1;
      image_xscale = -1;
      image_angle = 180;
      break;
    case 5: // Left 2
      x = _lx - 4;
      y = _ly + 1;
      image_angle = 180;
      break;
    case 6: // Up 1
      x = _lx - 8;
      y = _ly - 2;
      image_xscale = -1;
      image_angle = 90;
      break;
    case 7: // Up 2
      x = _lx - 8;
      y = _ly - 9;
      image_angle = 90;
      break;
    case 8: // Right 1
      x = _lx - 5;
      y = _ly - 12;
      image_xscale = -1;
      depth = depth_behind_link;
      break;

    case 9: // Right 2
      x = _lx + 3;
      y = _ly - 12;
      depth = depth_behind_link;
      break;

    case 10: // Down 1
      x = _lx + 8;
      y = _ly - 7;
      image_xscale = -1;
      image_angle = -90;
      break;

    case 11: // Down 2
      x = _lx + 8;
      y = _ly - 2;
      image_angle = -90;
      break;
  }

  return _check_collision;
}

/// @function sword_charge_place(_img_index, _lx, _ly)
/// @desc Places the charged sword in front of Link and creates its sparkles.
/// @self Id.Instance
/// @param {Real} _img_index Current frame of Link's animation
/// @param {Real} _lx Link's x position
/// @param {Real} _ly Link's y position
/// @return {Bool} True when the sword can hit something
function sword_charge_place(_img_index, _lx, _ly) {
  var _check_collision = true;
  var _sparkle_x, _sparkle_y, _sparkle_depth;
  var _walking = (obj_link.state == LINK_STATE.WALKING || obj_link.state == LINK_STATE.DASH);

  if (obj_link.state == LINK_STATE.DASH || obj_link.dash_resume)
    create_sparkle = false; // It is not charging

  switch (obj_link.facing) {
    case DIR_LEFT:
      depth = depth_in_front_of_link;
      image_index = 0;
      x = _lx - 4;
      y = _ly - 3;
      if (_walking)
        y += ((_img_index + 1) mod 3); // Adjust sword based on link's moving frame
      image_angle = 90;
      if (create_sparkle) {
        _sparkle_x = obj_link.x - 2 - lerp(0, 15 + global.inventory.ItemData[ITEM_CLASS.SWORD].Index, obj_link.sword_charge);
        _sparkle_y = y - 1 + irandom_range(-3, 3);
        _sparkle_depth = depth_in_front_of_link;
      }
      break;

    case DIR_RIGHT:
      depth = depth_in_front_of_link;
      image_index = 0;
      x = _lx + 4;
      y = _ly - 3;
      if (_walking)
        y += ((_img_index + 1) mod 3); // Adjust sword based on link's moving frame
      image_yscale = -1;
      image_angle = 90;
      if (create_sparkle) {
        _sparkle_x = obj_link.x + 2 + lerp(0, 15 + global.inventory.ItemData[ITEM_CLASS.SWORD].Index, obj_link.sword_charge);
        _sparkle_y = y - 1 + irandom_range(-3, 3);
        _sparkle_depth = depth_in_front_of_link;
      }
      break;

    case DIR_UP:
      depth = depth_behind_link;
      image_index = 1;
      x = _lx - 3;
      y = _ly - 10;
      if (_walking)
        y += ((_img_index + 1) mod 3); // Adjust sword based on link's moving frame
      if (create_sparkle) {
        _sparkle_x = obj_link.x - 1 - lerp(7, 0, obj_link.sword_charge) + irandom_range(-3, 3);
        _sparkle_y = obj_link.y - 8 - lerp(0, 15 + global.inventory.ItemData[ITEM_CLASS.SWORD].Index, obj_link.sword_charge);
        _sparkle_depth = depth_in_front_of_link;
      }
      break;

    case DIR_DOWN:
      depth = depth_in_front_of_link;
      image_index = 1;
      x = _lx + 3;
      y = _ly - 2;
      if (_walking)
        y += ((_img_index + 1) mod 3); // Adjust sword based on link's moving frame
      image_angle = 180;
      if (create_sparkle) {
        _sparkle_x = obj_link.x + lerp(6, 0, obj_link.sword_charge) + irandom_range(-3, 3);
        _sparkle_y = obj_link.y - 6 + lerp(0, 15 + global.inventory.ItemData[ITEM_CLASS.SWORD].Index, obj_link.sword_charge);
        _sparkle_depth = depth_in_front_of_link;
      }
      break;
  }

  if (create_sparkle) {
    if (ready_spark && obj_link.sword_charge >= SWORD_CHARGE_READY) {
      instance_create_depth(_sparkle_x, _sparkle_y, _sparkle_depth, obj_sparkle2);
      ready_spark = false;
    } else {
      instance_create_depth(_sparkle_x, _sparkle_y, _sparkle_depth, obj_sparkle);
    }
    create_sparkle = false;
  }

  return _check_collision;
}

/// @function sword_check_collision(_check_collision)
/// @desc Hits everything the sword touches: enemies, weapons, walls and objects.
/// @self Id.Instance
/// @param {Bool} _check_collision True when the sword can hit something
function sword_check_collision(_check_collision) {
  if (_check_collision) {
    star_collision_x = obj_link.x - 1;
    star_collision_y = obj_link.y - 8;

    sword_collision(obj_enemy, global.sword_collision_list);

    for (var i = 0; i < ds_list_size(global.sword_collision_list); i++) {
      var _enemy_inst = global.sword_collision_list[| i];

      var _hit = false;

      with (_enemy_inst) {
        if (state != ENEMY_STATE.KNOCK_BACK && state != ENEMY_STATE.PUSH_BACK) {
          switch (obj_link.state) {
            default:
              if (obj_link.sword_charge == 0)
                break;
            case LINK_STATE.SWORD:
              if (global.alttp_hitbox || in_front_of_link(x, y)) {
                _hit = enemy_link_weapon_hit(LINK_WEAPON_CLASS.SWORD, 0, self, other.strike_x, other.strike_y, point_direction(obj_link.x, obj_link.y, x, y));
              }
              break;
            case LINK_STATE.STAR:
            case LINK_STATE.SWORD_SPIN:
              _hit = enemy_link_weapon_hit(LINK_WEAPON_CLASS.SWORD, 0, self, obj_link.x, obj_link.y, point_direction(obj_link.x, obj_link.y, x, y));
              break;
          }
          if (_hit) {
            if (instance_exists(obj_sword_beam))
              instance_destroy(obj_sword_beam);
          }
        }
      }

      if (_hit) {
        obj_link.sword_charge_allowed = false;
        if (sword_do_sword_poke())
          exit;
        break;
      }
    }

    var _soldier_weapon_inst = sword_find_soldier_weapon();
    if (_soldier_weapon_inst != noone) {
      if (_soldier_weapon_inst.object_index != obj_soldier_weapon_mace) {
        if (enemy_can_hurt_link(_soldier_weapon_inst.soldier_inst)) {
          instance_create_layer(_soldier_weapon_inst.x, _soldier_weapon_inst.y, "ObjsHigher_Upper", obj_wall_hit, { play_sound: true });

          with (_soldier_weapon_inst.soldier_inst) {
            pushback = true;

            if (global.alttp_hitbox || in_front_of_link(x, y)) {
              var _hit = enemy_link_weapon_hit(LINK_WEAPON_CLASS.SWORD, 0, self, other.strike_x, other.strike_y, point_direction(obj_link.x, obj_link.y, x, y));
              if (_hit) {
                obj_link.sword_charge_allowed = false;
                if (sword_do_sword_poke())
                  exit;
                exit;
              }
            }
          }
        }
      }
    }

    var _bone_inst = sword_collision(obj_bone);
    if (_bone_inst != noone) {
      _bone_inst.destroyed = true;
      if (sword_do_sword_poke())
        exit;
    }

    var _crystal_inst = sword_collision(obj_crystal_switch);
    if (_crystal_inst != noone) {
      if (!_crystal_inst.hit_pause) {
        with (obj_sword_beam) {
          instance_destroy(id);
        }
        _crystal_inst.hit = true;
        if (sword_do_sword_poke())
          exit;
      }
    }

    var _curtain_inst = sword_collision(obj_curtain);
    if (_curtain_inst != noone) {
      curtain_reveal(_curtain_inst);
      if (!_curtain_inst.revealed) {
        if (sword_do_sword_poke())
          exit;
      }
    }

    var _pickup_obj_inst = sword_collision(obj_pickup_obj);
    if (_pickup_obj_inst != noone) {
      if (sword_can_destroy(_pickup_obj_inst)) {
        _pickup_obj_inst.state = PICKUP_OBJ_STATE.DESTROYED;
      } else {
        if (!instance_exists(obj_wall_hit))
          instance_create_layer(_pickup_obj_inst.x, _pickup_obj_inst.y - 4, "ObjsHigher_" + _pickup_obj_inst.floor_level_str, obj_wall_hit, { play_sound: true });
      }

      if (sword_do_sword_poke())
        exit;
    }
  }
}
