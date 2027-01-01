/// @function pixel_render_dim(_do_lighting, _do_lighting_lights, _do_palette, _palette_spr, _palette_index, _do_color, _color, [_base_rgb], [_alpha])
/// @desc Starts the pixel render shader like pixel_render, and dims the light of Link's lamp when the
/// caller is on another floor than Link.
/// @self Id.Instance
/// @param {Bool} _do_lighting True to apply the room's lighting
/// @param {Bool} _do_lighting_lights True to add the room's light sources
/// @param {Bool} _do_palette True to swap colors using the palette
/// @param {Asset.GMSprite} _palette_spr Sprite that holds the palettes
/// @param {Real} _palette_index Column of the palette to use
/// @param {Bool} _do_color True to blend towards _base_rgb
/// @param {Constant.Color} _color Color to draw with
/// @param {Array} [_base_rgb] Color to blend with, as [red, green, blue]
/// @param {Real} [_alpha] Opacity, from 0 to 1
function pixel_render_dim(_do_lighting, _do_lighting_lights, _do_palette, _palette_spr, _palette_index, _do_color, _color, _base_rgb = [0.0, 0.0, 0.0], _alpha = 1.0) {
  // Pass-thru function
  // Before rendering obj, Dim Link's lamp render on current obj calling this based on Link's lamp_dim, which is affected by floor level, jumping, and going up/down stairs
  if (floor_level == UPPER) {
    var _link_exists = instance_exists(obj_link); // The light belongs to Link, who does not always exist
    if (_link_exists) {
      lighting_update_link_light(,, [obj_link.lamp_light_r * obj_link.lamp_dim, obj_link.lamp_light_g * obj_link.lamp_dim, obj_link.lamp_light_b * obj_link.lamp_dim]);
    }
    pixel_render(_do_lighting, _do_lighting_lights, _do_palette, _palette_spr, _palette_index, _do_color, _color, _base_rgb, _alpha);
    if (_link_exists)
      lighting_update_link_light(,, [obj_link.lamp_light_r, obj_link.lamp_light_g, obj_link.lamp_light_b]);
  } else {
    pixel_render(_do_lighting, _do_lighting_lights, _do_palette, _palette_spr, _palette_index, _do_color, _color, _base_rgb, _alpha);
  }
}

/// @function pixel_render_tiles_ceiling()
/// @desc Layer script: starts the shader for the ceiling tiles.
/// @self Id.Instance
function pixel_render_tiles_ceiling() {
  if (event_type == ev_draw && event_number == 0 && lighting_needs_shader()) {
    pixel_render(true, false, false, noone, 0, false, 0, [0.15, 0.15, 0.15]);
  }
}

/// @function pixel_render_tiles_simple()
/// @desc Layer script: starts the shader for tiles that door lights should not reach.
/// @self Id.Instance
function pixel_render_tiles_simple() {
  if (event_type == ev_draw && event_number == 0 && lighting_needs_shader()) {
    with (obj_door) {
      if (floor_light == -1)
        continue;
      lighting_update_light_visible(room_index, floor_light, false);
    }

    pixel_render(true, true, false, noone, 0, false, []);

    with (obj_door) {
      if (floor_light == -1)
        continue;
      if (Status == DOOR_STATUS.OPEN || Status == DOOR_STATUS.CLOSED_HALF || Status == DOOR_STATUS.SECRET_OPEN)
        lighting_update_light_visible(room_index, floor_light, true);
    }
  }
}

/// @function pixel_render_tiles_floor_upper()
/// @desc Layer script: starts the shader for the upper floor tiles, without the lights of the lower
/// floor.
/// @self Id.Instance
function pixel_render_tiles_floor_upper() {
  if (event_type == ev_draw && event_number == 0 && lighting_needs_shader()) {
    with (obj_door) {
      if (floor_light == -1)
        continue;
      if (Status == DOOR_STATUS.OPEN || Status == DOOR_STATUS.CLOSED_HALF || Status == DOOR_STATUS.SECRET_OPEN)
        lighting_update_light_visible(room_index, floor_light, true);
    }

    var _link_exists = instance_exists(obj_link);
    if (_link_exists)
      lighting_update_link_light(,, [obj_link.lamp_light_r * obj_link.lamp_dim, obj_link.lamp_light_g * obj_link.lamp_dim, obj_link.lamp_light_b * obj_link.lamp_dim]);

    with (obj_torch) {
      if (floor_level == LOWER && (lit || Lighting)) {
        lighting_update_light_visible(room_index, light_index, false);
      }
    }

    with (obj_projectile) {
      if (light_index == -1)
        continue;
      if (floor_level == LOWER) {
        lighting_update_light_visible(room_index, light_index, false);
      }
    }

    with (obj_effects) {
      if (light_index == -1)
        continue;
      if (floor_level == LOWER) {
        lighting_update_light_visible(room_index, light_index, false);
      }
    }

    pixel_render(true, true, false, noone, 0, false, []);

    if (_link_exists)
      lighting_update_link_light(,, [obj_link.lamp_light_r, obj_link.lamp_light_g, obj_link.lamp_light_b]);

    with (obj_effects) {
      if (light_index == -1)
        continue;
      if (floor_level == LOWER) {
        lighting_update_light_visible(room_index, light_index, true);
      }
    }

    with (obj_projectile) {
      if (light_index == -1)
        continue;
      if (floor_level == LOWER) {
        lighting_update_light_visible(room_index, light_index, true);
      }
    }

    with (obj_torch) {
      if (floor_level == LOWER && (lit || Lighting)) {
        lighting_update_light_visible(room_index, light_index, true);
      }
    }

    with (obj_door) {
      if (floor_light == -1)
        continue;
      lighting_update_light_visible(room_index, floor_light, false);
    }
  }
}

/// @function pixel_render_tiles_floor_lower()
/// @desc Layer script: starts the shader for the lower floor tiles, without the lights of the doors.
/// @self Id.Instance
function pixel_render_tiles_floor_lower() {
  if (event_type == ev_draw && event_number == 0 && lighting_needs_shader()) {
    with (obj_door) {
      if (floor_light == -1)
        continue;
      if (Status == DOOR_STATUS.OPEN || Status == DOOR_STATUS.CLOSED_HALF || Status == DOOR_STATUS.SECRET_OPEN)
        lighting_update_light_visible(room_index, floor_light, true);
    }

    pixel_render(true, true, false, noone, 0, false, []);

    with (obj_door) {
      if (floor_light == -1)
        continue;
      lighting_update_light_visible(room_index, floor_light, false);
    }
  }
}

/// @function pixel_render_tiles_end()
/// @desc Layer script: stops the shader after a tile layer is drawn.
/// @self Id.Instance
function pixel_render_tiles_end() {
  if (event_type == ev_draw && event_number == 0) {
    shader_reset();
  }
}

/// @function pixel_render_normal()
/// @desc Draws the caller with lighting and no other effects.
/// @self Id.Instance
function pixel_render_normal() {
  pixel_render_dim(true, true, false, noone, 0, false, []);

  draw_self();

  shader_reset();
}

/// @function render_draw_mosaic()
/// @desc Draws the screen as growing or shrinking blocks, with Link on top.
/// @self Id.Instance
function render_draw_mosaic() {
  if (global.mosaic_do) {
    if (!surface_exists(mosaic_screen_buffer))
      mosaic_screen_buffer = surface_create(1024, 896);

    surface_set_target(mosaic_screen_buffer);

    draw_clear_alpha(c_black, 0);

    shader_set(shd_mosaic);
    shader_set_uniform_f(u_mosaic_size, mosaic_size);
    shader_set_uniform_f(u_mosaic_brightness, mosaic_warp ? 1.0 - (mosaic_size_index / (mosaic_size_count - 1)) : 1.0);

    gpu_set_blendenable(false);
    draw_surface_part(application_surface, 289, 0, 1023, 896, 0, 0);
    gpu_set_blendenable(true);

    shader_reset();

    with (obj_link) {
      var _x = ((x - obj_camera.X) * 4);
      var _y = ((y - obj_camera.Y) * 4);

      draw_sprite_ext(spr_shadow_large, 0, _x, _y, 4, 4, 0, c_white, 1);

      if (cape)
        break;

      var _image_index = floor(image_index);

      var _tunic_index = max(global.inventory.ItemData[ITEM_CLASS.TUNIC].Index, 0);
      var _sword_sprite;
      if (other.mosaic_type == MOSAIC_TYPE.SHOCK && shock_draw_sword) { // Sword Shock
        _sword_sprite = asset_get_index("spr_sword" + string(global.inventory.ItemData[ITEM_CLASS.SWORD].Index) + "_shock");
        // Sword (draw sword before drawing link only for UP
        if (facing == DIR_UP)
          draw_sprite_ext(_sword_sprite, _image_index, _x, _y - 64, 4, 4, 0, c_white, 1);
        pixel_render(false, false, palette_spr != noone, palette_spr, _tunic_index, image_index > 1, KNOCKBACK_INVERT);
      } else if (global.cursed) {
        pixel_render(false, false, palette_spr != noone, palette_spr, _tunic_index, true, KNOCKBACK_GREYSCALE);
      } else {
        pixel_render(false, false, palette_spr != noone, palette_spr, _tunic_index, false, []);
      }

      var _draw_shield = (global.inventory.ItemData[ITEM_CLASS.SHIELD].Index >= 0 && item_holding == noone);

      var _shield_spr, _shield_x, _shield_y;
      if (_draw_shield) {
        shield_dir = facing;
        _shield_spr = shield_sprite[global.inventory.ItemData[ITEM_CLASS.SHIELD].Index][shield_dir];
        _shield_x = _x + (shield_offset_x[LINK_STATE.STANDING][facing][0] * 4);
        _shield_y = _y + (shield_offset_y[LINK_STATE.STANDING][facing][0] * 4);

        if (shield_dir == DIR_UP && other.mosaic_type == MOSAIC_TYPE.WARP) {
          draw_sprite_ext(_shield_spr, 0, _shield_x, _shield_y, 4, 4, 0, c_white, 1);
        }
      }

      draw_sprite_ext(sprite_index, image_index, _x, _y, 4, 4, 0, c_white, 1);

      if (_draw_shield) {
        if (shield_dir != DIR_UP && other.mosaic_type == MOSAIC_TYPE.WARP) {
          draw_sprite_ext(_shield_spr, 0, _shield_x, _shield_y, 4, 4, 0, c_white, 1);
        }
      }

      if (item_holding != noone) {
        var _pos_x = ((item_holding.x - obj_camera.X) * 4);
        var _pos_y = ((item_holding.y - obj_camera.Y) * 4);
        draw_sprite_ext(item_holding.sprite_index, item_holding.Index, _pos_x, _pos_y, 4, 4, 0, c_white, 1);
      }

      with (obj_poof_no_sound) {
        var _poof_x = ((x - obj_camera.X) * 4);
        var _poof_y = ((y - obj_camera.Y) * 4);
        draw_sprite_ext(sprite_index, image_index, _poof_x, _poof_y, 4, 4, 0, c_white, 1);
      }
      shader_reset();

      if (other.mosaic_type == MOSAIC_TYPE.SHOCK && shock_draw_sword) { // Sword Shock

        switch (facing) {
          case DIR_LEFT:
            draw_sprite_ext(_sword_sprite, _image_index, _x - 32, _y - 20, 4, 4, 90, c_white, 1);
            break;
          case DIR_RIGHT:
            draw_sprite_ext(_sword_sprite, _image_index, _x + 32, _y - 20, 4, -4, 90, c_white, 1);
            break;
          case DIR_DOWN:
            draw_sprite_ext(_sword_sprite, _image_index, _x, _y + 8, 4, -4, 0, c_white, 1);
            break;
        }
      }
    }

    surface_reset_target();

    surface_set_target(application_surface);

    gpu_set_blendenable(false);
    draw_surface(mosaic_screen_buffer, 288, 0);
    gpu_set_blendenable(true);

    surface_reset_target();
  }
}

/// @function render_draw_heat()
/// @desc Draws the heat haze of hot rooms.
/// @self Id.Instance
function render_draw_heat() {
  if (heat_do) {
    if (!surface_exists(mosaic_screen_buffer))
      mosaic_screen_buffer = surface_create(1024, 896);

    surface_set_target(mosaic_screen_buffer);

    draw_clear_alpha(c_black, 0);

    draw_surface_part(application_surface, 289, 0, 1023, 896, 0, 0);

    shader_set(shd_mosaic);
    shader_set_uniform_f(u_mosaic_size, heat_index);
    gpu_set_blendenable(false);
    draw_surface_part(application_surface, 289, 0, 1023, 896, 0, 0);
    gpu_set_blendenable(true);
    shader_reset();

    surface_reset_target();

    surface_set_target(application_surface);

    gpu_set_blendenable(false);
    draw_surface(mosaic_screen_buffer, 288, 0);
    gpu_set_blendenable(true);

    surface_reset_target();
  }
}

/// @function render_draw_fade()
/// @desc Draws the black screen fades.
function render_draw_fade() {
  if (global.room_fade_black_out || global.fade_in || global.fade_out) {
    if (!surface_exists(global.room_fade_surface))
      global.room_fade_surface = surface_create(256, 224);

    draw_set_color(c_black);

    surface_set_target(global.room_fade_surface);

    draw_rectangle(0, 0, 256, 224, false);

    if (!global.room_fade_black_out) {
      gpu_set_blendmode(bm_subtract);

      if (global.fade_radius > 0) {
        var _centre_x = obj_link.x - obj_camera.X - 1;
        var _centre_y = obj_link.y - obj_camera.Y - 8;
        draw_ellipse(_centre_x - global.fade_radius, _centre_y - (global.fade_radius * 0.5), _centre_x + global.fade_radius, _centre_y + (global.fade_radius * 0.5), false);
      }

      gpu_set_blendmode(bm_normal);
    }

    surface_reset_target();

    surface_set_target(application_surface);
    draw_surface_ext(global.room_fade_surface, 288, 0, 4, 4, 0, c_white, 1);
    surface_reset_target();
  }
}

/// @function render_draw_level_fade()
/// @desc Darkens the screen for the fade between levels. Like on the SNES, the brightness changes in visible steps.
/// @self Id.Instance
function render_draw_level_fade() {
  if (global.level_fade == 0)
    exit;

  var _step = ceil(global.level_fade * LEVEL_FADE_STEPS / LEVEL_FADE_FRAMES);

  surface_set_target(application_surface);
  gpu_set_colorwriteenable(true, true, true, false); // The screen has to stay opaque
  lighting_fill_area({ x1: view1_x, y1: view1_y, x2: view1_x + view1_w, y2: view1_y + view1_h }, c_black, _step / LEVEL_FADE_STEPS);
  gpu_set_colorwriteenable(true, true, true, true);
  surface_reset_target();
}

/// @function render_draw_shake()
/// @desc Draws the screen shake.
function render_draw_shake() {
  if (obj_camera.shake_amount != 0) {
    // Hide the 1 pixel border showing from the other rooms surrounding while the camera is shaking
    surface_set_target(application_surface);
    draw_set_color(#000000);
    var _x1 = 288;
    var _y1 = 0;
    var _w = 1024;
    var _h = 896;
    var _x2 = _x1 + _w - 1;
    var _y2 = _y1 + _h - 1;
    draw_rectangle(_x1, _y1, _x2, _y2, true);
    draw_rectangle(_x1 + 1, _y1 + 1, _x2 - 1, _y2 - 1, true);
    draw_rectangle(_x1 + 2, _y1 + 2, _x2 - 2, _y2 - 2, true);
    draw_rectangle(_x1 + 3, _y1 + 3, _x2 - 3, _y2 - 3, true);
    draw_set_color(#FFFFFF);
    surface_reset_target();
  }
}

/// @function render_draw_bonk_shake()
/// @desc Blacks out the strip at the edge of the screen that only shows because it shakes after a dash.
function render_draw_bonk_shake() {
  var _shake_x = obj_camera.bonk_shake_x * 4;
  var _shake_y = obj_camera.bonk_shake_y * 4;
  if (_shake_x == 0 && _shake_y == 0)
    exit;

  var _x1 = 288;
  var _y1 = 0;
  var _x2 = _x1 + (CAM_W * 4);
  var _y2 = _y1 + (CAM_H * 4);

  if (_shake_x > 0)
    _x1 = _x2 - _shake_x;
  else if (_shake_x < 0)
    _x2 = _x1 - _shake_x;
  if (_shake_y > 0)
    _y1 = _y2 - _shake_y;
  else if (_shake_y < 0)
    _y2 = _y1 - _shake_y;

  // Unlike draw_rectangle(), this always fills exactly the pixels between the corners
  surface_set_target(application_surface);
  draw_primitive_begin(pr_trianglestrip);
  draw_vertex_color(_x1, _y1, c_black, 1);
  draw_vertex_color(_x2, _y1, c_black, 1);
  draw_vertex_color(_x1, _y2, c_black, 1);
  draw_vertex_color(_x2, _y2, c_black, 1);
  draw_primitive_end();
  surface_reset_target();
}

/// @function render_draw_debug_stats()
/// @desc Draws the debug statistics.
/// @self Id.Instance
function render_draw_debug_stats() {
  if (DEBUG) {
    if (Stats) {
      draw_set_color(c_dkgray);
      draw_set_alpha(1);
      draw_rectangle(0, 0, 288, 1120, false);

      draw_set_color(c_white);
      draw_set_font(fnt_1);
      draw_set_halign(fa_left);

      var _y = 5;
      draw_text(5, _y, "FPS: " + string(round(fps_real_average)));
      _y += 15;
      draw_text(5, _y, "Paused: " + string(global.paused));
      _y += 15;

      draw_text(10, _y, "Dungeon Index: " + string(global.level.dungeon_template_index));
      _y += 15;
      draw_text(10, _y, "Dungeon Depth: " + string(global.level.Index));
      _y += 15;
      draw_text(10, _y, "DungeonGrid: " + string(obj_camera.dungeon_grid_x) + "," + string(obj_camera.dungeon_grid_y));
      _y += 15;

      draw_text(10, _y, "Room Index: " + string(global.level.map_room_index[obj_camera.dungeon_grid_y][obj_camera.dungeon_grid_x]));
      _y += 15;
      draw_text(10, _y, "Room Template: " + string(global.current_room.Template));
      _y += 15;
      draw_text(10, _y, "Room X: " + string(global.current_room.x));
      _y += 15;
      draw_text(10, _y, "Room Y: " + string(global.current_room.y));
      _y += 15;
      draw_text(10, _y, "Room W: " + string(global.current_room.width));
      _y += 15;
      draw_text(10, _y, "Room H: " + string(global.current_room.height));
      _y += 15;
      draw_text(10, _y, "Rooms Visited: " + string(global.level.rooms_visted));
      _y += 15;
      draw_text(10, _y, "Rooms Visited %: " + string(global.level.rooms_visted_percent));
      _y += 15;

      draw_text(10, _y, "Cam Trans: " + string(obj_camera.room_transition));
      _y += 15;
      draw_text(10, _y, "Cam TransInit: " + string(obj_camera.room_transition_init));
      _y += 15;
      draw_text(10, _y, "Cam X: " + string(obj_camera.X));
      _y += 15;
      draw_text(10, _y, "Cam Y: " + string(obj_camera.Y));
      _y += 15;
      draw_text(10, _y, "Cam End X: " + string(obj_camera.transition_end_x));
      _y += 15;
      draw_text(10, _y, "Cam End Y: " + string(obj_camera.transition_end_y));
      _y += 15;
      draw_text(10, _y, "Cur Room Ind: " + string(global.current_room_index));
      _y += 15;
      draw_text(10, _y, "Trn Room Ind: " + string(global.transition_room_index));
      _y += 15;
      draw_text(10, _y, "Instances: " + string(instance_count));
      _y += 15;
      draw_text(10, _y, "Swordless: " + string(global.swordless));
      _y += 15;
      draw_text(10, _y, "BonusItem: " + string(global.starting_gear));
      _y += 15;

      _y += 15;
      draw_text(10, _y, "Link Health: " + string(LINK_HEALTH));
      _y += 15;
      draw_text(10, _y, "Link State: " + link_get_state_name(obj_link.state));
      _y += 15;
      draw_text(10, _y, "Link X/Y: " + string(obj_link.x) + "," + string(obj_link.y));
      _y += 15;
      draw_text(10, _y, "Link VX: " + string(obj_link.vx));
      _y += 15;
      draw_text(10, _y, "Link VY: " + string(obj_link.vy));
      _y += 15;
      draw_text(10, _y, "Link Invincible: " + string(obj_link.invincible));
      _y += 15;
      draw_text(10, _y, "Link Floor: " + string(obj_link.floor_level));
      _y += 15;
      draw_text(10, _y, "Link Layer: " + string(obj_link.layer));
      _y += 15;
      draw_text(10, _y, "Link Item Holding: " + string(obj_link.item_holding));
      _y += 15;
      draw_text(10, _y, "Link InDoor: " + string(obj_link.in_door));
      _y += 15;
      draw_text(10, _y, "Link InDoor_Full: " + string(obj_link.in_door_full));
      _y += 15;
      draw_text(10, _y, "Link InDoor_Facing: " + string(obj_link.in_door_facing));
      _y += 15;
      draw_text(10, _y, "Link oHouseDoor: " + string(obj_link.in_door_house));
      _y += 15;
      draw_text(10, _y, "Link InDoor_Aligned: " + string(obj_link.in_door_aligned));
      _y += 15;

      draw_text(10, _y, "Link Sword Charge: " + string(obj_link.sword_charge));
      _y += 15;
      draw_text(10, _y, "Link Sword Charge Allowed: " + string(obj_link.sword_charge_allowed));
      _y += 15;
      draw_text(10, _y, "Link Depth: " + string(obj_link.depth));
      _y += 15;
      with (obj_sword) {
        draw_text(10, _y, "Sword Depth: " + string(depth));
        _y += 15;
      }

      _y += 15;

      draw_text(10, _y, "Enemies: " + string(instance_number(obj_enemy)));
      _y += 15;
    }
  }
}
