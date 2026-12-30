/// @function pixel_render_init()
/// @desc Looks up the uniforms of the pixel render shader.
function pixel_render_init() {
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
  shader_set_uniform_i(global.u_lighting_status, global.global_lighting && _do_lighting, _do_lighting_lights);

  shader_set_uniform_f(global.u_lighting_link_pos, global.link_light_pos[0], global.link_light_pos[1], global.link_light_pos[2]);
  shader_set_uniform_f(global.u_lighting_link_rgb, global.link_light_rgb[0], global.link_light_rgb[1], global.link_light_rgb[2]);

  var _room0 = global.level.Rooms[global.current_room_index];

  shader_set_uniform_f(global.u_lighting_room_boundary[0], _room0.x, _room0.y, _room0.x2, _room0.y2);
  shader_set_uniform_f(global.u_lighting_room_rgb[0], _base_rgb[0], _base_rgb[1], _base_rgb[2], 1.0);

  shader_set_uniform_f_array(global.u_lighting_light_array_pos[0], _room0.lights_pos);
  shader_set_uniform_f_array(global.u_lighting_light_array_rgb[0], _room0.lights_rgb);

  var _do_room1_lights = false;
  if (global.transition_room_index != -1) {
    _do_room1_lights = global.level.Rooms[global.transition_room_index].Lighting;
  }

  shader_set_uniform_i(global.u_lighting_room_status, _room0.Lighting, _do_room1_lights);

  if (_do_room1_lights) {
    var _room1 = global.level.Rooms[global.transition_room_index];
    shader_set_uniform_f(global.u_lighting_room_boundary[1], _room1.x, _room1.y, _room1.x2, _room1.y2);
    shader_set_uniform_f(global.u_lighting_room_rgb[1], _base_rgb[0], _base_rgb[1], _base_rgb[2], 1.0);

    shader_set_uniform_f_array(global.u_lighting_light_array_pos[1], _room1.lights_pos);
    shader_set_uniform_f_array(global.u_lighting_light_array_rgb[1], _room1.lights_rgb);
  }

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
