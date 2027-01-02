/// @description obj_arcade_zerberk Draw Begin Event

if (state == ARCADE_STATE.UN_USED)
  exit;

surface_set_target(game_surface);

draw_set_color(#101025);
draw_rectangle(0, 0, cam_w, cam_h, false);

var _spr;
for (var _wall_x = 0; _wall_x < 12; _wall_x++) {
  if (wall_status_x[_wall_x] == 0)
    continue;

  var _corner_index_x = _wall_x mod 3;
  var _corner_index_y = _wall_x div 3;

  switch (wall_status_x[_wall_x]) {
    case 1: // Normal walls
      _spr = spr_zerberk_level_wall;
      break;
    case 2: // door
      _spr = spr_zerberk_level_door_h;
      break;
  }

  if (state == ARCADE_STATE.ATTRACT_SCREEN)
    _spr = spr_zerberk_level_wall;

  draw_sprite_stretched(_spr, 0, level_corners_x[_corner_index_x], level_corners_y[_corner_index_y], wall_width[_corner_index_x], 4);
}

for (var _wall_y = 0; _wall_y < 12; _wall_y++) {
  if (wall_status_y[_wall_y] == 0)
    continue;

  var _corner_index_x = _wall_y mod 4;
  var _corner_index_y = _wall_y div 4;

  switch (wall_status_y[_wall_y]) {
    case 1: // Normal walls
      _spr = spr_zerberk_level_wall;
      break;
    case 2: // door
      _spr = spr_zerberk_level_door_v;
      break;
  }

  if (state == ARCADE_STATE.ATTRACT_SCREEN)
    _spr = spr_zerberk_level_wall;

  draw_sprite_stretched(_spr, 0, level_corners_x[_corner_index_x], level_corners_y[_corner_index_y], 4, wall_height[_corner_index_y]);
}

// Redraw corners since doors can overlap
for (var _wall_x = 0; _wall_x < 12; _wall_x++) {
  if (wall_status_x[_wall_x] == 0)
    continue;

  var _corner_index_x = _wall_x mod 3;
  var _corner_index_y = _wall_x div 3;

  draw_sprite(spr_zerberk_level_wall, 0, level_corners_x[_corner_index_x], level_corners_y[_corner_index_y]);
}

for (var _wall_y = 0; _wall_y < 12; _wall_y++) {
  if (wall_status_y[_wall_y] == 0)
    continue;

  var _corner_index_x = _wall_y mod 4;
  var _corner_index_y = _wall_y div 4;

  draw_sprite(spr_zerberk_level_wall, 0, level_corners_x[_corner_index_x], level_corners_y[_corner_index_y]);
}

surface_reset_target();
