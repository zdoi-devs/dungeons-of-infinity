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
/// @desc Sets up the variables that both lighting systems need. The holes of the ALttP Lighting option are drawn once,
/// when they are first needed, and then kept as sprites.
function lighting_init() {
  global.lighting_frame = 0;
  global.lighting_view_x = undefined; // Camera position, or undefined before the first level
  global.lighting_view_y = undefined;

  global.lighting_mask = -1;
  global.lighting_circles = array_create(LIGHTING_HOLE_RADIUS_MAX + 1, -1); // Sprites by radius
  global.lighting_cones = []; // Sprites by lamp and direction
}

/// @function lighting_start_frame(_view_x, _view_y)
/// @desc Tells the lighting where the camera is. Call it once per frame, after the camera moved.
/// @param {Real} _view_x Left edge of the camera
/// @param {Real} _view_y Top edge of the camera
function lighting_start_frame(_view_x, _view_y) {
  global.lighting_frame++;
  global.lighting_view_x = _view_x;
  global.lighting_view_y = _view_y;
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

/// @function lighting_needs_shader()
/// @desc Checks whether the pixel render shader has to darken anything. The ALttP Lighting option uses a mask instead.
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

/// @function lighting_draw_mask()
/// @desc Layer script: covers the dark rooms in black for the ALttP Lighting option, except for the holes that the
/// lights make. The mask has one pixel per pixel of the game, so its edges are as coarse as the sprites.
function lighting_draw_mask() {
  if (event_type != ev_draw || event_number != 0 || view_current != 1)
    exit;
  if (!global.alttp_lighting || !lighting_is_dark() || global.lighting_view_x == undefined)
    exit;

  if (!surface_exists(global.lighting_mask))
    global.lighting_mask = surface_create(LIGHTING_VIEW_W, LIGHTING_VIEW_H);

  var _mask_x = floor(global.lighting_view_x) - LIGHTING_VIEW_MARGIN;
  var _mask_y = floor(global.lighting_view_y) - LIGHTING_VIEW_MARGIN;

  surface_set_target(global.lighting_mask);
  draw_clear_alpha(c_black, 0);
  lighting_mask_draw_room(global.level.Rooms[global.current_room_index], _mask_x, _mask_y);
  if (global.transition_room_index != -1)
    lighting_mask_draw_room(global.level.Rooms[global.transition_room_index], _mask_x, _mask_y);
  surface_reset_target();

  draw_surface_ext(global.lighting_mask, _mask_x, _mask_y, 1, 1, 0, c_white, 1);
}

/// @function lighting_mask_draw_room(_room, _mask_x, _mask_y)
/// @desc Draws the darkness of a room to the mask, and cuts out its lights and the one of Link.
/// @param {Struct} _room Room from global.level.Rooms
/// @param {Real} _mask_x Left edge of the mask in the level
/// @param {Real} _mask_y Top edge of the mask in the level
function lighting_mask_draw_room(_room, _mask_x, _mask_y) {
  if (!_room.Lighting)
    exit;

  // The part of the room that is on the mask. Holes must not reach into the room next to it
  var _area = {
    x1: max(_room.x - _mask_x, 0),
    y1: max(_room.y - _mask_y, 0),
    x2: min(_room.x2 + 1 - _mask_x, LIGHTING_VIEW_W),
    y2: min(_room.y2 + 1 - _mask_y, LIGHTING_VIEW_H)
  };
  if (_area.x1 >= _area.x2 || _area.y1 >= _area.y2)
    exit;

  lighting_fill_area(_area.x1, _area.y1, _area.x2, _area.y2, c_black);

  // Makes the mask transparent wherever a sprite is drawn
  gpu_set_blendmode_ext_sepalpha(bm_zero, bm_one, bm_zero, bm_inv_src_alpha);

  var _flicker_size = global.lighting_flicker_sizes[(global.lighting_frame div LIGHTING_FLICKER_TIME) mod 4];
  for (var i = 0; i < MAX_ROOM_LIGHTS; i++) {
    var _array_pos = i * 3;
    if (max(_room.lights_rgb[_array_pos], _room.lights_rgb[_array_pos + 1], _room.lights_rgb[_array_pos + 2]) < LIGHTING_HOLE_MIN_RGB)
      continue;

    var _radius = _room.lights_steady_radius[i] * LIGHTING_HOLE_SCALE;
    if (_room.lights_flicker[i])
      _radius += _flicker_size * max(1, _radius * LIGHTING_FLICKER_AMOUNT);

    lighting_mask_cut(lighting_get_circle(_radius), _room.lights_pos[_array_pos] - _mask_x,
      _room.lights_pos[_array_pos + 1] - _mask_y, _area);
  }

  with (obj_link) {
    if (!lamp_on)
      break;

    var _spr = (state == LINK_STATE.STAR
      ? lighting_get_circle(lamp_strength[3] * LIGHTING_HOLE_SCALE)
      : lighting_get_cone(global.inventory.ItemData[ITEM_CLASS.LAMP].Index, facing));
    lighting_mask_cut(_spr, x - _mask_x, y - 6 - _mask_y, _area);
  }

  gpu_set_blendmode(bm_normal);
}

/// @function lighting_mask_cut(_spr, _x, _y, _area)
/// @desc Draws the part of a hole that is inside an area. The blend mode has to be set before.
/// @param {Asset.GMSprite} _spr Hole, from lighting_get_circle or lighting_get_cone
/// @param {Real} _x X position on the mask
/// @param {Real} _y Y position on the mask
/// @param {Struct} _area Area as { x1, y1, x2, y2 }, without the pixels at x2 and y2
function lighting_mask_cut(_spr, _x, _y, _area) {
  var _left = round(_x) - sprite_get_xoffset(_spr);
  var _top = round(_y) - sprite_get_yoffset(_spr);
  var _x1 = max(_left, _area.x1);
  var _y1 = max(_top, _area.y1);
  var _x2 = min(_left + sprite_get_width(_spr), _area.x2);
  var _y2 = min(_top + sprite_get_height(_spr), _area.y2);

  if (_x1 < _x2 && _y1 < _y2)
    draw_sprite_part(_spr, 0, _x1 - _left, _y1 - _top, _x2 - _x1, _y2 - _y1, _x1, _y1);
}

/// @function lighting_get_circle(_radius)
/// @desc Returns the hole of a round light.
/// @param {Real} _radius Radius in pixels. It gets rounded
/// @return {Asset.GMSprite} The hole
function lighting_get_circle(_radius) {
  _radius = clamp(round(_radius), 1, LIGHTING_HOLE_RADIUS_MAX);

  if (global.lighting_circles[_radius] == -1) {
    var _half_widths = [];
    for (var i = 0; i < _radius * 2; i++) {
      var _distance = i + 0.5 - _radius; // From the center of the circle to that of the row
      array_push(_half_widths, round(sqrt(sqr(_radius) - sqr(_distance))));
    }
    global.lighting_circles[_radius] = lighting_create_hole(_half_widths, _radius, DIR_DOWN);
  }

  return global.lighting_circles[_radius];
}

/// @function lighting_get_cone(_lamp_index, _dir)
/// @desc Returns the hole of Link's lamp: a small circle around him, and a cone with a round end in front of him.
/// @param {Real} _lamp_index Index of the lamp, starting with 0
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
/// @return {Asset.GMSprite} The hole
function lighting_get_cone(_lamp_index, _dir) {
  while (array_length(global.lighting_cones) <= _lamp_index)
    array_push(global.lighting_cones, array_create(DIR_RIGHT + 1, -1));

  if (global.lighting_cones[_lamp_index][_dir] == -1) {
    var _length = LIGHTING_CONE_LENGTH + (_lamp_index * LIGHTING_CONE_LENGTH_UPGRADE);
    var _half_widths = [];
    for (var i = 0; i < LIGHTING_CONE_BACK + _length; i++) {
      var _distance = i + 0.5 - LIGHTING_CONE_BACK; // How far in front of Link this is
      var _half_width = sqrt(max(0, sqr(LIGHTING_CONE_BACK) - sqr(_distance)));
      if (_distance > 0) {
        var _cone_half_width = LIGHTING_CONE_START + (_distance * LIGHTING_CONE_SLOPE);
        var _end_half_width = sqrt(sqr(_length) - sqr(_distance));
        _half_width = max(_half_width, min(_cone_half_width, _end_half_width));
      }
      array_push(_half_widths, round(_half_width));
    }
    global.lighting_cones[_lamp_index][_dir] = lighting_create_hole(_half_widths, LIGHTING_CONE_BACK, _dir);
  }

  return global.lighting_cones[_lamp_index][_dir];
}

/// @function lighting_create_hole(_half_widths, _back, _dir)
/// @desc Draws the shape of a light, without any smoothing, and stores it as a sprite.
/// @param {Array<Real>} _half_widths Half of the width of each row in pixels, from behind the light to its front
/// @param {Real} _back How many of the rows are behind the position of the light
/// @param {Real} _dir Direction macro of the front (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
/// @return {Asset.GMSprite} The sprite
function lighting_create_hole(_half_widths, _back, _dir) {
  var _length = array_length(_half_widths);
  var _side = 0;
  for (var i = 0; i < _length; i++) {
    _side = max(_side, _half_widths[i]);
  }

  var _is_vertical = (_dir == DIR_UP || _dir == DIR_DOWN);
  var _is_reversed = (_dir == DIR_UP || _dir == DIR_LEFT);
  var _w = (_is_vertical ? _side * 2 : _length);
  var _h = (_is_vertical ? _length : _side * 2);
  var _surface = surface_create(_w, _h);

  // This can happen while the mask is drawn, which uses another blend mode
  gpu_push_state();
  gpu_set_blendmode(bm_normal);
  surface_set_target(_surface);
  draw_clear_alpha(c_black, 0);
  for (var i = 0; i < _length; i++) {
    var _pos = (_is_reversed ? _length - 1 - i : i);
    var _start = _side - _half_widths[i];
    var _end = _side + _half_widths[i];
    if (_is_vertical)
      lighting_fill_area(_start, _pos, _end, _pos + 1, c_white);
    else
      lighting_fill_area(_pos, _start, _pos + 1, _end, c_white);
  }
  surface_reset_target();
  gpu_pop_state();

  var _origin = (_is_reversed ? _length - _back : _back);
  var _spr = sprite_create_from_surface(_surface, 0, 0, _w, _h, false, false,
    _is_vertical ? _side : _origin, _is_vertical ? _origin : _side);
  surface_free(_surface);
  return _spr;
}

/// @function lighting_fill_area(_x1, _y1, _x2, _y2, _color)
/// @desc Fills an area. Unlike draw_rectangle(), it always covers exactly the pixels between the corners.
/// @param {Real} _x1 Left edge
/// @param {Real} _y1 Top edge
/// @param {Real} _x2 Right edge
/// @param {Real} _y2 Bottom edge
/// @param {Constant.Color} _color Color to fill it with
function lighting_fill_area(_x1, _y1, _x2, _y2, _color) {
  draw_primitive_begin(pr_trianglestrip);
  draw_vertex_color(_x1, _y1, _color, 1);
  draw_vertex_color(_x2, _y1, _color, 1);
  draw_vertex_color(_x1, _y2, _color, 1);
  draw_vertex_color(_x2, _y2, _color, 1);
  draw_primitive_end();
}
