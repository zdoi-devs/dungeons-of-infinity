// Feather disable GM2064

/// @function enemy_pixel_render([_pal], [_pal_spr], [_pal_index], [_do_lighting], [_alpha])
/// @desc Starts the shader for drawing the enemy, with the colors of its state (hurt, frozen, stone...).
/// @self Id.Instance
/// @param {Bool} [_pal] True to use a palette
/// @param {Asset.GMSprite} [_pal_spr] Sprite that holds the palettes
/// @param {Real} [_pal_index] Column of the palette to use
/// @param {Bool} [_do_lighting] True to apply the room's lighting
/// @param {Real} [_alpha] Opacity, from 0 to 1
function enemy_pixel_render(_pal = false, _pal_spr = noone, _pal_index = 0, _do_lighting = true, _alpha = 1) {
  switch (state) {
    default:
      pixel_render_dim(_do_lighting, _do_lighting, _pal, _pal_spr, _pal_index, false, 0,, _alpha);
      break;
    case ENEMY_STATE.KNOCK_BACK:
      pixel_render_dim(_do_lighting, _do_lighting, _pal, _pal_spr, _pal_index, true, global.knock_back_colors[knock_back_color_frame],, _alpha);
      break;
    case ENEMY_STATE.FROZEN:
      pixel_render_dim(_do_lighting, _do_lighting, _pal, _pal_spr, _pal_index, true, [0.0, 0.6, 1.0],, _alpha);
      break;
    case ENEMY_STATE.ON_FIRE:
      pixel_render_dim(_do_lighting, _do_lighting, _pal, _pal_spr, _pal_index, true, [0.55, 0.0, 0.0],, _alpha);
      break;

    case ENEMY_STATE.STONE:
      pixel_render_dim(_do_lighting, _do_lighting, _pal, _pal_spr, _pal_index, true, KNOCKBACK_GREYSCALE,, _alpha);
      break;
  }
}

/// @function enemy_update_sprite(_state)
/// @desc Picks the enemy's sprite for a state and direction.
/// @self Id.Instance
/// @param {Enum.ENEMY_STATE} _state State to show
function enemy_update_sprite(_state) {
  switch (_state) {
    case ENEMY_STATE.IDLE:
      enemy_sprite_idle();
      break;

    case ENEMY_STATE.WAKE:
      enemy_sprite_wake();
      break;

    case ENEMY_STATE.STANDING:

      enemy_sprite_stand();
      break;

    case ENEMY_STATE.WALKING:

      enemy_sprite_walk();

      break;

    case ENEMY_STATE.RUNNING:
      enemy_sprite_run();
      break;

    case ENEMY_STATE.JUMPING:

      enemy_sprite_jump();
      break;

    case ENEMY_STATE.SHOOTING:

      enemy_sprite_shoot();

      break;

    case ENEMY_STATE.SLEEP:
      switch (object_index) {
        case obj_enemy_delavant:
          sprite_index = spr_enemy_delavant_wake;
          break;

        case obj_enemy_eyegore:
          sprite_index = spr_enemy_eyegore_stand;
          break;

        case obj_enemy_geldman:
          sprite_index = spr_enemy_geldman_sleep;
          break;

        case obj_enemy_leever:
          sprite_index = spr_enemy_leever_sleep;
          break;
      }
      break;

    case ENEMY_STATE.SHOCK:

      switch (object_index) {
        case obj_enemy_bari:
          sprite_index = spr_enemy_bari_shock;
          break;

        case obj_enemy_buzz_blob:
          sprite_index = spr_enemy_buzz_blob_shock;
          break;
      }
      break;

    case ENEMY_STATE.STONE:
      switch (object_index) {
        case obj_enemy_bari:
          sprite_index = spr_enemy_bari_walking;
          break;

        case obj_enemy_buzz_blob:
          sprite_index = spr_enemy_buzz_blob;
          break;
      }
      break;
  }
}

/// @function enemy_sprite_idle()
/// @desc Picks the sprite of an idle enemy.
/// @self Id.Instance
function enemy_sprite_idle() {
  switch (object_index) {
    case obj_enemy_eyegore:
      sprite_index = spr_enemy_eyegore_stand;
      break;

    case obj_enemy_geldman:
      sprite_index = spr_empty_mask;
      break;

    case obj_enemy_kyameron_emitter:
      sprite_index = spr_empty_mask;
      break;

    case obj_enemy_leever:
      sprite_index = spr_empty_mask;
      break;

    case obj_enemy_zol:
      sprite_index = spr_enemy_zol_wake;
      break;
  }
}

/// @function enemy_sprite_wake()
/// @desc Picks the sprite of an enemy that is waking up.
/// @self Id.Instance
function enemy_sprite_wake() {
  switch (object_index) {
    case obj_enemy_delavant:
      sprite_index = spr_enemy_delavant_wake;
      break;

    case obj_enemy_kyameron_emitter:
      sprite_index = spr_enemy_kyameron_emitter;
      break;

    case obj_enemy_eyegore:
      sprite_index = spr_enemy_eyegore_stand;
      break;

    case obj_enemy_geldman:
      sprite_index = spr_enemy_geldman_wake;
      break;

    case obj_enemy_leever:
      sprite_index = spr_enemy_leever_wake;
      break;

    case obj_enemy_wizzrobe:
      switch (dir) {
        case DIR_LEFT:
          sprite_index = (Type == 0 ? spr_enemy_wizzrobe_left : spr_enemy_wizzrobe2_left);
          break;
        case DIR_RIGHT:
          sprite_index = (Type == 0 ? spr_enemy_wizzrobe_right : spr_enemy_wizzrobe2_right);
          break;
        case DIR_UP:
          sprite_index = (Type == 0 ? spr_enemy_wizzrobe_up : spr_enemy_wizzrobe2_up);
          break;
        case DIR_DOWN:
          sprite_index = (Type == 0 ? spr_enemy_wizzrobe_down : spr_enemy_wizzrobe2_down);
          break;
      }
      break;
  }
}

/// @function enemy_sprite_stand()
/// @desc Picks the sprite of a standing enemy.
/// @self Id.Instance
function enemy_sprite_stand() {
  switch (object_index) {
    case obj_enemy_buzz:
      sprite_set_by_dir(dir, spr_enemy_buzz_left, spr_enemy_buzz_right, spr_enemy_buzz_up, spr_enemy_buzz_down);
      break;

    case obj_enemy_buzz_blob:
      sprite_index = spr_enemy_buzz_blob;
      break;

    case obj_enemy_goriya:
      sprite_index = spr_enemy_goriya_stand;
      switch (dir) {
        case DIR_LEFT:
          image_index = 2;
          break;
        case DIR_RIGHT:
          image_index = 3;
          break;
        case DIR_UP:
          image_index = 1;
          break;
        case DIR_DOWN:
          image_index = 0;
          break;
      }
      break;

    case obj_enemy_hinox:
      sprite_set_by_dir(dir, spr_enemy_hinox_walk_left, spr_enemy_hinox_walk_right, spr_enemy_hinox_walk_up, spr_enemy_hinox_walk_down);
      break;

    case obj_enemy_hover:
      sprite_index = spr_enemy_hover_standing;
      break;

    case obj_enemy_keese:
      sprite_index = asset_get_index("spr_enemy_" + keese_get_sprite_str() + "_standing");
      break;

    case obj_enemy_kodongo:
      sprite_set_by_dir(dir, spr_enemy_kodongo_walk_left, spr_enemy_kodongo_walk_right, spr_enemy_kodongo_walk_up, spr_enemy_kodongo_walk_down);
      break;

    case obj_enemy_octorok:
      sprite_set_by_dir(dir, sprite_left, sprite_right, sprite_up, sprite_down);
      break;

    case obj_enemy_pikit:
      sprite_index = spr_enemy_pikit;
      break;

    case obj_enemy_rat:
      sprite_set_by_dir(dir, spr_enemy_rat_stand_left, spr_enemy_rat_stand_right, spr_enemy_rat_stand_up, spr_enemy_rat_stand_down);
      break;

    case obj_enemy_skeleton:
      sprite_index = spr_enemy_skeleton_body_standing;
      image_index = dir - 1;
      break;

    case obj_enemy_soldier_simple:
      sprite_set_by_dir(dir, spr_enemy_soldier_simple_left, spr_enemy_soldier_simple_right, spr_enemy_soldier_simple_up, spr_enemy_soldier_simple_down);
      break;

    case obj_enemy_soldier_mace:
      sprite_set_by_dir(dir, spr_enemy_soldier_slasher_left, spr_enemy_soldier_slasher_right, spr_enemy_soldier_slasher_up, spr_enemy_soldier_slasher_down);
      break;

    case obj_enemy_tektite:
      sprite_index = spr_enemy_tektite_standing;
      break;

    case obj_enemy_zazak:
      sprite_set_by_dir(dir, spr_enemy_zazak_left, spr_enemy_zazak_right, spr_enemy_zazak_up, spr_enemy_zazak_down);
      break;
  }
}

/// @function enemy_sprite_walk()
/// @desc Picks the sprite of a walking enemy.
/// @self Id.Instance
function enemy_sprite_walk() {
  switch (object_index) {
    case obj_enemy_bari:
      sprite_index = spr_enemy_bari_walking;
      break;

    case obj_boss_moldorm:
      sprite_index = spr_boss_moldorm_head;
      break;

    case obj_enemy_buzz:
      sprite_set_by_dir(dir, spr_enemy_buzz_left, spr_enemy_buzz_right, spr_enemy_buzz_up, spr_enemy_buzz_down);
      break;

    case obj_enemy_buzz_blob:
      sprite_index = spr_enemy_buzz_blob;
      break;

    case obj_enemy_eyegore:
      sprite_set_by_dir(dir, spr_enemy_eyegore_walk_left, spr_enemy_eyegore_walk_right, spr_enemy_eyegore_walk_up, spr_enemy_eyegore_walk_down);
      break;

    case obj_enemy_geldman:
      sprite_index = spr_enemy_geldman_walk;
      break;

    case obj_enemy_gibdo:
      sprite_set_by_dir(dir, spr_enemy_gibdo_left, spr_enemy_gibdo_right, spr_enemy_gibdo_up, spr_enemy_gibdo_down);
      break;

    case obj_enemy_goriya:
      sprite_set_by_dir(dir, spr_enemy_goriya_left, spr_enemy_goriya_right, spr_enemy_goriya_up, spr_enemy_goriya_down);
      break;

    case obj_enemy_helmasaur:
      sprite_set_by_dir(dir, spr_enemy_helmasaur_left, spr_enemy_helmasaur_right, spr_enemy_helmasaur_up, spr_enemy_helmasaur_down);
      break;

    case obj_enemy_hinox:
      sprite_set_by_dir(dir, spr_enemy_hinox_walk_left, spr_enemy_hinox_walk_right, spr_enemy_hinox_walk_up, spr_enemy_hinox_walk_down);
      break;

    case obj_enemy_hover:
      sprite_index = spr_enemy_hover_walking;
      break;

    case obj_enemy_keese:
      sprite_index = asset_get_index("spr_enemy_" + keese_get_sprite_str() + "_flying");
      break;

    case obj_enemy_kodongo:
      sprite_set_by_dir(dir, spr_enemy_kodongo_walk_left, spr_enemy_kodongo_walk_right, spr_enemy_kodongo_walk_up, spr_enemy_kodongo_walk_down);
      break;

    case obj_enemy_leever:
      sprite_index = spr_enemy_leever_walking;
      break;

    case obj_enemy_moldorm:
      sprite_index = spr_enemy_moldorm_head;
      break;

    case obj_enemy_octorok:
      sprite_set_by_dir(dir, sprite_left, sprite_right, sprite_up, sprite_down);
      break;

    case obj_enemy_rat:
      sprite_set_by_dir(dir, spr_enemy_rat_walk_left, spr_enemy_rat_walk_right, spr_enemy_rat_walk_up, spr_enemy_rat_walk_down);
      break;

    case obj_enemy_rope:
      switch (dir) {
        case DIR_LEFT:
          sprite_index = global.level.Index == DUNGEON_LEVEL.CATACOMBS ? spr_enemy_rope2_left : spr_enemy_rope_left;
          break;
        case DIR_RIGHT:
          sprite_index = global.level.Index == DUNGEON_LEVEL.CATACOMBS ? spr_enemy_rope2_right : spr_enemy_rope_right;
          break;
        case DIR_UP:
          sprite_index = global.level.Index == DUNGEON_LEVEL.CATACOMBS ? spr_enemy_rope2_up : spr_enemy_rope_up;
          break;
        case DIR_DOWN:
          sprite_index = global.level.Index == DUNGEON_LEVEL.CATACOMBS ? spr_enemy_rope2_down : spr_enemy_rope_down;
          break;
      }
      break;

    case obj_enemy_skeleton:
      switch (dir) {
        case DIR_LEFT:
          sprite_index = spr_enemy_skeleton_body_walking_left;
          break;
        case DIR_RIGHT:
          sprite_index = spr_enemy_skeleton_body_walking_right;
          break;
        case DIR_UP:
        case DIR_DOWN:
          sprite_index = spr_enemy_skeleton_body_walking_up_down;
          break;
      }
      break;

    case obj_enemy_snap_dragon:
      sprite_set_by_dir(dir, spr_enemy_snap_dragon_up, spr_enemy_snap_dragon_down, spr_enemy_snap_dragon_up, spr_enemy_snap_dragon_down);
      break;

    case obj_enemy_soldier_simple:
      sprite_set_by_dir(dir, spr_enemy_soldier_simple_left, spr_enemy_soldier_simple_right, spr_enemy_soldier_simple_up, spr_enemy_soldier_simple_down);
      break;

    case obj_enemy_soldier_advanced:
      sprite_set_by_dir(dir, spr_enemy_soldier_advanced_left, spr_enemy_soldier_advanced_right, spr_enemy_soldier_advanced_up, spr_enemy_soldier_advanced_down);
      break;

    case obj_enemy_soldier_mace:
      sprite_set_by_dir(dir, spr_enemy_soldier_slasher_left, spr_enemy_soldier_slasher_right, spr_enemy_soldier_slasher_up, spr_enemy_soldier_slasher_down);
      break;

    case obj_enemy_zazak:
      sprite_set_by_dir(dir, spr_enemy_zazak_left, spr_enemy_zazak_right, spr_enemy_zazak_up, spr_enemy_zazak_down);
      break;

    case obj_enemy_zirro:
      sprite_set_by_dir(dir_face_link(), spr_enemy_zirro_left, spr_enemy_zirro_right, spr_enemy_zirro_up, spr_enemy_zirro_down);
      break;

    case obj_enemy_zol:
      sprite_index = spr_enemy_zol;
      break;
  }
}

/// @function enemy_sprite_run()
/// @desc Picks the sprite of a running enemy.
/// @self Id.Instance
function enemy_sprite_run() {
  switch (object_index) {
    case obj_enemy_hinox:
      sprite_set_by_dir(dir, spr_enemy_hinox_walk_left, spr_enemy_hinox_walk_right, spr_enemy_hinox_walk_up, spr_enemy_hinox_walk_down);
      break;

    case obj_enemy_rope:
      switch (dir) {
        case DIR_LEFT:
          sprite_index = global.level.Index == DUNGEON_LEVEL.CATACOMBS ? spr_enemy_rope2_left : spr_enemy_rope_left;
          break;
        case DIR_RIGHT:
          sprite_index = global.level.Index == DUNGEON_LEVEL.CATACOMBS ? spr_enemy_rope2_right : spr_enemy_rope_right;
          break;
        case DIR_UP:
          sprite_index = global.level.Index == DUNGEON_LEVEL.CATACOMBS ? spr_enemy_rope2_up : spr_enemy_rope_up;
          break;
        case DIR_DOWN:
          sprite_index = global.level.Index == DUNGEON_LEVEL.CATACOMBS ? spr_enemy_rope2_down : spr_enemy_rope_down;
          break;
      }
      break;

    case obj_enemy_soldier_simple:
      sprite_set_by_dir(dir, spr_enemy_soldier_simple_left, spr_enemy_soldier_simple_right, spr_enemy_soldier_simple_up, spr_enemy_soldier_simple_down);
      break;

    case obj_enemy_soldier_advanced:
      sprite_set_by_dir(dir, spr_enemy_soldier_advanced_left, spr_enemy_soldier_advanced_right, spr_enemy_soldier_advanced_up, spr_enemy_soldier_advanced_down);
      break;

    case obj_enemy_soldier_slasher:
      sprite_set_by_dir(dir, spr_enemy_soldier_slasher_left, spr_enemy_soldier_slasher_right, spr_enemy_soldier_slasher_up, spr_enemy_soldier_slasher_down);
      break;
  }
}

/// @function enemy_sprite_jump()
/// @desc Picks the sprite of a jumping enemy.
/// @self Id.Instance
function enemy_sprite_jump() {
  switch (object_index) {
    case obj_enemy_buzz:
      sprite_set_by_dir(dir, spr_enemy_buzz_left, spr_enemy_buzz_right, spr_enemy_buzz_up, spr_enemy_buzz_down);
      break;

    case obj_enemy_geldman:
      sprite_index = spr_enemy_geldman_jump;
      break;

    case obj_enemy_kyameron_emitter:
      sprite_index = spr_enemy_kyameron_jumping;
      break;

    case obj_enemy_pikit:
      sprite_index = spr_enemy_pikit;
      break;

    case obj_enemy_skeleton:
      sprite_index = spr_enemy_skeleton_body_jumping;
      switch (dir) {
        case DIR_UP:
        case DIR_DOWN:
          image_index = 0;
          break;
        case DIR_LEFT:
          image_index = 1;
          break;
        case DIR_RIGHT:
          image_index = 2;
          break;
      }
      break;

    case obj_enemy_tektite:
      sprite_index = spr_enemy_tektite_jumping;
      break;

    case obj_enemy_zol:
      sprite_index = spr_enemy_zol;
      break;
  }
}

/// @function enemy_sprite_shoot()
/// @desc Picks the sprite of a shooting enemy.
/// @self Id.Instance
function enemy_sprite_shoot() {
  switch (object_index) {
    case obj_enemy_delavant:
      sprite_index = spr_enemy_delavant;
      break;

    case obj_enemy_hinox:
      sprite_set_by_dir(dir, spr_enemy_hinox_bomb_left, spr_enemy_hinox_bomb_right, spr_enemy_hinox_bomb_up, spr_enemy_hinox_bomb_down);
      break;

    case obj_enemy_kodongo:
      sprite_set_by_dir(dir, spr_enemy_kodongo_shoot_left, spr_enemy_kodongo_shoot_right, spr_enemy_kodongo_shoot_up, spr_enemy_kodongo_shoot_down);
      break;

    case obj_enemy_octorok:
      sprite_set_by_dir(dir, sprite_left, sprite_right, sprite_up, sprite_down);
      break;

    case obj_enemy_pikit:
      sprite_index = spr_enemy_pikit_shooting;
      break;

    case obj_enemy_skeleton:
      sprite_index = spr_enemy_skeleton_body_standing;
      image_index = dir - 1;
      break;

    case obj_enemy_soldier_mace:
      sprite_set_by_dir(dir, spr_enemy_soldier_slasher_left, spr_enemy_soldier_slasher_right, spr_enemy_soldier_slasher_up, spr_enemy_soldier_slasher_down);
      break;

    case obj_enemy_zazak:
      sprite_set_by_dir(dir, spr_enemy_zazak_left, spr_enemy_zazak_right, spr_enemy_zazak_up, spr_enemy_zazak_down);
      break;

    case obj_enemy_zirro:
      sprite_set_by_dir(dir_face_link(), spr_enemy_zirro_attack_left, spr_enemy_zirro_attack_right, spr_enemy_zirro_up, spr_enemy_zirro_attack_down);
      break;
  }
}

/// @function enemy_draw_shadow([_shadow_spr], [_alpha], [_offset_y])
/// @desc Draws the enemy's shadow.
/// @self Id.Instance
/// @param {Asset.GMSprite} [_shadow_spr] Shadow to draw
/// @param {Real} [_alpha] Opacity, from 0 to 1
/// @param {Real} [_offset_y] Pixels to draw it below y_base
function enemy_draw_shadow(_shadow_spr = spr_shadow_large, _alpha = 1, _offset_y = 0) {
  pixel_render_dim(true, false, false, noone, 0, false, [],, _alpha);
  draw_sprite(_shadow_spr, 0, x, y_base + _offset_y);
  shader_reset();
}

/// @function enemy_update_alttp_visuals()
/// @desc Adjusts the animation of an enemy after its alttp_visuals changed. Most of them pick the image on their own
/// if it is on, and the rest only have another speed.
/// @self Id.Instance
function enemy_update_alttp_visuals() {
  switch (object_index) {
    case obj_enemy_bari:
      obj_set_image_speed(alttp_visuals ? BARI_IMAGE_SPEED : 1);
      break;
    case obj_enemy_hardhat_beetle:
      obj_set_image_speed(alttp_visuals ? HARDHAT_BEETLE_IMAGE_SPEED : 1);
      break;
    case obj_enemy_helmasaur:
      obj_set_image_speed(alttp_visuals ? HELMASAUR_IMAGE_SPEED : 1);
      break;
    case obj_enemy_hoarder:
      obj_set_image_speed(alttp_visuals ? HOARDER_IMAGE_SPEED : 1);
      break;
    case obj_enemy_keese:
      obj_set_image_speed(alttp_visuals ? KEESE_IMAGE_SPEED : 1);
      break;

    case obj_enemy_buzz:
      obj_set_image_speed(alttp_visuals ? 0 : 1);
      break;
    case obj_enemy_crab:
      obj_set_image_speed(alttp_visuals ? 0 : (dir_to_x(dir) != 0 ? 1 : 0.5));
      break;
    case obj_enemy_popo:
      obj_set_image_speed(alttp_visuals ? 0 : choose(1, 0.5));
      alarm[0] = (alttp_visuals ? -1 : irandom_range(90, 180)); // Changes the speed from time to time
      break;

    case obj_enemy_beamos:
      eye_scale_x = 1;
      beamos_update_eye_image();
      eye_x = beamos_eye_x();
      eye_y = beamos_eye_y();
      break;

    case obj_enemy_guru_bar:
      for (var i = 0; i < guru_count; i++) {
        with (guru_inst[i])
          obj_set_image_speed(other.alttp_visuals ? 0 : 1);
      }
      break;

    case obj_boss_moldorm:
      obj_set_image_speed(alttp_visuals ? 0 : 1);
      for (var i = 0; i < array_length(body_inst); i++) {
        with (body_inst[i])
          obj_set_image_speed(other.alttp_visuals ? 0 : 1);
      }
      break;
  }
}

/// @function keese_get_sprite_str()
/// @desc Returns the part of the sprite name that belongs to the kind of bat.
/// @self Id.Instance
/// @return {String} "keese" or "chasupa"
function keese_get_sprite_str() {
  return Type == 0 ? "keese" : "chasupa";
}

/// @function rolling_spikes_set_mask_sprite()
/// @desc Builds a collision mask that matches the length of the rolling spikes.
/// @self Id.Instance
function rolling_spikes_set_mask_sprite() {
  var _mask_surface = surface_create(W, H);
  surface_set_target(_mask_surface);
  draw_clear_alpha(c_white, 1);
  surface_reset_target();
  mask_sprite = sprite_create_from_surface(_mask_surface, 0, 0, W, H, false, false, 0, 0);
  sprite_collision_mask(mask_sprite, false, 0, 0, 0, W - 1, H - 1, bboxkind_rectangular, 0);
  surface_free(_mask_surface);
  mask_index = mask_sprite;
}
