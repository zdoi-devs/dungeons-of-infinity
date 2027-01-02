// Retro Palette Swapper, a third-party asset: only the layout follows our style.

#macro rps_type_standard 0
#macro rps_type_html5_sprite 1
#macro rps_type_html5_surface 2

/// @function pal_swap_init_system(_shader, _html5_sprite_shader, _html5_surface_shader)
/// @desc Prepares the palette system. Call it once when the game starts.
/// @param {Asset.GMShader} _shader Palette shader
/// @param {Asset.GMShader} _html5_sprite_shader Shader for sprites in HTML5 games, or noone
/// @param {Asset.GMShader} _html5_surface_shader Shader for surfaces in HTML5 games, or noone
function pal_swap_init_system(_shader, _html5_sprite_shader, _html5_surface_shader) {
  // Initiates the palette system.  Call once at the beginning of your game somewhere.
  // IMPORTANT: if you plan on using this for HTML5, you need to specify your two HTML5
  // Versions of the shader.
  var _swapper = {
    shader: noone,
    html5: false,
    html5_sprite: noone,
    html5_surface: noone,
    texel_size: [0],
    uvs: [0],
    index: [0],
    texture: [0],
    layer_priority: 0,
    layer_temp_priority: 0,
    layer_map: 0,

    cleanup: function() {
      ds_priority_destroy(layer_priority);
      ds_priority_destroy(layer_temp_priority);
      ds_map_destroy(layer_map);
    }
  };

  _swapper.html5 = os_browser != browser_not_a_browser;

  if (!_swapper.html5) {
    // Init non-html5 mode
    _swapper.shader = _shader;
    _swapper.texel_size[rps_type_standard] = shader_get_uniform(_shader, "u_pixelSize");
    _swapper.uvs[rps_type_standard] = shader_get_uniform(_shader, "u_Uvs");
    _swapper.index[rps_type_standard] = shader_get_uniform(_shader, "u_paletteId");
    _swapper.texture[rps_type_standard] = shader_get_sampler_index(_shader, "u_palTexture");
  } else {
    if (_html5_sprite_shader == undefined || _html5_surface_shader == undefined) {
      show_message("Must provide pal_swap_init_system() with 2 additional arguments for HTML5 Compatible Sprite and Surface Shaders");
      game_end();
    }
    _swapper.html5_sprite = _html5_sprite_shader;
    _swapper.html5_surface = _html5_surface_shader;

    _swapper.texel_size[rps_type_html5_sprite] = shader_get_uniform(_html5_sprite_shader, "u_pixelSize");
    _swapper.uvs[rps_type_html5_sprite] = shader_get_uniform(_html5_sprite_shader, "u_Uvs");
    _swapper.index[rps_type_html5_sprite] = shader_get_uniform(_html5_sprite_shader, "u_paletteId");
    _swapper.texture[rps_type_html5_sprite] = shader_get_sampler_index(_html5_sprite_shader, "u_palTexture");

    _swapper.texel_size[rps_type_html5_surface] = shader_get_uniform(_html5_surface_shader, "u_pixelSize");
    _swapper.uvs[rps_type_html5_surface] = shader_get_uniform(_html5_surface_shader, "u_Uvs");
    _swapper.index[rps_type_html5_surface] = shader_get_uniform(_html5_surface_shader, "u_paletteId");
    _swapper.texture[rps_type_html5_surface] = shader_get_sampler_index(_html5_surface_shader, "u_palTexture");
  }

  _swapper.layer_priority = ds_priority_create();
  _swapper.layer_temp_priority = ds_priority_create();
  _swapper.layer_map = ds_map_create();

  global.retro_pal_swapper = _swapper;
}

/// @function pal_swap_set(_pal_sprite, _pal_index, _is_surface)
/// @desc Draws everything that follows with another palette.
/// @param {Asset.GMSprite,Id.Surface} _pal_sprite Sprite or surface that holds the palettes
/// @param {Real} _pal_index Column of the palette to use
/// @param {Bool} _is_surface True when the palettes are on a surface
function pal_swap_set(_pal_sprite, _pal_index, _is_surface) {
  var _swapper = global.retro_pal_swapper;
  if (_pal_index == 0)
    exit;

  var _mode = rps_type_standard;

  if (!_is_surface) {
    // Using a sprite based palette
    if (_swapper.html5) {
      shader_set(_swapper.html5_sprite);
      _mode = rps_type_html5_sprite;
    } else {
      shader_set(_swapper.shader);
    }

    var _tex = sprite_get_texture(_pal_sprite, 0),
      _u_vs = sprite_get_uvs(_pal_sprite, 0);

    texture_set_stage(_swapper.texture[_mode], _tex);

    var _texel_x = texture_get_texel_width(_tex),
      _texel_y = texture_get_texel_height(_tex),
      _texel_hx = _texel_x * 0.5,
      _texel_hy = _texel_y * 0.5;

    shader_set_uniform_f(_swapper.texel_size[_mode], _texel_x, _texel_y);
    shader_set_uniform_f(_swapper.uvs[_mode], _u_vs[0] + _texel_hx, _u_vs[1] + _texel_hy, _u_vs[2], _u_vs[3]);
    shader_set_uniform_f(_swapper.index[_mode], _pal_index);
  } else {
    // Using a surface based palette
    if (_swapper.html5) {
      shader_set(_swapper.html5_surface);
      _mode = rps_type_html5_surface;
    } else {
      shader_set(_swapper.shader);
    }

    var _tex = surface_get_texture(_pal_sprite);

    texture_set_stage(_swapper.texture[_mode], _tex);

    var _texel_x = texture_get_texel_width(_tex),
      _texel_y = texture_get_texel_height(_tex),
      _texel_hx = _texel_x * 0.5,
      _texel_hy = _texel_y * 0.5;
    shader_set_uniform_f(_swapper.texel_size[_mode], _texel_x, _texel_y);
    shader_set_uniform_f(_swapper.uvs[_mode], _texel_hx, _texel_hy, 1.0 + _texel_hx, 1.0 + _texel_hy);
    shader_set_uniform_f(_swapper.index[_mode], _pal_index);
  }
}

/// @function pal_swap_reset()
/// @desc Stops drawing with another palette.
function pal_swap_reset() {
  // Resets the shader
  if (shader_current() != -1)
    shader_reset();
}

/// @function pal_swap_layer_init()
/// @desc Clears the layers that are set up for palette swapping. Call it once before setting up layers.
function pal_swap_layer_init() {
  // Should be called once before setting up any layers to pal swap.
  ds_map_clear(global.retro_pal_swapper.layer_map);
  ds_priority_clear(global.retro_pal_swapper.layer_priority);
  ds_priority_clear(global.retro_pal_swapper.layer_temp_priority);
}

/// @function pal_swap_set_layer(_pal_sprite, _pal_index, _layer_index, _pal_is_surface)
/// @desc Picks the palette of a layer that was enabled with pal_swap_enable_layer().
/// @param {Asset.GMSprite,Id.Surface} _pal_sprite Sprite or surface that holds the palettes
/// @param {Real} _pal_index Column of the palette to use
/// @param {Id.Layer} _layer_index Layer to change
/// @param {Bool} _pal_is_surface True when the palettes are on a surface
function pal_swap_set_layer(_pal_sprite, _pal_index, _layer_index, _pal_is_surface) {
  var _data = ds_map_find_value(global.retro_pal_swapper.layer_map, _layer_index);
  if (_data == undefined)
    return; // Swapping not enabled on this layer

  global.retro_pal_swapper.layer_map[? _layer_index] = { sprite: _pal_sprite, index: _pal_index, is_surf: _pal_is_surface };
}

/// @function pal_swap_enable_layer(_layer_index)
/// @desc Turns on palette swapping for a layer. Call it once, and not in a Step or Draw event.
/// @param {Id.Layer} _layer_index Layer to change
function pal_swap_enable_layer(_layer_index) {
  if (!layer_exists(_layer_index))
    return;

  var _data = { sprite: undefined, index: undefined, is_surf: undefined };

  layer_script_begin(_layer_index, function() {
    if (event_type == ev_draw) {
      var _id = ds_priority_delete_min(global.retro_pal_swapper.layer_priority);
      var _data = global.retro_pal_swapper.layer_map[? _id];
      if (_data == "<undefined>")
        return;

      pal_swap_set(_data.sprite, _data.index, _data.is_surf);
      ds_priority_add(global.retro_pal_swapper.layer_temp_priority, _id, layer_get_depth(_id));
    }
  });
  layer_script_end(_layer_index, function() {
    if (event_type == ev_draw) {
      pal_swap_reset();
      if (ds_priority_empty(global.retro_pal_swapper.layer_priority)) {
        ds_priority_copy(global.retro_pal_swapper.layer_priority, global.retro_pal_swapper.layer_temp_priority);
        ds_priority_clear(global.retro_pal_swapper.layer_temp_priority);
      }
    }
  });

  global.retro_pal_swapper.layer_map[? _layer_index] = _data;
  ds_priority_add(global.retro_pal_swapper.layer_priority, _layer_index, layer_get_depth(_layer_index));
}
