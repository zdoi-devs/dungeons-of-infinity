/// @function lighting_update_link_light([_pos], [_radius], [_rgb])
/// @desc Updates the light around Link. Any part left at -1 stays the same.
/// @param {Array} [_pos] Position as [x, y]
/// @param {Real} [_radius] Radius of the light
/// @param {Array} [_rgb] Light color, as [red, green, blue]
function lighting_update_link_light(_pos = -1, _radius = -1, _rgb = -1) {
  if (_pos != -1) {
    global.link_light_pos[0] = _pos[0];
    global.link_light_pos[1] = _pos[1];
  }

  if (_radius != -1) {
    global.link_light_pos[2] = _radius;
  }

  if (_rgb != -1) {
    global.link_light_rgb[0] = _rgb[0];
    global.link_light_rgb[1] = _rgb[1];
    global.link_light_rgb[2] = _rgb[2];
  }
}

/// @function lighting_init()
/// @desc Sets up the variables that both lighting systems need.
function lighting_init() {
  global.lighting_frame = 0;
  global.lighting_view_x = undefined; // Camera position, or undefined before the first level
  global.lighting_view_y = undefined;

  // ALttP Lighting option
  global.lighting_room = undefined; // Room that the darkness below belongs to
  global.lighting_room_frames = 0; // How long it has been the current one
  global.lighting_has_neighbor_glow = false; // True once a torch in an adjacent room made it brighter
  global.lighting_torch_level = 0; // Index in global.lighting_torch_darkness
  global.lighting_darkness = 0; // From 0 to LIGHTING_DARKNESS_MAX
  global.lighting_is_changing = false; // True while the darkness has not reached its level yet
  global.lighting_is_freezing = false; // True while the game waits for the darkness to change
  global.lighting_freeze_link_state = undefined; // State of Link when that started
  global.lighting_fade = 0; // Fade between rooms, from 0 (visible) to the number below (black)
  global.lighting_fade_frames = 1; // Length of each of the two fades, half as long as the scrolling of other rooms
  global.lighting_cones = array_create(DIR_RIGHT + 1, -1); // Sprites by direction, made when they are first needed
}

/// @function lighting_start_frame(_view_x, _view_y)
/// @desc Tells the lighting where the camera is. Call it once per frame, after the camera moved.
/// @param {Real} _view_x Left edge of the camera
/// @param {Real} _view_y Top edge of the camera
function lighting_start_frame(_view_x, _view_y) {
  global.lighting_frame++;
  global.lighting_view_x = _view_x;
  global.lighting_view_y = _view_y;
  lighting_update_darkness();
}

/// @function lighting_is_dark()
/// @desc Checks whether any room on screen is dark.
/// @return {Bool} True if one is
function lighting_is_dark() {
  if (!global.global_lighting)
    return false;

  if (global.level.Rooms[global.current_room_index].Lighting)
    return true;

  return global.transition_room_index != -1 && global.level.Rooms[global.transition_room_index].Lighting;
}

/// @function lighting_fades_between_rooms()
/// @desc Checks whether Link is on his way from or to a dark room with the ALttP Lighting option. The screen then fades
/// to black and back instead of scrolling.
/// @return {Bool} True if he is
function lighting_fades_between_rooms() {
  return global.alttp_lighting && global.transition_room_index != -1 && lighting_is_dark();
}

/// @function lighting_needs_shader()
/// @desc Checks whether the pixel render shader has to darken anything. The ALttP Lighting option does not use it.
/// @return {Bool} True if it does
function lighting_needs_shader() {
  return !global.alttp_lighting && lighting_is_dark();
}

/// @function lighting_collect_shader_lights(_room)
/// @desc Lists the lights of a room that the shader has to calculate for every pixel. Lights that are turned off are
/// left out. Those too far away only add the same minimum everywhere, so they are summed up instead.
/// @param {Struct} _room Room from global.level.Rooms
function lighting_collect_shader_lights(_room) {
  var _pos = [];
  var _rgb = [];
  var _ambient = [0, 0, 0];
  var _knows_view = (global.lighting_view_x != undefined);
  var _x1 = 0;
  var _y1 = 0;
  if (_knows_view) {
    _x1 = global.lighting_view_x - LIGHTING_VIEW_MARGIN;
    _y1 = global.lighting_view_y - LIGHTING_VIEW_MARGIN;
  }

  for (var i = 0; i < MAX_ROOM_LIGHTS * 3; i += 3) {
    var _r = _room.lights_rgb[i];
    var _g = _room.lights_rgb[i + 1];
    var _b = _room.lights_rgb[i + 2];
    if (_r == 0 && _g == 0 && _b == 0)
      continue;

    var _x = _room.lights_pos[i];
    var _y = _room.lights_pos[i + 1];
    var _radius = _room.lights_pos[i + 2];
    var _is_far = (_radius <= 0);
    if (_knows_view && !_is_far) {
      var _distance_x = max(_x1 - _x, 0, _x - _x1 - LIGHTING_VIEW_W);
      var _distance_y = max(_y1 - _y, 0, _y - _y1 - LIGHTING_VIEW_H);
      _is_far = (point_distance(0, 0, _distance_x, _distance_y) >= _radius * LIGHTING_REACH);
    }

    if (_is_far) {
      _ambient[0] += _r * LIGHTING_MIN_INTENSITY;
      _ambient[1] += _g * LIGHTING_MIN_INTENSITY;
      _ambient[2] += _b * LIGHTING_MIN_INTENSITY;
    } else {
      array_push(_pos, _x, _y, _radius);
      array_push(_rgb, _r, _g, _b);
    }
  }

  _room.lights_shader_pos = _pos;
  _room.lights_shader_rgb = _rgb;
  _room.lights_shader_count = array_length(_pos) div 3;
  _room.lights_shader_ambient = _ambient;
  _room.lights_shader_frame = global.lighting_frame;
  _room.lights_changed = false;
}

/// @function lighting_update_darkness()
/// @desc Counts the lit torches in Link's room, and moves the darkness of the ALttP Lighting option towards the level
/// for that many, which freezes the game like in the original. Each one adds to the minimum of the room. Also
/// moves the fade to black between rooms.
function lighting_update_darkness() {
  var _room = global.level.Rooms[global.current_room_index];
  if (global.lighting_room != _room) {
    global.lighting_room = _room;
    global.lighting_room_frames = 0;
    global.lighting_has_neighbor_glow = false;
    lighting_clear_far_torches(_room);
  }
  global.lighting_room_frames++;

  lighting_update_torches(_room);

  var _lit_torches = 0;
  if (!_room.is_always_lit) {
    with (obj_torch) {
      if (room_index == global.current_room_index && (lit || Lighting))
        _lit_torches++;
    }
  }

  var _min_torches = _room.min_lit_torches;
  if (instance_exists(obj_link) && obj_link.star_active)
    _min_torches = max(_min_torches, LIGHTING_STAR_TORCHES);

  // This stays until Link leaves the room
  if (!global.lighting_has_neighbor_glow)
    global.lighting_has_neighbor_glow = lighting_gets_neighbor_glow(_room);
  if (global.lighting_has_neighbor_glow)
    _min_torches += LIGHTING_NEIGHBOR_TORCHES;

  // Every torch makes a difference, even in a room that is already brighter without one
  var _max_level = array_length(global.lighting_torch_darkness) - 1;
  global.lighting_torch_level = min(_min_torches + _lit_torches, _max_level);
  var _target = (_room.Lighting ? global.lighting_torch_darkness[global.lighting_torch_level] : 0);

  // The torches of a new room can be inactive in its first frame, so do not trust that count alone
  if (global.lighting_room_frames <= 2)
    global.lighting_darkness = _target;
  else if (global.lighting_is_changing)
    global.lighting_darkness += sign(_target - global.lighting_darkness);

  // The first step is one frame after the torch, like in the original. The game so freezes for one frame per step
  global.lighting_is_changing = (global.lighting_darkness != _target);
  lighting_update_freeze();

  var _fade_step = (lighting_fades_between_rooms() ? 1 : -1);
  global.lighting_fade = clamp(global.lighting_fade + _fade_step, 0, global.lighting_fade_frames);
}

/// @function lighting_gets_neighbor_glow(_room)
/// @desc Checks whether a lit torch in an adjacent room makes a dark room brighter, which takes the better lamp. Rooms
/// that always have the same brightness are left out.
/// @param {Struct} _room Room from global.level.Rooms
/// @return {Bool} True if one does
function lighting_gets_neighbor_glow(_room) {
  if (!global.alttp_lighting || !_room.Lighting || _room.is_always_lit)
    return false;

  if (global.inventory.ItemData[ITEM_CLASS.LAMP].Index < LIGHTING_NEIGHBOR_LAMP)
    return false;

  for (var i = 0; i < array_length(global.level.Rooms); i++) {
    var _other_room = global.level.Rooms[i];
    var _has_lit_torch = (array_length(_other_room.burning_torches) > 0 || _other_room.lasting_torch_count > 0);
    if (_has_lit_torch && lighting_get_room_distance(_room, _other_room) == 1)
      return true;
  }

  return false;
}

/// @function lighting_get_room_distance(_room1, _room2)
/// @desc Returns how many cells of the grid two rooms are apart. Rooms can be larger than one cell, so this is between
/// the closest ones.
/// @param {Struct} _room1 Room from global.level.Rooms
/// @param {Struct} _room2 Room from global.level.Rooms
/// @return {Real} Horizontal and vertical distance added up: 1 if they are next to each other, 2 if only diagonally
function lighting_get_room_distance(_room1, _room2) {
  var _distance_x = max(_room2.GridX - (_room1.GridX + _room1.GridW - 1),
    _room1.GridX - (_room2.GridX + _room2.GridW - 1), 0);
  var _distance_y = max(_room2.GridY - (_room1.GridY + _room1.GridH - 1),
    _room1.GridY - (_room2.GridY + _room2.GridH - 1), 0);
  return _distance_x + _distance_y;
}

/// @function lighting_set_min_brightness(_room)
/// @desc Sets how bright a new room always is with the ALttP Lighting option. Only the arcade of the village and some
/// rooms of the dwarven village have a minimum.
/// @param {Struct} _room Room from global.level.Rooms
function lighting_set_min_brightness(_room) {
  if (global.level.Index == DUNGEON_LEVEL.VILLAGE && _room.template_name == "Arcade")
    _room.min_lit_torches = LIGHTING_ARCADE_TORCHES;

  if (global.level.Index != DUNGEON_LEVEL.MINES)
    exit;

  for (var i = 0; i < array_length(global.lighting_mines_rooms); i++) {
    var _entry = global.lighting_mines_rooms[i];
    if (_entry.grid_x == _room.GridX && _entry.grid_y == _room.GridY) {
      _room.min_lit_torches = _entry.torches;
      _room.is_always_lit = _entry.is_always_lit;
      exit;
    }
  }
}

/// @function lighting_update_torches(_room)
/// @desc Counts down the time of every burning torch in Link's room, and puts out those that have none left. If that
/// happens to several at once, they go out one after another in the order they were lit.
/// @param {Struct} _room Room from global.level.Rooms
function lighting_update_torches(_room) {
  if (!global.alttp_lighting || global.paused)
    exit;

  var _expired_index = -1;
  for (var i = 0; i < array_length(_room.burning_torches); i++) {
    _room.burning_torches[i].frames--;
    if (_expired_index == -1 && _room.burning_torches[i].frames <= 0)
      _expired_index = i;
  }

  if (_expired_index == -1)
    exit;

  var _inst = _room.burning_torches[_expired_index].inst;
  array_delete(_room.burning_torches, _expired_index, 1);
  if (instance_exists(_inst)) {
    with (_inst)
      lighting_set_torch(false);
  }
}

/// @function lighting_clear_far_torches(_room)
/// @desc Forgets the burning torches of every room that is too far away from a room. They are inactive there, so they
/// go out once Link comes back.
/// @param {Struct} _room Room from global.level.Rooms that Link is in
function lighting_clear_far_torches(_room) {
  for (var i = 0; i < array_length(global.level.Rooms); i++) {
    var _other_room = global.level.Rooms[i];
    if (array_length(_other_room.burning_torches) == 0)
      continue;

    if (lighting_get_room_distance(_room, _other_room) > LIGHTING_TORCH_MAX_DISTANCE)
      _other_room.burning_torches = [];
  }
}

/// @function lighting_update_freeze()
/// @desc Pauses the game while the darkness of the ALttP Lighting option changes, and lets it go on afterwards. Does
/// nothing if something else has already paused it.
function lighting_update_freeze() {
  if (global.alttp_lighting && global.global_lighting && global.lighting_is_changing) {
    if (!global.lighting_is_freezing && !global.paused) {
      global.lighting_is_freezing = true;
      global.lighting_freeze_link_state = obj_link.state;
    }

    if (global.lighting_is_freezing)
      global.paused = true;
  } else if (global.lighting_is_freezing) {
    global.lighting_is_freezing = false;

    // If Link's state is another one now, a dialogue or something similar has started and still needs the pause
    if (obj_link.state == global.lighting_freeze_link_state && !instance_exists(obj_dialogue_box))
      global.paused = false;
  }
}

/// @function lighting_is_fading()
/// @desc Checks whether the screen fades to black or back because Link moves from or to a dark room.
/// @return {Bool} True if it does
function lighting_is_fading() {
  return lighting_fades_between_rooms() || (global.alttp_lighting && global.lighting_fade > 0);
}

/// @function lighting_draw_darkness()
/// @desc Layer script: darkens the room for the ALttP Lighting option, and fades to black and back
/// when Link walks from or to a dark room.
function lighting_draw_darkness() {
  if (event_type != ev_draw || event_number != 0 || view_current != 1)
    exit;
  if (!global.alttp_lighting || !global.global_lighting || global.lighting_view_x == undefined)
    exit;

  var _view_x = floor(global.lighting_view_x) - LIGHTING_VIEW_MARGIN;
  var _view_y = floor(global.lighting_view_y) - LIGHTING_VIEW_MARGIN;
  var _view = { x1: _view_x, y1: _view_y, x2: _view_x + LIGHTING_VIEW_W, y2: _view_y + LIGHTING_VIEW_H };

  if (global.lighting_fade == global.lighting_fade_frames) {
    lighting_fill_area(_view, c_black);
    exit;
  }

  if (global.lighting_darkness > 0)
    lighting_draw_room_darkness(lighting_get_room_area(global.level.Rooms[global.current_room_index], _view));

  if (global.lighting_fade > 0)
    lighting_fill_area(_view, c_black, global.lighting_fade / global.lighting_fade_frames);
}

/// @function lighting_draw_room_darkness(_area)
/// @desc Subtracts the darkness from everything drawn so far, like the SNES does, so that dark colors turn black before
/// bright ones do. Link's lamp only shines in rooms as dark as without any lit torch.
/// @param {Struct} _area Area from lighting_get_room_area
function lighting_draw_room_darkness(_area) {
  var _has_cone = (global.lighting_torch_level == 0 && global.inventory.ItemData[ITEM_CLASS.LAMP].Index != -1 &&
    instance_exists(obj_link));
  var _cone = (_has_cone ? lighting_get_cone_position() : undefined);
  var _cone_spr = (_has_cone ? lighting_get_cone(_cone.dir) : -1);
  var _color = lighting_get_darkness_color(global.lighting_darkness);

  gpu_push_state();

  // Inverting the colors, adding to them and inverting them back is the same as subtracting. The normal blend mode for
  // subtracting multiplies instead. The opacity of the screen stays as it is.
  gpu_set_blendmode_ext_sepalpha(bm_inv_dest_colour, bm_zero, bm_zero, bm_one);
  lighting_fill_area(_area, c_white);

  gpu_set_blendmode_ext_sepalpha(bm_one, bm_one, bm_zero, bm_one);
  if (_has_cone) {
    // The part of the cone inside the room, and the four areas around it
    var _x1 = clamp(_cone.x, _area.x1, _area.x2);
    var _y1 = clamp(_cone.y, _area.y1, _area.y2);
    var _x2 = clamp(_cone.x + LIGHTING_CONE_SIZE, _area.x1, _area.x2);
    var _y2 = clamp(_cone.y + LIGHTING_CONE_SIZE, _area.y1, _area.y2);
    // Blending with the color keeps the corners of the picture as dark as the room, which takes a moment to turn black
    // after the last torch went out
    if (_x1 < _x2 && _y1 < _y2)
      draw_sprite_part_ext(_cone_spr, 0, _x1 - _cone.x, _y1 - _cone.y, _x2 - _x1, _y2 - _y1, _x1, _y1, 1, 1, _color, 1);

    lighting_fill_area({ x1: _area.x1, y1: _area.y1, x2: _area.x2, y2: _y1 }, _color);
    lighting_fill_area({ x1: _area.x1, y1: _y2, x2: _area.x2, y2: _area.y2 }, _color);
    lighting_fill_area({ x1: _area.x1, y1: _y1, x2: _x1, y2: _y2 }, _color);
    lighting_fill_area({ x1: _x2, y1: _y1, x2: _area.x2, y2: _y2 }, _color);
  } else {
    lighting_fill_area(_area, _color);
  }

  gpu_set_blendmode_ext_sepalpha(bm_inv_dest_colour, bm_zero, bm_zero, bm_one);
  lighting_fill_area(_area, c_white);

  gpu_pop_state();
}

/// @function lighting_get_room_area(_room, _view)
/// @desc Returns the part of a room that is on screen.
/// @param {Struct} _room Room from global.level.Rooms
/// @param {Struct} _view Area of the screen as { x1, y1, x2, y2 }
/// @return {Struct} Area as { x1, y1, x2, y2 }, without the pixels at x2 and y2
function lighting_get_room_area(_room, _view) {
  return {
    x1: clamp(_room.x, _view.x1, _view.x2),
    y1: clamp(_room.y, _view.y1, _view.y2),
    x2: clamp(_room.x2 + 1, _view.x1, _view.x2),
    y2: clamp(_room.y2 + 1, _view.y1, _view.y2)
  };
}

/// @function lighting_get_cone_position()
/// @desc Returns where the cone of Link's lamp is. Like in A Link to the Past, it stops at the edge of the screen, and
/// points along the doorway while Link is in one.
/// @return {Struct} Direction macro and upper left corner as { dir, x, y }
function lighting_get_cone_position() {
  var _dir = obj_link.facing;
  var _link_x = round(obj_link.x);
  var _link_y = round(obj_link.y);
  var _view_x = round(global.lighting_view_x);
  var _view_y = round(global.lighting_view_y);

  if (obj_link.in_door_passage != 0) {
    var _is_facing_vertical = (_dir == DIR_UP || _dir == DIR_DOWN);
    if (obj_link.passage_orientation == TOP_BOTTOM && !_is_facing_vertical)
      _dir = (_link_y - _view_y < CAM_H / 2 ? DIR_UP : DIR_DOWN);
    else if (obj_link.passage_orientation == LEFT_RIGHT && _is_facing_vertical)
      _dir = (_link_x - _view_x < CAM_W / 2 ? DIR_LEFT : DIR_RIGHT);
  }

  // Offsets and limits of the original, moved from the corner of Link's sprite to his feet
  var _x = _link_x - 47;
  var _y = _link_y - 55;
  switch (_dir) {
    case DIR_UP:
      _y = clamp(_link_y - 81, _view_y + 16, _view_y + 144);
      break;
    case DIR_DOWN:
      _y = min(_link_y - 27, _view_y + 144);
      break;
    case DIR_LEFT:
      _x = clamp(_link_x - 72, _view_x + 2, _view_x + 162);
      break;
    case DIR_RIGHT:
      _x = clamp(_link_x - 22, _view_x, _view_x + 160);
      break;
  }

  return { dir: _dir, x: _x, y: _y };
}

/// @function lighting_get_cone(_dir)
/// @desc Returns the cone of Link's lamp as a picture of its darkness. It is drawn once per direction and then kept.
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
/// @return {Asset.GMSprite} The cone
function lighting_get_cone(_dir) {
  if (global.lighting_cones[_dir] != -1)
    return global.lighting_cones[_dir];

  var _surface = surface_create(LIGHTING_CONE_SIZE, LIGHTING_CONE_SIZE);
  surface_set_target(_surface);
  draw_clear_alpha(lighting_get_darkness_color(LIGHTING_DARKNESS_MAX), 1);
  lighting_draw_cone_shape(_dir, 0, 10, 26, lighting_get_darkness_color(LIGHTING_CONE_EDGE_DARKNESS));
  lighting_draw_cone_shape(_dir, 16, 2, 10, lighting_get_darkness_color(0));
  surface_reset_target();

  global.lighting_cones[_dir] = sprite_create_from_surface(_surface, 0, 0, LIGHTING_CONE_SIZE, LIGHTING_CONE_SIZE,
    false, false, 0, 0);
  surface_free(_surface);
  return global.lighting_cones[_dir];
}

/// @function lighting_draw_cone_shape(_dir, _margin, _near_half_width, _far_half_width, _color)
/// @desc Draws one of the two shapes that make up the cone, row by row and without any smoothing.
/// @param {Real} _dir Direction macro that the cone points to
/// @param {Real} _margin Empty pixels on each side of the shape
/// @param {Real} _near_half_width Half of the width of the first row, next to Link
/// @param {Real} _far_half_width Half of the width of the last row
/// @param {Constant.Color} _color Color to draw with
function lighting_draw_cone_shape(_dir, _margin, _near_half_width, _far_half_width, _color) {
  var _center = LIGHTING_CONE_SIZE / 2;
  var _length = LIGHTING_CONE_SIZE - (_margin * 2);

  for (var i = 0; i < _length; i++) {
    var _half_width = min(_length / 2, _near_half_width + lighting_get_cone_growth(i),
      _far_half_width + lighting_get_cone_growth(_length - 1 - i));
    var _start = _center - _half_width;
    var _end = _center + _half_width;
    var _row = _margin + i;
    if (_dir == DIR_UP || _dir == DIR_LEFT)
      _row = LIGHTING_CONE_SIZE - 1 - _row;

    if (_dir == DIR_UP || _dir == DIR_DOWN)
      lighting_fill_area({ x1: _start, y1: _row, x2: _end, y2: _row + 1 }, _color);
    else
      lighting_fill_area({ x1: _row, y1: _start, x2: _row + 1, y2: _end }, _color);
  }
}

/// @function lighting_get_cone_growth(_row)
/// @desc Returns how much wider each side of the cone is than at its end: 2 pixels more per row at first, which rounds
/// the corners, and then 1 pixel more every 2 rows.
/// @param {Real} _row Rows away from the end
/// @return {Real} Pixels
function lighting_get_cone_growth(_row) {
  return _row < 8 ? _row * 2 : 11 + (_row div 2);
}

/// @function lighting_get_darkness_color(_darkness)
/// @desc Returns the color to subtract for a darkness.
/// @param {Real} _darkness Darkness, from 0 to LIGHTING_DARKNESS_MAX
/// @return {Constant.Color} Shade of gray
function lighting_get_darkness_color(_darkness) {
  var _value = round(_darkness * 255 / LIGHTING_DARKNESS_MAX);
  return make_color_rgb(_value, _value, _value);
}

/// @function lighting_fill_area(_area, _color, [_alpha])
/// @desc Fills an area. Unlike draw_rectangle(), it always covers exactly the pixels between the corners.
/// @param {Struct} _area Area as { x1, y1, x2, y2 }, without the pixels at x2 and y2
/// @param {Constant.Color} _color Color to fill it with
/// @param {Real} [_alpha] Opacity, from 0 to 1
function lighting_fill_area(_area, _color, _alpha = 1) {
  draw_primitive_begin(pr_trianglestrip);
  draw_vertex_color(_area.x1, _area.y1, _color, _alpha);
  draw_vertex_color(_area.x2, _area.y1, _color, _alpha);
  draw_vertex_color(_area.x1, _area.y2, _color, _alpha);
  draw_vertex_color(_area.x2, _area.y2, _color, _alpha);
  draw_primitive_end();
}
