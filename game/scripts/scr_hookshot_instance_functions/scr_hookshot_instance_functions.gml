// Feather disable GM2064

/// @function hookshot_start_alttp()
/// @desc Places the hook and its handle in front of Link like in A Link to the Past. Call it at the end of the
/// Create event.
/// @self Id.Instance
function hookshot_start_alttp() {
  fly_frames = 0;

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
