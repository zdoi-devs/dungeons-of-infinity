/// @function wall_collision(_collided_wall_list, _vx, _vy, _wall_obj)
/// @desc Moves the caller out of the walls it is about to hit. Call it once per axis.
/// @self Id.Instance
/// @param {Id.DsList} _collided_wall_list List that receives the walls that were hit
/// @param {Real} _vx Horizontal movement to test
/// @param {Real} _vy Vertical movement to test
/// @param {Asset.GMObject} _wall_obj Wall object to test against
/// @return {Bool} Whether the move succeeded without being blocked
function wall_collision(_collided_wall_list, _vx, _vy, _wall_obj) {
  // Detects all walls in collision and stores them in collided_wall_list
  // This should be used seperately for vx and vy

  success = true;

  var _wall_list = ds_list_create();
  ds_list_clear(_wall_list);

  var _walls;
  if (object_index == obj_link) // Temp, convert Link to use y_base
    _walls = instance_place_list(x + _vx, y + _vy, _wall_obj, _wall_list, false);
  else
    _walls = instance_place_list(x + _vx, y_base + _vy, _wall_obj, _wall_list, false);

  if (object_index == obj_link) {
    // If there's more than 1 walls, we have to check to see if one of those is moving, If so, remove it from the list so we can perform the collision on the non-moving one only
    if (_walls > 1) {
      for (var i = 0; i < _walls; i++) {
        var _wall_inst = _wall_list[| i];
        if (_wall_inst.block_link && _wall_inst.move_start && !_wall_inst.moved) {
          ds_list_delete(_wall_list, i);
          _walls--;
        }
      }
    }
  }

  ds_list_clear(_collided_wall_list);

  for (var i = 0; i < _walls; i++) {
    var _wall_inst = _wall_list[| i];

    if (object_index == obj_link) {
      var _condition = (_wall_inst.block_link || (_wall_inst.block_link_carry && item_holding != noone && !_wall_inst.is_hidden_obj));

      if (_condition && (floor_level == _wall_inst.floor_level || _wall_inst.floor_level == UPPER_LOWER)) {
        if (_vx != 0) {
          if (_vx > 0) {
            x = (x - bbox_right + _wall_inst.bbox_left);
          } else {
            x = (x + _wall_inst.bbox_right - bbox_left);
          }
        }
        if (_vy != 0) {
          if (_vy > 0) {
            y = (y - bbox_bottom + _wall_inst.bbox_top);
          } else {
            y = (y + _wall_inst.bbox_bottom - bbox_top);
          }
        }
        ds_list_add(_collided_wall_list, _wall_inst);
      }
    } else {
      var _parent_obj = object_get_parent(object_index);
      var _condition = (_parent_obj == obj_enemy && _wall_inst.block_enemies) ||
        (
          (_parent_obj == obj_projectile && _wall_inst.block_projectiles) ||
          (_wall_inst.is_hole && object_index == obj_item_key) || // Can't let keys fall into holes
          ((_parent_obj == obj_item || _parent_obj == obj_pickup_obj) && _wall_inst.block_items) ||
          object_index == obj_boss_moldorm
        );

      if (_condition && (floor_level == _wall_inst.floor_level || _wall_inst.floor_level == UPPER_LOWER)) {
        var _counter = 0;

        if (_vx != 0) {
          var _inc = sign(_vx) * 0.25;
          while (!place_meeting(x + _inc, y_base, _wall_inst)) {
            x += _inc;
            _counter++;
            if (_counter > 100) {
              success = false;
              break;
            }
          }
        }
        if (_vy != 0) {
          var _inc = sign(_vy) * 0.25;
          while (!place_meeting(x, y_base + _inc, _wall_inst)) {
            obj_set_y(y_base + _inc);
            _counter++;
            if (_counter > 100) {
              success = false;
              break;
            }
          }
        }
        ds_list_add(_collided_wall_list, _wall_inst);
      }
    }
  }

  ds_list_destroy(_wall_list);

  return success;
}

/// @function check_projectile_collision(_floor_level)
/// @desc Checks a projectile against switches, liftable objects and walls, and triggers whatever it hits.
/// @self Id.Instance
/// @param {Real} _floor_level Floor the check happens on (LOWER, UPPER or UPPER_LOWER)
/// @return {Id.Instance} The instance that was hit, or noone
function check_projectile_collision(_floor_level) {
  var _inst;
  if (!hit_crystal_switch) {
    _inst = obj_collision(x, y_base, obj_crystal_switch, _floor_level);
    if (_inst != noone) {
      if (_inst.visible && !_inst.hit_pause) {
        _inst.hit = true;
        hit_crystal_switch = true;
        return _inst;
      }
    }
  }

  _inst = obj_collision(x, y_base, obj_pickup_obj, _floor_level);
  if (_inst != noone) {
    if (_inst.hidden) {
      _inst.state = PICKUP_OBJ_STATE.IDLE;
    } else if (_inst.destroyed_by_projectile && _inst.state != PICKUP_OBJ_STATE.DESTROYED && _inst.visible) {
      _inst.state = PICKUP_OBJ_STATE.DESTROYED;
      return _inst;
    }
  }

  switch (object_index) {
    case obj_sword_beam: // Put objs here that can light torches and open curtains
    case obj_rod_beam:
    case obj_cane_beam:
      _inst = obj_collision(x, y, obj_torch, _floor_level);
      if (_inst != noone)
        _inst.Lighting = true;

    case obj_arrow:
    case obj_boomerang: // Put objs here that can only open curtain and not light torches
    case obj_hookshot:
      var _curtain_inst = obj_collision(x, y, obj_curtain, _floor_level);
      if (_curtain_inst != noone)
        curtain_reveal(_curtain_inst);
  }

  var _enemy_list = ds_list_create();
  obj_collision_list(_enemy_list, x, y, obj_enemy, _floor_level);

  for (var i = 0; i < ds_list_size(_enemy_list); i++) {
    _inst = _enemy_list[| i];

    if (_inst.state == ENEMY_STATE.ON_FIRE || _inst.energy <= ENEMY_ENERGY_CONSIDERED_DEAD) {
      ds_list_destroy(_enemy_list);
      return noone;
    }

    var _weapon_class = link_get_weapon_class(object_index, Index);
    if (_weapon_class != -1) {
      if (enemy_link_weapon_hit(_weapon_class, Index, _inst, x, y, point_direction(x, y, x + vx, y + vy))) {
        ds_list_destroy(_enemy_list);
        return _inst;
      }
    }
  }
  ds_list_destroy(_enemy_list);

  return noone;
}

/// @function projectile_get_hit_box(_x, _y)
/// @desc Returns the area in which a projectile hits with the "ALttP Hitbox" option.
/// @self Id.Instance
/// @param {Real} _x X position of the projectile
/// @param {Real} _y Y position of the projectile
/// @return {Array<Real>} Left, top, right and bottom edge in room pixels, or undefined if it uses its collision mask
function projectile_get_hit_box(_x, _y) {
  if (object_index == obj_sword_beam) {
    // A wide area at the front of the beam, across its direction
    if (vx == 0) {
      var _top = floor(_y) + (vy < 0 ? -1 : -8);
      return [floor(_x) - 16, _top, floor(_x) + 16, _top + 8];
    }
    var _side = floor(_x) + (vx < 0 ? -1 : -8);
    return [_side, floor(_y) - 16, _side + 8, floor(_y) + 16];
  }

  var _data = global.projectile_hit_boxes[? object_index];
  if (_data == undefined)
    return undefined;

  if (object_index == obj_boss_lanmola_rock) {
    // Its origin is a corner of the sprite, which can be mirrored
    _x += sprite_width / 2;
    _y += sprite_height / 2;
  }

  if (_data.distance != 0) {
    var _dir = point_direction(0, 0, vx, vy);
    _x += lengthdir_x(_data.distance, _dir);
    _y += lengthdir_y(_data.distance, _dir);
  }

  var _left = floor(_x) + _data.x;
  var _upper = floor(_y) + _data.y;
  return [_left, _upper, _left + _data.w, _upper + _data.h];
}

/// @function powder_get_touched_enemy()
/// @desc Returns an enemy that the magic powder touches.
/// @self Id.Instance
/// @return {Id.Instance} The enemy, or noone
function powder_get_touched_enemy() {
  if (!global.alttp_hitbox)
    return instance_place(x, y, obj_enemy);

  // The area of A Link to the Past is not in the middle of the cloud
  var _left = floor(x);
  var _top = floor(y);
  switch (sprite_index) {
    case spr_powder_left:
      _left -= 12;
      _top -= 1;
      break;
    case spr_powder_right:
      _top -= 1;
      break;
    case spr_powder_up:
      _left -= 6;
      _top += 1;
      break;
    case spr_powder_down:
      _left -= 6;
      _top += 9;
      break;
  }

  var _box = [_left, _top, _left + 15, _top + 15];
  with (obj_enemy) {
    if (hit_boxes_touch(_box, enemy_get_hit_box()))
      return id;
  }

  return noone;
}
