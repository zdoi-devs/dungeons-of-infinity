/// @function pixel_render_init()
/// @desc Looks up the uniforms of the pixel render shader.
function pixel_render_init() {
  lighting_init();

  // Lighting

  global.u_lighting_status = shader_get_uniform(shd_pixel_render, "Lighting_Status"); // x=main, y = lights
  global.u_lighting_room_status = shader_get_uniform(shd_pixel_render, "Lighting_RoomStatus");
  global.u_lighting_room_boundary[0] = shader_get_uniform(shd_pixel_render, "Lighting_RoomBoundary0");
  global.u_lighting_room_boundary[1] = shader_get_uniform(shd_pixel_render, "Lighting_RoomBoundary1");
  global.u_lighting_room_rgb[0] = shader_get_uniform(shd_pixel_render, "Lighting_RoomRGB0");
  global.u_lighting_room_rgb[1] = shader_get_uniform(shd_pixel_render, "Lighting_RoomRGB1");

  global.u_lighting_light_array_pos[0] = shader_get_uniform(shd_pixel_render, "Lighting_LightArray_Pos0"); // X, y, radius
  global.u_lighting_light_array_pos[1] = shader_get_uniform(shd_pixel_render, "Lighting_LightArray_Pos1"); // X, y, radius
  global.u_lighting_light_array_rgb[0] = shader_get_uniform(shd_pixel_render, "Lighting_LightArray_RGB0");
  global.u_lighting_light_array_rgb[1] = shader_get_uniform(shd_pixel_render, "Lighting_LightArray_RGB1");

  global.u_lighting_link_pos = shader_get_uniform(shd_pixel_render, "Lighting_Link_Pos");
  global.u_lighting_link_rgb = shader_get_uniform(shd_pixel_render, "Lighting_Link_RGB");

  global.u_lighting_light_count[0] = shader_get_uniform(shd_pixel_render, "Lighting_LightCount0");
  global.u_lighting_light_count[1] = shader_get_uniform(shd_pixel_render, "Lighting_LightCount1");
  global.u_lighting_ambient[0] = shader_get_uniform(shd_pixel_render, "Lighting_Ambient0");
  global.u_lighting_ambient[1] = shader_get_uniform(shd_pixel_render, "Lighting_Ambient1");

  global.link_light_pos = array_create(3);
  global.link_light_rgb = array_create(3);

  global.u_alpha = shader_get_uniform(shd_pixel_render, "Alpha");

  // Palette
  global.u_palette_status = shader_get_uniform(shd_pixel_render, "PaletteStatus");
  global.u_palette_pixel_size = shader_get_uniform(shd_pixel_render, "u_pixelSize");
  global.u_palette_uvs = shader_get_uniform(shd_pixel_render, "u_Uvs");
  global.u_palette_index = shader_get_uniform(shd_pixel_render, "u_paletteId");
  global.u_palette_texture = shader_get_sampler_index(shd_pixel_render, "u_palTexture");

  global.u_color_status = shader_get_uniform(shd_pixel_render, "Color_Status");
  global.u_color = shader_get_uniform(shd_pixel_render, "Color_Index");
  global.u_color_tint = shader_get_uniform(shd_pixel_render, "Color_Tint");
  global.u_timer = shader_get_uniform(shd_pixel_render, "uni_timer");

  global.u_alpha_status = shader_get_uniform(shd_pixel_render, "Alpha_Status");
  global.u_alpha_val = shader_get_uniform(shd_pixel_render, "Alpha_Val");
}

/// @function pixel_render(_do_lighting, _do_lighting_lights, _do_palette, _palette_spr, _palette_index, _do_color, _color, [_base_rgb], [_alpha])
/// @desc Starts the shader that draws almost everything in the game: lighting, palette swaps and color
/// tints. Call shader_reset() after drawing.
/// @param {Bool} _do_lighting True to apply the room's lighting
/// @param {Bool} _do_lighting_lights True to add the room's light sources
/// @param {Bool} _do_palette True to swap colors using the palette
/// @param {Asset.GMSprite} _palette_spr Sprite that holds the palettes
/// @param {Real} _palette_index Column of the palette to use
/// @param {Bool} _do_color True to blend towards _base_rgb
/// @param {Constant.Color} _color Color to draw with
/// @param {Array} [_base_rgb] Color to blend with, as [red, green, blue]
/// @param {Real} [_alpha] Opacity, from 0 to 1
function pixel_render(_do_lighting, _do_lighting_lights, _do_palette, _palette_spr, _palette_index, _do_color, _color, _base_rgb = [0.0, 0.0, 0.0], _alpha = 1.0) {
  shader_set(shd_pixel_render);

  shader_set_uniform_f(global.u_alpha, _alpha);

  // Lighting
  var _is_lit = _do_lighting && lighting_needs_shader();
  shader_set_uniform_i(global.u_lighting_status, _is_lit, _do_lighting_lights);
  if (_is_lit)
    pixel_render_set_lighting(_do_lighting_lights, _base_rgb);

  // Palette

  // To do, looks like a lot of this can be pre-calculated

  shader_set_uniform_i(global.u_palette_status, _do_palette);
  if (_do_palette) {
    var _texture = sprite_get_texture(_palette_spr, 0),
      _u_vs = sprite_get_uvs(_palette_spr, 0);

    texture_set_stage(global.u_palette_texture, _texture);

    var _texel_w = texture_get_texel_width(_texture),
      _texel_h = texture_get_texel_height(_texture),
      _texel_wx = _texel_w * 0.5,
      _texel_hy = _texel_h * 0.5;

    shader_set_uniform_f(global.u_palette_pixel_size, _texel_w, _texel_h);
    shader_set_uniform_f(global.u_palette_uvs, _u_vs[0] + _texel_wx, _u_vs[1] + _texel_hy, _u_vs[2], _u_vs[3]);
    shader_set_uniform_f(global.u_palette_index, _palette_index);
  }

  // Color
  shader_set_uniform_i(global.u_color_status, _do_color);
  if (_do_color)
    shader_set_uniform_f(global.u_color_tint, _color[0], _color[1], _color[2], 1.0);
}

/// @function pixel_render_set_lighting(_do_lights, _base_rgb)
/// @desc Passes the light around Link, and the dark rooms on screen with their lights, to the pixel render shader.
/// @param {Bool} _do_lights True to add the light sources
/// @param {Array} _base_rgb Brightness without any light, as [red, green, blue]
function pixel_render_set_lighting(_do_lights, _base_rgb) {
  var _room0 = global.level.Rooms[global.current_room_index];
  var _room1 = (global.transition_room_index != -1 ? global.level.Rooms[global.transition_room_index] : undefined);
  var _is_room0_dark = _room0.Lighting;
  var _is_room1_dark = (_room1 != undefined && _room1.Lighting);

  shader_set_uniform_i(global.u_lighting_room_status, _is_room0_dark, _is_room1_dark);

  if (_do_lights) {
    shader_set_uniform_f(global.u_lighting_link_pos, global.link_light_pos[0], global.link_light_pos[1], global.link_light_pos[2]);
    shader_set_uniform_f(global.u_lighting_link_rgb, global.link_light_rgb[0], global.link_light_rgb[1], global.link_light_rgb[2]);
  }

  if (_is_room0_dark)
    pixel_render_set_room(0, _room0, _do_lights, _base_rgb);
  if (_is_room1_dark)
    pixel_render_set_room(1, _room1, _do_lights, _base_rgb);
}

/// @function pixel_render_set_room(_slot, _room, _do_lights, _base_rgb)
/// @desc Passes a dark room and its lights to the pixel render shader.
/// @param {Real} _slot 0 for the current room, 1 for the one that scrolls in
/// @param {Struct} _room Room from global.level.Rooms
/// @param {Bool} _do_lights True to add the light sources
/// @param {Array} _base_rgb Brightness without any light, as [red, green, blue]
function pixel_render_set_room(_slot, _room, _do_lights, _base_rgb) {
  shader_set_uniform_f(global.u_lighting_room_boundary[_slot], _room.x, _room.y, _room.x2, _room.y2);
  shader_set_uniform_f(global.u_lighting_room_rgb[_slot], _base_rgb[0], _base_rgb[1], _base_rgb[2], 1.0);

  if (!_do_lights)
    exit;

  if (_room.lights_changed || _room.lights_shader_frame != global.lighting_frame)
    lighting_collect_shader_lights(_room);

  var _ambient = _room.lights_shader_ambient;
  shader_set_uniform_i(global.u_lighting_light_count[_slot], _room.lights_shader_count);
  shader_set_uniform_f(global.u_lighting_ambient[_slot], _ambient[0], _ambient[1], _ambient[2]);
  if (_room.lights_shader_count > 0) {
    shader_set_uniform_f_array(global.u_lighting_light_array_pos[_slot], _room.lights_shader_pos);
    shader_set_uniform_f_array(global.u_lighting_light_array_rgb[_slot], _room.lights_shader_rgb);
  }
}

/// @function mosaic(_mosaic_type)
/// @desc Starts a mosaic transition and pauses the game.
/// @param {Enum.MOSAIC_TYPE} _mosaic_type Transition to play
function mosaic(_mosaic_type) {
  global.mosaic_do = true;
  global.paused = true;
  obj_render.mosaic_type = _mosaic_type;
  obj_render.mosaic_size_index = 0;

  switch (_mosaic_type) {
    case MOSAIC_TYPE.WARP:
      obj_render.mosaic_speed = 0.125;
      obj_render.mosaic_warp = true;

      break;

    case MOSAIC_TYPE.SHOCK:
      obj_render.mosaic_speed = 0.65;

      break;
  }
}
