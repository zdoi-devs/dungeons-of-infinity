// Feather disable GM2064

/// @function lanmola_update()
/// @desc Moves the Lanmola's head along its path and height curve.
/// @self Id.Instance
function lanmola_update() {
  switch (path) {
    case path_lanmola_1:
      vz = path_get_y(path, time) / 45;
      time += 0.0075;
      break;
    case path_lanmola_2:
      vz = path_get_y(path, time) / 85;
      time += 0.0065;
      break;
    case path_lanmola_3:
      vz = path_get_y(path, time) / 40;
      time += 0.015;
      break;
  }

  z += vz;

  if (vz < 0 && z <= 8) {
    instance_destroy(id);

    if (object_index == obj_boss_lanmola) {
      obj_boss_lanmola_c.dirt_splash_inst[section_index] = instance_create_layer(x, y, "ObjsFloor_Upper", obj_boss_lanmola_dirt_splash);
    }

    if (object_index == obj_boss_lanmola_tail) {
      instance_destroy(obj_boss_lanmola_c.dirt_splash_inst[section_index]);
      obj_boss_lanmola_c.alarm[section_index] = lanmola_spawn_delay();
    }
  }
}

/// @function lanmola_update_angle()
/// @desc Turns the head or the tail to where it is moving on the screen.
/// @self Id.Instance
function lanmola_update_angle() {
  // Without any speed, the angle would be 0, so use a small one in the same direction
  var _vy = vy - vz;
  if (_vy == 0)
    _vy = 0.01 * sign(vy);

  angle = point_direction(0, 0, vx, _vy);
  turn_angle = enemy_dir_to_turn_angle(angle);
}

/// @function lanmola_section_destroy(_id)
/// @desc Destroys the last body section of a dying Lanmola.
/// @self Id.Instance
/// @param {Real} _id Which Lanmola
function lanmola_section_destroy(_id) {
  var _list_size = ds_list_size(section_inst_list[_id]);
  var _last_index = _list_size - 1;
  var _section_inst = ds_list_find_value(section_inst_list[_id], _last_index);

  instance_create_layer(_section_inst.x, _section_inst.y, "ObjsHighest", obj_explosion_large, { floor_level: floor_level });
  if (_last_index > 0) {
    ds_list_delete(section_inst_list[_id], _last_index);
    alarm[7 + _id] = section_destroy_delay;
  } else {
    curse_check_task(CURSE_TASKS.KILL);
    global.stats_to_add[STAT.MONSTERS]++;
  }
  instance_destroy(_section_inst);
}

/// @function lanmola_leap_init()
/// @desc Prepares the head for a leap like in A Link to the Past. lanmola_leap_step() moves it.
/// @self Id.Instance
function lanmola_leap_init() {
  leap_state = LANMOLA_LEAP.WIGGLE;
  leap_target = lanmola_random_spot();
  leap_vx = 0;
  leap_vy = 0;
  leap_vz = LANMOLA_LEAP_VZ;
  leap_is_rising = true;
  leap_wiggle_dir = 1; // 1 while it speeds up upwards, -1 downwards
  angle = 0;
  turn_angle = 0;
  z = -1;

  obj_boss_lanmola_c.leap_log[section_index] = [];
}

/// @function lanmola_leap_step()
/// @desc Moves the head through its leap and records where it was, for the sections that follow it. Once it is
/// underground, the head is gone until the next leap.
/// @self Id.Instance
function lanmola_leap_step() {
  var _log = obj_boss_lanmola_c.leap_log[section_index];

  z += leap_vz / ENEMY_SUBPIXELS;

  switch (leap_state) {
    case LANMOLA_LEAP.WIGGLE:
      if (leap_is_rising) {
        leap_vz--;
        leap_is_rising = leap_vz > 0;
      } else if (array_length(_log) mod 2 == 0) {
        leap_vz += 2 * leap_wiggle_dir;
        if (leap_vz == LANMOLA_WIGGLE_VZ * leap_wiggle_dir)
          leap_wiggle_dir = -leap_wiggle_dir;
      }

      var _distance_x = leap_target.x - floor(x);
      var _distance_y = leap_target.y - floor(y_base);
      if (_distance_x >= -1 && _distance_x <= 2 && _distance_y >= -1 && _distance_y <= 2)
        leap_state = LANMOLA_LEAP.DIVE;

      // Also in the frame it arrives, so the last pixels decide which way it dives
      var _speed = enemy_steer(_distance_x, _distance_y, LANMOLA_LEAP_SPEED);
      leap_vx = _speed.vx;
      leap_vy = _speed.vy;
      break;

    case LANMOLA_LEAP.DIVE:
      if (leap_vz >= LANMOLA_DIVE_VZ)
        leap_vz--;
      break;
  }

  // The parent's Step event moves it. It also stops enemies that were hit, so set the speed every frame
  vx = leap_vx / ENEMY_SUBPIXELS;
  vy = leap_vy / ENEMY_SUBPIXELS;
  angle = point_direction(0, 0, leap_vx, leap_vy - leap_vz);
  turn_angle = enemy_get_turn_angle(leap_vx, leap_vy - leap_vz);
  obj_set_y(y_base);

  array_push(_log, { x: floor(x), y_base: floor(y_base), z: floor(z), angle: angle, turn_angle: turn_angle });

  if (leap_state == LANMOLA_LEAP.DIVE && z < 0) {
    instance_create_layer(x, y_base, "ObjsFloor_Upper", obj_boss_lanmola_dirt_splash);
    obj_boss_lanmola_c.alarm[section_index] = LANMOLA_UNDERGROUND_TIME;
    instance_destroy(id);
  }
}

/// @function lanmola_spawn_sections()
/// @desc Creates the body sections and the tail behind the head that calls it. They stay hidden until they
/// come out of the ground.
/// @self Id.Instance
function lanmola_spawn_sections() {
  for (var i = 1; i < LANMOLA_SECTIONS; i++) {
    var _section_obj = (i == LANMOLA_SECTIONS - 1 ? obj_boss_lanmola_tail : obj_boss_lanmola_body);
    var _var_struct = { floor_level: UPPER, item_holding: noone, section_id: 0, room_index: 0 };
    var _inst = instance_create_layer(x, y_base, "Objs_Upper", _section_obj, _var_struct);
    _inst.section_index = section_index;
    _inst.follow_delay = i * LANMOLA_SECTION_DELAY;
    _inst.draw = false;
    _inst.mask_index = spr_empty_mask; // Only the head can be touched

    ds_list_add(obj_boss_lanmola_c.section_inst_list[section_index], _inst);
  }
}

/// @function lanmola_follow_leap()
/// @desc Moves a section to where the head was some time ago. It is gone once it has followed the head
/// underground.
/// @self Id.Instance
function lanmola_follow_leap() {
  var _log = obj_boss_lanmola_c.leap_log[section_index];
  var _log_index = time - follow_delay;
  time++;

  if (_log_index < 0)
    exit;
  if (_log_index >= array_length(_log)) {
    instance_destroy(id);
    exit;
  }

  var _place = _log[_log_index];
  x = _place.x;
  z = _place.z;
  angle = _place.angle;
  turn_angle = _place.turn_angle;
  obj_set_y(_place.y_base);
  draw = z >= 0;
}

/// @function lanmola_draw_turned(_spr)
/// @desc Draws the head or tail with its shadow, using the drawn angles of A Link to the Past instead of
/// rotating the sprite.
/// @self Id.Instance
/// @param {Asset.GMSprite} _spr Sprite with the angles from left to up, then the same in the hit colors
function lanmola_draw_turned(_spr) {
  enemy_draw_shadow(,, LANMOLA_SHADOW_Y);

  // The frames point from left (0) to up (4), and are mirrored for the other angles
  var _step = turn_angle mod 8;
  var _frame = min(_step, 8 - _step);
  if (obj_boss_lanmola_c.hit[section_index])
    _frame += obj_boss_lanmola_c.flash_frame * LANMOLA_TURN_FRAMES;
  var _flip_x = (turn_angle < 4 || turn_angle >= 12) ? -1 : 1;
  var _flip_y = turn_angle < 8 ? -1 : 1;

  pixel_render(true, true, false, noone, 0, false, 0);

  draw_sprite_ext(_spr, _frame, floor(x), floor(y_base) - floor(z), _flip_x, _flip_y, 0, c_white, 1);

  shader_reset();
}
