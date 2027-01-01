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
/// @desc Sets up the variables of the lighting.
function lighting_init() {
  global.lighting_frame = 0;
  global.lighting_view_x = undefined; // Camera position, or undefined before the first level
  global.lighting_view_y = undefined;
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

/// @function lighting_needs_shader()
/// @desc Checks whether the pixel render shader has to darken anything, which is if any room on screen is dark.
/// @return {Bool} True if it does
function lighting_needs_shader() {
  if (!global.global_lighting)
    return false;

  if (global.level.Rooms[global.current_room_index].Lighting)
    return true;

  return global.transition_room_index != -1 && global.level.Rooms[global.transition_room_index].Lighting;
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
