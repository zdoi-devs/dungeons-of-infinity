// Feather disable GM2064

/// @function hookshot_start_alttp()
/// @desc Places the hook and its handle in front of Link like in A Link to the Past. Call it at the end of the
/// Create event.
/// @self Id.Instance
function hookshot_start_alttp() {
  // The game shoots it from the side of Link when he faces up or down, and the original from his middle
  x = floor(x);
  obj_set_y(floor(y_base));
  if (round(vx) == 0) {
    x = floor(obj_link.x);
    start_point_x = x;
    start_point_y = floor(obj_link.y) + (vy < 0 ? -16 : -1);
  }
}

/// @function hookshot_update_chain_alttp()
/// @desc Places the links of the chain behind the hook like in A Link to the Past. First the chain gets more links,
/// and then the gaps between them grow.
/// @self Id.Instance
function hookshot_update_chain_alttp() {
  ds_list_clear(chain_x_list);
  ds_list_clear(chain_y_list);
  chains = 0;
  chain_ani_frame = (fly_frames div HOOKSHOT_CHAIN_IMAGE_TIME) mod 2;

  var _links = fly_frames div 2;
  if (_links <= 0)
    exit;

  // In the original, the links are 1 pixel farther apart when Link faces down
  var _gap = (obj_link.facing == DIR_DOWN ? 9 : 8);
  if (_links > HOOKSHOT_CHAIN_LINKS) {
    _gap += _links - (HOOKSHOT_CHAIN_LINKS + 1);
    _links = HOOKSHOT_CHAIN_LINKS;
  }

  var _dir_x = round(lengthdir_x(1, dir));
  var _dir_y = round(lengthdir_y(1, dir));
  for (var i = 1; i <= _links + 1; i++) {
    var _distance = 4 - (_gap * i); // From the back of the hook
    var _chain_x = x + (_dir_x * _distance);
    var _chain_y = y_base + (_dir_y * _distance);

    if (abs(obj_link.x - _chain_x) < HOOKSHOT_CHAIN_HIDE_DISTANCE
      && abs(obj_link.y - 9 - _chain_y) < HOOKSHOT_CHAIN_HIDE_DISTANCE)
      continue;

    ds_list_add(chain_x_list, _chain_x);
    ds_list_add(chain_y_list, _chain_y);
    chains++;
  }
}

/// @function hookshot_find_target()
/// @desc Checks whether the hook touches something that Link can be pulled to: a pot, a bush or a hookshot target.
/// With the "Hookshot Anything" cheat, this is everything that blocks Link.
/// @self Id.Instance
/// @return {Bool} True if it does
function hookshot_find_target() {
  // A target in the next room would pull Link past the door
  if (!point_in_rectangle(x, y_base, global.current_room.x, global.current_room.y,
    global.current_room.x + global.current_room.width - 1, global.current_room.y + global.current_room.height - 1))
    return false;

  // A block that is still sliding could end up inside Link
  with (obj_push_block) {
    if (move_start && !moved)
      return false;
  }

  if (obj_collision(x, y_base, obj_hookshot_target, floor_level) != noone)
    return true;

  var _pickup_objs = [obj_pot, obj_bush];
  for (var i = 0; i < array_length(_pickup_objs); i++) {
    var _inst = obj_collision(x, y_base, _pickup_objs[i], floor_level);
    if (_inst != noone && _inst.visible && !_inst.hidden && _inst.state == PICKUP_OBJ_STATE.IDLE)
      return true;
  }

  return cheat_on("Cheat_Hookshot_Anything") && (wall_collided || hookshot_touches_low_wall());
}

/// @function hookshot_touches_low_wall()
/// @desc Checks whether the tip of the hook is over something that blocks Link, but that the hook would fly over.
/// @self Id.Instance
/// @return {Bool} True if it is
function hookshot_touches_low_wall() {
  var _tip_x = x + lengthdir_x(8, dir);
  var _tip_y = y_base + lengthdir_y(8, dir);
  var _found = false;

  var _walls = ds_list_create();
  obj_collision_rectangle_list(_walls, _tip_x, _tip_y, _tip_x, _tip_y, obj_wall, floor_level);
  for (var i = 0; i < ds_list_size(_walls); i++) {
    var _wall_inst = _walls[| i];
    if (_wall_inst.block_link && !_wall_inst.block_projectiles && !_wall_inst.is_stairs)
      _found = true;
  }
  ds_list_destroy(_walls);

  return _found;
}

/// @function hookshot_get_pull_distance()
/// @desc Finds out how far Link can be pulled towards the hook without ending up inside a wall. Walls on the way
/// don't matter, because he is pulled over them.
/// @self Id.Instance
/// @return {Real} Distance in pixels, or 0 if he can't be pulled
function hookshot_get_pull_distance() {
  var _dir_x = round(lengthdir_x(1, dir));
  var _dir_y = round(lengthdir_y(1, dir));

  // At the farthest, Link's front gets to the tip of the hook
  var _front_x = (_dir_x > 0 ? obj_link.bbox_right : obj_link.bbox_left);
  var _front_y = (_dir_y > 0 ? obj_link.bbox_bottom : obj_link.bbox_top);
  var _distance = ((x - _front_x) * _dir_x) + ((y_base - _front_y) * _dir_y) + 8;

  // The hook flies into a wall for 2 more frames before it notices. Link must not get to the other side
  if (wall_collided)
    _distance -= travel_speed * 2;

  with (obj_link) {
    for (_distance = floor(_distance); _distance > 0; _distance--) {
      if (!link_is_blocked_at(x + (_dir_x * _distance), y + (_dir_y * _distance)))
        return _distance;
    }
  }

  return 0;
}

/// @function hookshot_start_pull()
/// @desc Starts pulling Link to the hook. Nothing that Link did before the shot may go on meanwhile, or he could
/// push a block or dash from a place he is no longer at.
/// @self Id.Instance
/// @return {Bool} False if he is too close
function hookshot_start_pull() {
  if (fly_frames < HOOKSHOT_PULL_MIN_TIME)
    return false;

  pull_distance = hookshot_get_pull_distance();
  if (pull_distance <= 0)
    return false;

  is_pulling = true;
  vx = 0;
  vy = 0;

  with (obj_link) {
    vx = 0;
    vy = 0;
    pushing_wall = false;
    alarm[1] = -1; // Pushing timer
    move_assist = false;
    move_assist_dir = DIR_NONE;
    dash_resume = false;
    in_water = false;
  }

  return true;
}

/// @function hookshot_pull_link()
/// @desc Moves Link and the start of the chain towards the hook.
/// @self Id.Instance
/// @return {Bool} True once he has arrived
function hookshot_pull_link() {
  var _step = min(HOOKSHOT_PULL_SPEED, pull_distance);
  var _step_x = round(lengthdir_x(1, dir)) * _step;
  var _step_y = round(lengthdir_y(1, dir)) * _step;

  pull_distance -= _step;
  pulled_distance += _step;

  start_point_x += _step_x;
  start_point_y += _step_y;
  b_box_edge += _step_x + _step_y; // Only one of them is not 0

  with (obj_link) {
    x += _step_x;
    y += _step_y;
  }

  return pull_distance <= 0;
}

/// @function hookshot_end_pull()
/// @desc Makes sure that Link is not inside a wall when the pull ends. This can only happen if something else ends
/// it early, or if a wall appears. He goes back the way he came until he is free.
/// @self Id.Instance
function hookshot_end_pull() {
  var _dir_x = round(lengthdir_x(1, dir));
  var _dir_y = round(lengthdir_y(1, dir));
  var _pulled_distance = pulled_distance;

  with (obj_link) {
    for (var _distance = 0; _distance <= _pulled_distance; _distance++) {
      var _x = x - (_dir_x * _distance);
      var _y = y - (_dir_y * _distance);
      if (!link_is_blocked_at(_x, _y)) {
        x = _x;
        y = _y;
        break;
      }
    }
  }
}
