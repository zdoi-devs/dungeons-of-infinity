/// @function soldier_update_head(_dir)
/// @desc Turns the head of a soldier.
/// @self Id.Instance
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
function soldier_update_head(_dir) {
  head_dir = _dir;
  switch (_dir) {
    case DIR_LEFT:
      head_spr = spr_enemy_soldier_head_left;
      break;
    case DIR_RIGHT:
      head_spr = spr_enemy_soldier_head_right;
      break;
    case DIR_UP:
      head_spr = spr_enemy_soldier_head_up;
      break;
    case DIR_DOWN:
      head_spr = spr_enemy_soldier_head_down;
      break;
  }
}

/// @function soldier_advanced_update_running_dir([_update_weapon])
/// @desc Makes a soldier run straight at Link.
/// @self Id.Instance
/// @param {Bool} [_update_weapon] True to turn the weapon as well
function soldier_advanced_update_running_dir(_update_weapon = true) {
  soldier_update_dir(dir_face_link());
  var _dir_to_link = point_direction(x, y, obj_link.x, obj_link.y);
  vx = lengthdir_x(travel_speed, _dir_to_link);
  vy = lengthdir_y(travel_speed, _dir_to_link);
  if (_update_weapon)
    soldier_update_weapon_sprite();
  strafe = false;
  alarm[1] = 20;
}

/// @function soldier_update_dir(_dir)
/// @desc Turns a soldier and updates its sprites and speed.
/// @self Id.Instance
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
function soldier_update_dir(_dir) {
  dir = _dir;
  soldier_update_head(dir);
  enemy_update_sprite(state);
  enemy_update_v(travel_speed);
}

/// @function soldier_update_weapon_sprite()
/// @desc Updates the weapon sprite of a soldier for its direction.
/// @self Id.Instance
function soldier_update_weapon_sprite() {
  switch (dir) {
    case DIR_UP:
      weapon_inst.sprite_index = asset_get_index("spr_soldier_weapon_" + global.soldier_weapon_str[weapon] + "_up");
      break;
    case DIR_DOWN:
      weapon_inst.sprite_index = asset_get_index("spr_soldier_weapon_" + global.soldier_weapon_str[weapon] + "_down");
      break;
    case DIR_LEFT:
      weapon_inst.sprite_index = asset_get_index("spr_soldier_weapon_" + global.soldier_weapon_str[weapon] + "_left");
      break;
    case DIR_RIGHT:
      weapon_inst.sprite_index = asset_get_index("spr_soldier_weapon_" + global.soldier_weapon_str[weapon] + "_right");
      break;
  }
}

/// @function soldier_advanced_step_running()
/// @desc Makes an advanced soldier chase Link.
/// @self Id.Instance
function soldier_advanced_step_running() {
  if (obj_link.cape) {
    enemy_update_state(ENEMY_STATE.STANDING);
    exit;
  }

  if (!strafe) {
    if (dir == DIR_UP || dir == DIR_DOWN) {
      if (wall_collide_y) {
        if (x <= obj_link.x) {
          strafe_dir = DIR_RIGHT;
          vx = run_speed;
        } else {
          strafe_dir = DIR_LEFT;
          vx = -run_speed;
        }
        strafe = true;
      }
    } else if (dir == DIR_LEFT || dir == DIR_RIGHT) {
      if (wall_collide_x) {
        if (y <= obj_link.y) {
          strafe_dir = DIR_DOWN;
          vy = run_speed;
        } else {
          strafe_dir = DIR_UP;
          vy = -run_speed;
        }
        strafe = true;
      }
    }

    if (strafe)
      alarm[1] = strafe_time;
  }

  var _update_dir = false;

  if (strafe) {
    switch (strafe_dir) {
      case DIR_LEFT:

        if (wall_collide_y) {
          if (wall_collide_x) {
            strafe_dir = DIR_RIGHT;
            vx = run_speed;
          }
          vy = dir == DIR_DOWN ? run_speed : -run_speed;
        } else {
          _update_dir = true;
        }
        break;

      case DIR_RIGHT:

        if (wall_collide_y) {
          if (wall_collide_x) {
            strafe_dir = DIR_LEFT;
            vx = -run_speed;
          }
          vy = dir == DIR_DOWN ? run_speed : -run_speed;
        } else {
          _update_dir = true;
        }
        break;

      case DIR_UP:
        if (wall_collide_x) {
          if (wall_collide_y) {
            strafe_dir = DIR_DOWN;
            vy = run_speed;
          }
          vx = dir == DIR_RIGHT ? run_speed : -run_speed;
        } else {
          _update_dir = true;
        }
        break;

      case DIR_DOWN:

        if (wall_collide_x) {
          if (wall_collide_y) {
            strafe_dir = DIR_UP;
            vy = -run_speed;
          }
          vx = dir == DIR_RIGHT ? run_speed : -run_speed;
        } else {
          _update_dir = true;
        }
        break;
    }

    // Check if soldier is running away from link, if so update his dir
    switch (dir) {
      case DIR_UP:
        if (y < obj_link.y)
          _update_dir = true;
        break;
      case DIR_DOWN:
        if (y > obj_link.y)
          _update_dir = true;
        break;
      case DIR_LEFT:
        if (x < obj_link.x)
          _update_dir = true;
        break;
      case DIR_RIGHT:
        if (x > obj_link.x)
          _update_dir = true;
        break;
    }

    if (_update_dir) {
      soldier_advanced_update_running_dir();
    }
  }
}

/// @function soldier_weapon_get_hit_box()
/// @desc Returns the area in which a soldier's weapon hits with the "ALttP Hitbox" option.
/// @self Id.Instance
/// @return {Array<Real>} Left, top, right and bottom edge in room pixels, or undefined if nothing can touch it
function soldier_weapon_get_hit_box() {
  if (object_index == obj_soldier_weapon_mace) {
    if (!spin)
      return undefined; // The soldier only holds it

    return [floor(x) - 8, floor(y) - 8, floor(x) + 8, floor(y) + 8];
  }

  // The other soldiers hold their weapon in ways that are not in the original
  if (!instance_exists(soldier_inst) || soldier_inst.object_index != obj_enemy_soldier_advanced)
    return [bbox_left, bbox_top, bbox_right, bbox_bottom];

  var _area = global.soldier_weapon_hit_boxes[soldier_inst.dir];
  var _left = floor(x) + _area[0];
  var _top = floor(y) + _area[1];
  return [_left, _top, _left + SOLDIER_WEAPON_HIT_BOX_SIZE, _top + SOLDIER_WEAPON_HIT_BOX_SIZE];
}
