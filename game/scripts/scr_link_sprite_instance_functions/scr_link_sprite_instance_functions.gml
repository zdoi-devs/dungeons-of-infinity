// Feather disable GM2064

/// @function link_update_sprites()
/// @desc Picks Link's sprite for his state and direction.
/// @self Id.Instance
function link_update_sprites() {
  var _holding_item = (item_holding != noone && instance_exists(item_holding));
  var _sword_charge = (sword_charge > 0);

  image_speed = 1;

  switch (state) {
    case LINK_STATE.STANDING:
    case LINK_STATE.INVENTORY:
    case LINK_STATE.IDLE:
      if (_sword_charge) {
        sprite_set_by_dir(facing, global.link_spr_stand_sword_charge_left, global.link_spr_stand_sword_charge_right, global.link_spr_stand_sword_charge_up, global.link_spr_stand_sword_charge_down);
        image_index = 0;
      } else {
        sprite_set_by_dir(facing, global.link_spr_stand_left, global.link_spr_stand_right, global.link_spr_stand_up, global.link_spr_stand_down);
        image_index = _holding_item ? 1 : 0;
      }
      break;

    case LINK_STATE.DIALOGUE:
    case LINK_STATE.TREASURE_OPENING:
    case LINK_STATE.WARPING:
      sprite_set_by_dir(facing, global.link_spr_stand_left, global.link_spr_stand_right, global.link_spr_stand_up, global.link_spr_stand_down);
      image_index = _holding_item ? 1 : 0;
      break;

    case LINK_STATE.WALKING:
    case LINK_STATE.AUTO_MOVE:
    case LINK_STATE.DASH:
      if (state == LINK_STATE.DASH)
        image_speed = 0; // link_dash_animate() picks the image

      if (wall_poke_frame != -1) {
        sprite_set_by_dir(facing, global.link_spr_sword_poke_left, global.link_spr_sword_poke_right, global.link_spr_sword_poke_up, global.link_spr_sword_poke_down);
        image_speed = 0;
        image_index = wall_poke_frame div WALL_POKE_IMAGE_FRAMES;
        break;
      }

      if (_sword_charge) {
        sprite_set_by_dir(facing, global.link_spr_walk_sword_charge_left, global.link_spr_walk_sword_charge_right, global.link_spr_walk_sword_charge_up, global.link_spr_walk_sword_charge_down);
      } else {
        switch (facing) {
          case DIR_LEFT:
            sprite_index = (_holding_item ? global.link_spr_carrying_left : global.link_spr_walk_left);
            break;
          case DIR_RIGHT:
            sprite_index = (_holding_item ? global.link_spr_carrying_right : global.link_spr_walk_right);
            break;
          case DIR_UP:
            sprite_index = (_holding_item ? global.link_spr_carrying_up : global.link_spr_walk_up);
            break;
          case DIR_DOWN:
            sprite_index = (_holding_item ? global.link_spr_carrying_down : global.link_spr_walk_down);
            break;
        }
      }
      break;

    case LINK_STATE.HIT:
    case LINK_STATE.DEAD:
    case LINK_STATE.DASH_BONK:
      sprite_set_by_dir(facing, global.link_spr_hurt_left, global.link_spr_hurt_right, global.link_spr_hurt_up, global.link_spr_hurt_down);
      break;

    case LINK_STATE.PUSHING:
      sprite_set_by_dir(facing, global.link_spr_push_left, global.link_spr_push_right, global.link_spr_push_up, global.link_spr_push_down);
      break;

    case LINK_STATE.FALLING:
      sprite_index = global.link_spr_falling;
      break;

    case LINK_STATE.SWORD:
      sprite_set_by_dir(facing, global.link_spr_sword_left, global.link_spr_sword_right, global.link_spr_sword_up, global.link_spr_sword_down);
      break;

    case LINK_STATE.SWORD_POKE:
      sprite_set_by_dir(facing, global.link_spr_sword_poke_left, global.link_spr_sword_poke_right, global.link_spr_sword_poke_up, global.link_spr_sword_poke_down);
      break;

    case LINK_STATE.SWORD_SPIN:
      sprite_set_by_dir(facing, global.link_spr_sword_spin_left, global.link_spr_sword_spin_right, global.link_spr_sword_spin_up, global.link_spr_sword_spin_down);
      break;

    case LINK_STATE.BOW:
      sprite_set_by_dir(facing, global.link_spr_bow_left, global.link_spr_bow_right, global.link_spr_bow_up, global.link_spr_bow_down);
      break;

    case LINK_STATE.BOOMERANG:
      sprite_set_by_dir(facing, global.link_spr_boomerang_left, global.link_spr_boomerang_right, global.link_spr_boomerang_up, global.link_spr_boomerang_down);
      break;

    case LINK_STATE.HOOKSHOT:
      sprite_set_by_dir(facing, global.link_spr_hookshot_left, global.link_spr_hookshot_right, global.link_spr_hookshot_up, global.link_spr_hookshot_down);
      if (global.alttp_hookshot && facing == DIR_UP) {
        // In A Link to the Past, he holds it in front of him, like the powder
        sprite_index = global.link_spr_powder_up;
        image_index = 2;
        image_speed = 0;
      }
      break;

    case LINK_STATE.ROD:
      sprite_set_by_dir(facing, global.link_spr_rod_left, global.link_spr_rod_right, global.link_spr_rod_up, global.link_spr_rod_down);
      break;

    case LINK_STATE.POWDER:
      sprite_set_by_dir(facing, global.link_spr_powder_left, global.link_spr_powder_right, global.link_spr_powder_up, global.link_spr_powder_down);
      break;

    case LINK_STATE.PICK_UP:
    case LINK_STATE.PUT_DOWN:
      sprite_set_by_dir(facing, global.link_spr_pick_up_left, global.link_spr_pick_up_right, global.link_spr_pick_up_up, global.link_spr_pick_up_down);
      if (state == LINK_STATE.PUT_DOWN) {
        image_index = sprite_get_number(sprite_index) - 0.01;
        image_speed = -1.25;
      }
      break;

    case LINK_STATE.THROWING:
      sprite_set_by_dir(facing, global.link_spr_throwing_left, global.link_spr_throwing_right, global.link_spr_throwing_up, global.link_spr_throwing_down);
      break;

    case LINK_STATE.HOLDING_ITEM:
      sprite_index = global.link_spr_holding_item;
      break;

    case LINK_STATE.DESCENDING:
      if (descending_location == DIR_TOP)
        sprite_index = global.link_spr_descending_top1;
      else
        sprite_index = global.link_spr_descending_bottom1;
      break;

    case LINK_STATE.SHOCKED:
      sprite_index = global.link_spr_shock;
      break;

    case LINK_STATE.STAR:
      sprite_index = global.link_spr_star;
      break;
  }
}

/// @function link_pixel_render()
/// @desc Starts the shader for drawing Link, with the colors of his tunic and state.
/// @self Id.Instance
function link_pixel_render() {
  if (global.level.Index == DUNGEON_LEVEL.AGHANIM2) { // Once Aghanim grabs items, don't draw tunic. Tunic from inventory will eventually be destroyed, so this only applies during the taking phase
    with (obj_boss_aghanim) {
      if (intro && take_items && take_items_show_bag) {
        pixel_render(other.Lighting, other.Lighting, false, noone, 0, false, []);
        exit;
      }
    }
  }

  var _tunic_index = max(global.inventory.ItemData[ITEM_CLASS.TUNIC].Index, 0);
  if (state == LINK_STATE.STAR)
    pixel_render(Lighting, Lighting, palette_spr != noone, palette_spr, _tunic_index, true, star_colors[star_color_index]);
  else if (global.cursed)
    pixel_render(Lighting, Lighting, palette_spr != noone, palette_spr, _tunic_index, true, KNOCKBACK_GREYSCALE);
  else
    pixel_render(Lighting, Lighting, palette_spr != noone, palette_spr, _tunic_index, false, []);
}

/// @function link_get_in_water_sprite()
/// @desc Returns the ripple sprite for the liquid of the current level.
/// @self Id.Instance
/// @return {Asset.GMSprite} The sprite
function link_get_in_water_sprite() {
  if (template_check(global.current_room_index, ROOM_TEMPLATE_CLASS.SPECIAL, ROOM_TEMPLATE_CLASS_SPECIAL.FAIRY))
    return spr_in_water;

  switch (global.level.Index) {
    case DUNGEON_LEVEL.MINES:
      return spr_in_mine_water;
    case DUNGEON_LEVEL.AGHANIM1:
      return spr_in_blood;
  }

  return spr_in_water;
}

/// @function link_load_character_index()
/// @desc Loads the character the user picked.
/// @self Id.Instance
function link_load_character_index() {
  if (!variable_global_exists("link_character_index"))
    global.link_character_index = 0;
  palette_spr = global.link_character_pal[global.link_character_index];
  link_sprites_construct(global.link_character_index);
}

/// @function link_sprites_construct(_character_index)
/// @desc Cuts a character's sprite sheet into all of Link's animations.
/// @self Id.Instance
/// @param {Enum.LINK_CHARACTER} _character_index Character to load
function link_sprites_construct(_character_index) {
  // Draw_sprite_part uses the current draw alpha/color; We'll ensure that nothing left over gets baked into the sprites
  draw_set_alpha(1);
  draw_set_colour(c_white);

  var _sprite_sheet = global.link_character_spr[_character_index];

  link_sprites_build_stand(_sprite_sheet);

  link_sprites_build_walk(_sprite_sheet);

  link_sprites_build_sword(_sprite_sheet);

  link_sprites_build_sword_poke(_sprite_sheet);

  link_sprites_build_push(_sprite_sheet);

  link_sprites_build_carry(_sprite_sheet);

  link_sprites_build_throw(_sprite_sheet);

  link_sprites_build_pickup(_sprite_sheet);

  link_sprites_build_boomerang(_sprite_sheet);

  link_sprites_build_bow(_sprite_sheet);

  link_sprites_build_hookshot(_sprite_sheet);

  link_sprites_build_rod(_sprite_sheet);

  link_sprites_build_powder(_sprite_sheet);

  link_sprites_build_hurt(_sprite_sheet);

  link_sprites_build_dead(_sprite_sheet);

  link_sprites_build_fall(_sprite_sheet);

  link_sprites_build_shock(_sprite_sheet);

  link_sprites_build_star(_sprite_sheet);

  link_sprites_build_stand_charge(_sprite_sheet);

  link_sprites_build_walk_charge(_sprite_sheet);

  #region Sword Spin

  link_sprites_build_spin_down(_sprite_sheet);

  link_sprites_build_spin_up(_sprite_sheet);

  link_sprites_build_spin_right(_sprite_sheet);

  link_sprites_build_spin_left(_sprite_sheet);

  #endregion

  link_sprites_build_hold_item(_sprite_sheet);

  link_sprites_build_hold_triforce(_sprite_sheet);

  #region Descending Top

  link_sprites_build_descend_top1(_sprite_sheet);

  link_sprites_build_descend_top2(_sprite_sheet);

  #endregion

  #region Descending Bottom

  link_sprites_build_descend_bottom1(_sprite_sheet);

  link_sprites_build_descend_bottom2(_sprite_sheet);

  #endregion

  link_sprites_build_dungeon_icon(_sprite_sheet);

  link_sprites_build_map_icon(_sprite_sheet);
}

/// @function link_sprites_build_stand(_sprite_sheet)
/// @desc Builds the standing sprites, empty-handed and carrying something, for each direction.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_stand(_sprite_sheet) {
  #region Stand Down

  var _spr_w = 16;
  var _spr_h = 24;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 16, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 0); // Source head
  global.link_spr_stand_down = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  // Frame 2 Stand Carrying
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 112, 208, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 80, 176, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_stand_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_stand_down, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_stand_down, 0, spritespeed_framespersecond);

  #endregion

  #region Stand Up

  _spr_w = 16;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 16, 32, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 0); // Source head
  global.link_spr_stand_up = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  // Frame 2 Stand Carrying
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 80, 224, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 112, 176, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_stand_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_stand_up, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_stand_up, 0, spritespeed_framespersecond);

  #endregion

  #region Stand Right

  _spr_w = 18;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 16, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 0, 0); // Source head
  global.link_spr_stand_right = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 21);

  // Frame 2 Stand Carrying
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 224, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 96, 176, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_stand_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_set_speed(global.link_spr_stand_right, 0, spritespeed_framespersecond);
  sprite_collision_mask(global.link_spr_stand_right, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);

  #endregion

  #region Stand Left

  _spr_w = 18;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_ext(global.link_spr_stand_right, 0, 9, 21, -1, 1, 0, c_white, 1); // Flip Right sprite Hor
  global.link_spr_stand_left = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 21);

  // Frame 2 Stand Carrying
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_ext(global.link_spr_stand_right, 1, 9, 21, -1, 1, 0, c_white, 1); // Flip Right sprite Hor
  sprite_add_from_surface(global.link_spr_stand_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_stand_left, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_stand_left, 0, spritespeed_framespersecond);

  #endregion
}

/// @function link_sprites_build_walk(_sprite_sheet)
/// @desc Builds the walking sprites for each direction.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_walk(_sprite_sheet) {
  #region Walk Down

  var _spr_w = 16;
  var _spr_h = 26;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 64, 16, 16, 16, 16, 10, -1, 1, c_white, 1); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 2); // Source head
  global.link_spr_walk_down = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 80, 16, 16, 16, 0, 10); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 1); // Source head
  sprite_add_from_surface(global.link_spr_walk_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 80, 288, 16, 16, 0, 10); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_walk_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 96, 288, 16, 16, 0, 10); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 2); // Source head
  sprite_add_from_surface(global.link_spr_walk_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 16, 16, 16, 0, 10); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 2); // Source head
  sprite_add_from_surface(global.link_spr_walk_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 6
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 80, 16, 16, 16, 16, 10, -1, 1, c_white, 1); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 1); // Source head
  sprite_add_from_surface(global.link_spr_walk_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 7
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 80, 288, 16, 16, 16, 10, -1, 1, c_white, 1); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_walk_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 8
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 96, 288, 16, 16, 16, 10, -1, 1, c_white, 1); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 2); // Source head
  sprite_add_from_surface(global.link_spr_walk_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_walk_down, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_walk_down, 25, spritespeed_framespersecond);

  #endregion

  #region Walk Up

  _spr_w = 16;
  _spr_h = 26;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 96, 16, 16, 16, 0, 10); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 2); // Source head
  global.link_spr_walk_up = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 32, 16, 16, 0, 10); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 1); // Source head
  sprite_add_from_surface(global.link_spr_walk_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 112, 288, 16, 16, 0, 10); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_walk_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 304, 16, 16, 0, 10); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 2); // Source head
  sprite_add_from_surface(global.link_spr_walk_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 112, 304, 16, 16, 0, 10); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 2); // Source head
  sprite_add_from_surface(global.link_spr_walk_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 6
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 304, 16, 16, 0, 10); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 1); // Source head
  sprite_add_from_surface(global.link_spr_walk_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 7
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 80, 304, 16, 16, 0, 10); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_walk_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 8
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 96, 304, 16, 16, 0, 10); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 2); // Source head
  sprite_add_from_surface(global.link_spr_walk_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_walk_up, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_walk_up, 25, spritespeed_framespersecond);

  #endregion

  #region Walk Right

  _spr_w = 18;
  _spr_h = 25;
  var _orig_x = 9;
  var _orig_y = 22;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 16, 16, 16, 1, 9); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 0, 1); // Source head
  global.link_spr_walk_right = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, _orig_x, _orig_y);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 16, 16, 16, 16, 1, 9); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_walk_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 16, 16, 16, 0, 9); // Source body
  draw_sprite_part(_sprite_sheet, 0, 48, 160, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_walk_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 112, 256, 16, 16, 1, 9); // Source body
  draw_sprite_part(_sprite_sheet, 0, 64, 160, 16, 16, 0, 1); // Source head
  sprite_add_from_surface(global.link_spr_walk_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 288, 16, 16, 1, 9); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 0, 1); // Source head
  sprite_add_from_surface(global.link_spr_walk_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 6
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 96, 272, 16, 16, 1, 9); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_walk_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 7
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 112, 272, 16, 16, 0, 9); // Source body
  draw_sprite_part(_sprite_sheet, 0, 48, 160, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_walk_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 8
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 288, 16, 16, 0, 9); // Source body
  draw_sprite_part(_sprite_sheet, 0, 64, 160, 16, 16, 0, 1); // Source head
  sprite_add_from_surface(global.link_spr_walk_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_walk_right, false, 2, 1, 8, 16, 23, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_walk_right, 25, spritespeed_framespersecond);

  #endregion

  #region Walk Left

  _spr_w = 18;
  _spr_h = 25;
  _orig_x = 9;
  _orig_y = 22;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_ext(global.link_spr_walk_right, 0, _orig_x, _orig_y, -1, 1, 0, c_white, 1); // Flip right sprite hor
  global.link_spr_walk_left = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, _orig_x, _orig_y);

  for (var _frame = 1; _frame < 8; _frame++) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite_ext(global.link_spr_walk_right, _frame, _orig_x, _orig_y, -1, 1, 0, c_white, 1); // Flip right sprite hor
    sprite_add_from_surface(global.link_spr_walk_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_walk_left, false, 2, 1, 8, 16, 23, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_walk_left, 25, spritespeed_framespersecond);

  #endregion
}

/// @function link_sprites_build_sword(_sprite_sheet)
/// @desc Builds the sword swing sprites for each direction.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_sword(_sprite_sheet) {
  #region Sword Down

  var _spr_w = 16;
  var _spr_h = 24;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  // Frame 1,2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 80, 16, 32, 0, 0); // Source body
  global.link_spr_sword_down = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);
  sprite_add_from_surface(global.link_spr_sword_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3,4
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 96, 32, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 1); // Source head
  repeat (2)
    sprite_add_from_surface(global.link_spr_sword_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 48, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 64, 0, 16, 16, 0, 2); // Source head
  sprite_add_from_surface(global.link_spr_sword_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 6,7,8,9
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 432, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 64, 0, 16, 16, 0, 5); // Source head
  repeat (4)
    sprite_add_from_surface(global.link_spr_sword_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 10
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 48, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 64, 0, 16, 16, 0, 2); // Source head
  sprite_add_from_surface(global.link_spr_sword_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 11,12,13,14
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 176, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 48, 0, 16, 16, 0, 1); // Source head
  repeat (4)
    sprite_add_from_surface(global.link_spr_sword_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_sword_down, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_sword_down, 60, spritespeed_framespersecond);

  #endregion

  #region Sword Up

  _spr_w = 16;
  _spr_h = 29;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  // Frame 1,2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 16, 80, 16, 24, 0, 5); // Source body
  global.link_spr_sword_up = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 26);
  sprite_add_from_surface(global.link_spr_sword_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3,4
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 16, 48, 16, 16, 0, 13); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 4); // Source head
  repeat (2)
    sprite_add_from_surface(global.link_spr_sword_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 48, 16, 16, 0, 13); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 3); // Source head
  sprite_add_from_surface(global.link_spr_sword_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 6,7,8,9
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 16, 432, 16, 16, 0, 13); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 0); // Source head
  repeat (4)
    sprite_add_from_surface(global.link_spr_sword_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 10
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 48, 16, 16, 0, 13); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 3); // Source head
  sprite_add_from_surface(global.link_spr_sword_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 11,12,13,14
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 176, 16, 16, 0, 13); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 5); // Source head
  repeat (4)
    sprite_add_from_surface(global.link_spr_sword_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_sword_up, false, 2, 0, 12, 15, 27, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_sword_up, 60, spritespeed_framespersecond);

  #endregion

  #region Sword Right

  _spr_w = 23;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  // Frame 1,2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 32, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 0, 1); // Source head
  global.link_spr_sword_right = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 21);
  sprite_add_from_surface(global.link_spr_sword_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3,4
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 32, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 0, 1); // Source head
  repeat (2)
    sprite_add_from_surface(global.link_spr_sword_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 32,  16, 16, 1,  8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0,  0,   16, 16, 2,  2); // Source head
  draw_sprite_part(_sprite_sheet, 0, 96, 408, 8,  8,  12, 12); // Source arm
  sprite_add_from_surface(global.link_spr_sword_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 6,7,8,9
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 112, 416, 16, 16, 1,  8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0,   0,   16, 16, 5,  2); // Source head
  draw_sprite_part(_sprite_sheet, 0, 96,  408, 8,  8,  16, 12); // Source arm
  repeat (4)
    sprite_add_from_surface(global.link_spr_sword_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 10
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 32,  16, 16, 1,  8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0,  0,   16, 16, 2,  2); // Source head
  draw_sprite_part(_sprite_sheet, 0, 96, 408, 8,  8,  12, 12); // Source arm
  sprite_add_from_surface(global.link_spr_sword_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 11,12,13,14
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 80, 32, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 1, 1); // Source head
  repeat (4)
    sprite_add_from_surface(global.link_spr_sword_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_sword_right, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_sword_right, 60, spritespeed_framespersecond);

  #endregion

  #region Sword Left

  _spr_w = 23;
  _spr_h = 24;
  var _orig_x = 14;
  var _orig_y = 21;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_ext(global.link_spr_sword_right, 0, _orig_x, _orig_y, -1, 1, 0, c_white, 1); // Flip right sprite hor
  global.link_spr_sword_left = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, _orig_x, _orig_y);

  for (var _frame = 1; _frame < 14; _frame++) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite_ext(global.link_spr_sword_right, _frame, _orig_x, _orig_y, -1, 1, 0, c_white, 1); // Flip right sprite hor
    sprite_add_from_surface(global.link_spr_sword_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_sword_left, false, 2, 6, 7, 21, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_sword_left, 60, spritespeed_framespersecond);

  #endregion
}

/// @function link_sprites_build_sword_poke(_sprite_sheet)
/// @desc Builds the sword poke sprites for each direction.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_sword_poke(_sprite_sheet) {
  #region Sword Poke Down

  var _spr_w = 16;
  var _spr_h = 24;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  // Frame 0
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 16, 208, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 2); // Source head
  global.link_spr_sword_poke_down = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  // Frame 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 112, 96, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 48, 64, 16, 16, 0, 2); // Source head
  sprite_add_from_surface(global.link_spr_sword_poke_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_poke_down, 0, 8, 21); // Same as frame 1
  sprite_add_from_surface(global.link_spr_sword_poke_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_sword_poke_down, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_sword_poke_down, 16, spritespeed_framespersecond);

  #endregion

  #region Sword Poke Up

  _spr_w = 16;
  _spr_h = 26;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  // Frame 0
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 176, 16, 16, 0, 10); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 2); // Source head
  global.link_spr_sword_poke_up = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 23);

  // Frame 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 48, 16, 16, 0, 10); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_sword_poke_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 112, 80, 16, 16, 0, 10); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 2); // Source head
  sprite_add_from_surface(global.link_spr_sword_poke_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_sword_poke_up, false, 2, 0, 9, 15, 24, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_sword_poke_up, 16, spritespeed_framespersecond);

  #endregion

  #region Sword Poke Right

  _spr_w = 18;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  // Frame 0
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 208, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 1, 1); // Source head
  global.link_spr_sword_poke_right = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 21);

  // Frame 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 96, 80, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 2, 2); // Source head
  sprite_add_from_surface(global.link_spr_sword_poke_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 208, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 1, 1); // Source head
  sprite_add_from_surface(global.link_spr_sword_poke_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_sword_poke_right, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_sword_poke_right, 16, spritespeed_framespersecond);

  #endregion

  #region Sword Poke Left

  _spr_w = 18;
  _spr_h = 24;
  var _orig_x = 9;
  var _orig_y = 21;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_ext(global.link_spr_sword_poke_right, 0, _orig_x, _orig_y, -1, 1, 0, c_white, 1); // Flip right sprite hor
  global.link_spr_sword_poke_left = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, _orig_x, _orig_y);

  for (var _frame = 1; _frame < 3; _frame++) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite_ext(global.link_spr_sword_poke_right, _frame, _orig_x, _orig_y, -1, 1, 0, c_white, 1); // Flip right sprite hor
    sprite_add_from_surface(global.link_spr_sword_poke_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_sword_poke_left, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_sword_poke_left, 16, spritespeed_framespersecond);

  #endregion
}

/// @function link_sprites_build_push(_sprite_sheet)
/// @desc Builds the pushing sprites for each direction.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_push(_sprite_sheet) {
  #region Down

  var _spr_w = 18;
  var _spr_h = 25;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 80, 368, 16, 16, 1, 9); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 320, 16, 16, 1, 3); // Source head
  global.link_spr_push_down = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 23);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 96, 368, 16, 16, 1, 9); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 320, 16, 16, 1, 4); // Source head
  sprite_add_from_surface(global.link_spr_push_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 112, 368, 16, 16, 1, 9); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 320, 16, 16, 1, 5); // Source head
  sprite_add_from_surface(global.link_spr_push_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_push_down, false, 2, 1, 9, 16, 24, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_push_down, 8, spritespeed_framespersecond);

  #endregion

  #region Up

  _spr_w = 18;
  _spr_h = 25;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 64, 16, 16, 1, 2); // Source head
  draw_sprite_part(_sprite_sheet, 0, 48, 192, 16, 16, 1, 9); // Source body
  global.link_spr_push_up = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 21);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 64, 16, 16, 1, 3); // Source head
  draw_sprite_part(_sprite_sheet, 0, 64, 192, 16, 16, 1, 9); // Source body
  sprite_add_from_surface(global.link_spr_push_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 64, 16, 16, 1, 4); // Source head
  draw_sprite_part(_sprite_sheet, 0, 80, 192, 16, 16, 1, 9); // Source body
  sprite_add_from_surface(global.link_spr_push_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_push_up, 0, 9, 21); // Same as frame 0
  sprite_add_from_surface(global.link_spr_push_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_ext(global.link_spr_push_up, 1, 9, 21, -1, 1, 0, c_white, 1); // Same as frame 1 mirrored
  sprite_add_from_surface(global.link_spr_push_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 6
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_ext(global.link_spr_push_up, 2, 9, 21, -1, 1, 0, c_white, 1); // Same as frame 2
  sprite_add_from_surface(global.link_spr_push_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_push_up, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_push_up, 8, spritespeed_framespersecond);

  #endregion

  #region Right

  _spr_w = 18;
  _spr_h = 25;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 368, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 320, 16, 16, 1, 0); // Source head
  global.link_spr_push_right = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 22);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 368, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 320, 16, 16, 1, 1); // Source head
  sprite_add_from_surface(global.link_spr_push_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 368, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 320, 16, 16, 1, 2); // Source head
  sprite_add_from_surface(global.link_spr_push_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4 (same as frame 0)
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_push_right, 0, 9, 22);
  sprite_add_from_surface(global.link_spr_push_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5 (same as frame 1)
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_push_right, 1, 9, 22);
  sprite_add_from_surface(global.link_spr_push_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_set_speed(global.link_spr_push_right, 8, spritespeed_framespersecond);
  sprite_collision_mask(global.link_spr_push_right, false, 2, 1, 8, 16, 23, bboxkind_rectangular, 0);

  #endregion

  #region Left

  _spr_w = 18;
  _spr_h = 25;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_ext(global.link_spr_push_right, 0, 9, 22, -1, 1, 0, c_white, 1);
  global.link_spr_push_left = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 22);

  for (var i = 1; i < sprite_get_number(global.link_spr_push_right); i++) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite_ext(global.link_spr_push_right, i, 9, 22, -1, 1, 0, c_white, 1);
    sprite_add_from_surface(global.link_spr_push_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_set_speed(global.link_spr_push_left, 8, spritespeed_framespersecond);
  sprite_collision_mask(global.link_spr_push_left, false, 2, 1, 8, 16, 23, bboxkind_rectangular, 0);

  #endregion
}

/// @function link_sprites_build_carry(_sprite_sheet)
/// @desc Builds the sprites for walking with something overhead, for each direction.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_carry(_sprite_sheet) {
  #region Down

  var _spr_w = 16;
  var _spr_h = 24;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 112, 208, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 80, 176, 16, 16, 0, 0); // Source head
  global.link_spr_carrying_down = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 224, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 80, 176, 16, 16, 0, 1); // Source head
  sprite_add_from_surface(global.link_spr_carrying_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 16, 224, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 80, 176, 16, 16, 0, 2); // Source head
  sprite_add_from_surface(global.link_spr_carrying_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_carrying_down, 0, 8, 21);
  sprite_add_from_surface(global.link_spr_carrying_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 224, 16, 16, 16, 8, -1, 1, c_white, 1); // Source body
  draw_sprite_part(_sprite_sheet, 0, 80, 176, 16, 16, 0, 1); // Source head
  sprite_add_from_surface(global.link_spr_carrying_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 6
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 16, 224, 16, 16, 16, 8, -1, 1, c_white, 1); // Source body
  draw_sprite_part(_sprite_sheet, 0, 80, 176, 16, 16, 0, 2); // Source head
  sprite_add_from_surface(global.link_spr_carrying_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_carrying_down, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_carrying_down, 12, spritespeed_framespersecond);

  #endregion

  #region Up

  _spr_w = 16;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 80, 224, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 112, 176, 16, 16, 0, 0); // Source head
  global.link_spr_carrying_up = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 96, 224, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 112, 176, 16, 16, 0, 1); // Source head
  sprite_add_from_surface(global.link_spr_carrying_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 112, 224, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 112, 176, 16, 16, 0, 2); // Source head
  sprite_add_from_surface(global.link_spr_carrying_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_carrying_up, 0, 8, 21);
  sprite_add_from_surface(global.link_spr_carrying_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 96, 224, 16, 16, 16, 8, -1, 1, c_white, 1); // Source body
  draw_sprite_part(_sprite_sheet, 0, 112, 176, 16, 16, 0, 1); // Source head
  sprite_add_from_surface(global.link_spr_carrying_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 6
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 112, 224, 16, 16, 16, 8, -1, 1, c_white, 1); // Source body
  draw_sprite_part(_sprite_sheet, 0, 112, 176, 16, 16, 0, 2); // Source head
  sprite_add_from_surface(global.link_spr_carrying_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_carrying_up, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_carrying_up, 12, spritespeed_framespersecond);

  #endregion

  #region Right

  _spr_w = 18;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 224, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 96, 176, 16, 16, 0, 0); // Source head
  global.link_spr_carrying_right = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 21);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 224, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 96, 176, 16, 16, 0, 1); // Source head
  sprite_add_from_surface(global.link_spr_carrying_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 224, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 96, 176, 16, 16, 0, 2); // Source head
  sprite_add_from_surface(global.link_spr_carrying_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_carrying_right, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_carrying_right, 12, spritespeed_framespersecond);

  #endregion

  #region Left

  _spr_w = 18;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_ext(global.link_spr_carrying_right, 0, 9, 21, -1, 1, 0, c_white, 1);
  global.link_spr_carrying_left = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 21);

  for (var i = 1; i < sprite_get_number(global.link_spr_carrying_right); i++) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite_ext(global.link_spr_carrying_right, i, 9, 21, -1, 1, 0, c_white, 1);
    sprite_add_from_surface(global.link_spr_carrying_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_carrying_left, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_carrying_left, 12, spritespeed_framespersecond);

  #endregion
}

/// @function link_sprites_build_throw(_sprite_sheet)
/// @desc Builds the throwing sprites for each direction.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_throw(_sprite_sheet) {
  #region Down

  var _spr_w = 16;
  var _spr_h = 24;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 112, 208, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 80, 176, 16, 16, 0, 0); // Source head
  global.link_spr_throwing_down = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 192, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_throwing_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 16, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_throwing_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_throwing_down, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_throwing_down, 12, spritespeed_framespersecond);

  #endregion

  #region Up

  _spr_w = 16;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 80, 224, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 112, 176, 16, 16, 0, 0); // Source head
  global.link_spr_throwing_up = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 192, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_throwing_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 16, 32, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_throwing_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_throwing_up, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_throwing_up, 12, spritespeed_framespersecond);

  #endregion

  #region Right

  _spr_w = 18;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 224, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 96, 176, 16, 16, 0, 0); // Source head
  global.link_spr_throwing_right = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 21);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 96, 192, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_throwing_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 16, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_throwing_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_throwing_right, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_throwing_right, 12, spritespeed_framespersecond);

  #endregion

  #region Left

  _spr_w = 18;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_ext(global.link_spr_throwing_right, 0, 9, 21, -1, 1, 0, c_white, 1);
  global.link_spr_throwing_left = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 21);

  for (var i = 1; i < sprite_get_number(global.link_spr_throwing_right); i++) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite_ext(global.link_spr_throwing_right, i, 9, 21, -1, 1, 0, c_white, 1);
    sprite_add_from_surface(global.link_spr_throwing_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_throwing_left, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_throwing_left, 12, spritespeed_framespersecond);

  #endregion
}

/// @function link_sprites_build_pickup(_sprite_sheet)
/// @desc Builds the picking-up sprites for each direction.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_pickup(_sprite_sheet) {
  #region Down

  var _spr_w = 16;
  var _spr_h = 24;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 16, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 48, 64, 16, 16, 0, 3); // Source head
  global.link_spr_pick_up_down = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  // Frame 2-4
  repeat (3) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite_part(_sprite_sheet, 0, 48, 16, 16, 16, 0, 8); // Source body
    draw_sprite_part(_sprite_sheet, 0, 0, 320, 16, 16, 0, 4); // Source head
    sprite_add_from_surface(global.link_spr_pick_up_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  // Frame 5-6
  repeat (2) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite_part(_sprite_sheet, 0, 112, 208, 16, 16, 0, 8); // Source body
    draw_sprite_part(_sprite_sheet, 0, 80, 176, 16, 16, 0, 0); // Source head
    sprite_add_from_surface(global.link_spr_pick_up_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_pick_up_down, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_pick_up_down, 16, spritespeed_framespersecond);

  #endregion

  #region Up

  _spr_w = 16;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 112, 320, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 320, 16, 16, 0, 2); // Source head
  global.link_spr_pick_up_up = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  // Frame 2-4
  repeat (3) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite_part(_sprite_sheet, 0, 0, 336, 16, 16, 0, 8); // Source body
    draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 2); // Source head
    sprite_add_from_surface(global.link_spr_pick_up_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  // Frame 5-6
  repeat (2) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite_part(_sprite_sheet, 0, 80, 224, 16, 16, 0, 8); // Source body
    draw_sprite_part(_sprite_sheet, 0, 112, 176, 16, 16, 0, 0); // Source head
    sprite_add_from_surface(global.link_spr_pick_up_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_pick_up_up, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_pick_up_up, 16, spritespeed_framespersecond);

  #endregion

  #region Right

  _spr_w = 19;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 80, 320, 16, 16, 1, 9); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 64, 16, 16, 2, 3); // Source head
  global.link_spr_pick_up_right = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 21);

  // Frame 2-4
  repeat (3) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite_part(_sprite_sheet, 0, 96, 320, 16, 16, 1, 9); // Source body
    draw_sprite_part(_sprite_sheet, 0, 16, 320, 16, 16, 0, 2); // Source head
    sprite_add_from_surface(global.link_spr_pick_up_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  // Frame 5-6
  repeat (2) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite_part(_sprite_sheet, 0, 32, 224, 16, 16, 1, 9); // Source body
    draw_sprite_part(_sprite_sheet, 0, 96, 176, 16, 16, 0, 1); // Source head
    sprite_add_from_surface(global.link_spr_pick_up_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_pick_up_right, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_pick_up_right, 16, spritespeed_framespersecond);

  #endregion

  #region Left

  _spr_w = 19;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_ext(global.link_spr_pick_up_right, 0, 10, 21, -1, 1, 0, c_white, 1);
  global.link_spr_pick_up_left = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 10, 21);

  for (var i = 1; i < sprite_get_number(global.link_spr_pick_up_right); i++) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite_ext(global.link_spr_pick_up_right, i, 10, 21, -1, 1, 0, c_white, 1);
    sprite_add_from_surface(global.link_spr_pick_up_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_pick_up_left, false, 2, 2, 7, 17, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_pick_up_left, 16, spritespeed_framespersecond);

  #endregion
}

/// @function link_sprites_build_boomerang(_sprite_sheet)
/// @desc Builds the boomerang throw sprites for each direction.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_boomerang(_sprite_sheet) {
  #region Down

  var _spr_w = 16;
  var _spr_h = 24;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 80, 256, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 1); // Source head
  global.link_spr_boomerang_down = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 48, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 2); // Source head
  sprite_add_from_surface(global.link_spr_boomerang_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_boomerang_down, 1, 8, 21);
  sprite_add_from_surface(global.link_spr_boomerang_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_boomerang_down, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_boomerang_down, 8, spritespeed_framespersecond);

  #endregion

  #region Up

  _spr_w = 16;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 272, 16, 24, 0, 0);
  global.link_spr_boomerang_up = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 96, 256, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_boomerang_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_boomerang_up, 1, 8, 21);
  sprite_add_from_surface(global.link_spr_boomerang_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_boomerang_up, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_boomerang_up, 8, spritespeed_framespersecond);

  #endregion

  #region Right

  _spr_w = 18;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 296, 16, 24, 0, 0);
  global.link_spr_boomerang_right = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 21);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 32, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 1, 1); // Source head
  sprite_add_from_surface(global.link_spr_boomerang_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_boomerang_right, 1, 9, 21);
  sprite_add_from_surface(global.link_spr_boomerang_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_boomerang_right, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_boomerang_right, 8, spritespeed_framespersecond);

  #endregion

  #region Left

  _spr_w = 18;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_ext(global.link_spr_boomerang_right, 0, 9, 21, -1, 1, 0, c_white, 1);
  global.link_spr_boomerang_left = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 21);

  for (var i = 1; i < sprite_get_number(global.link_spr_boomerang_right); i++) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite_ext(global.link_spr_boomerang_right, i, 9, 21, -1, 1, 0, c_white, 1);
    sprite_add_from_surface(global.link_spr_boomerang_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_boomerang_left, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_boomerang_left, 8, spritespeed_framespersecond);

  #endregion
}

/// @function link_sprites_build_bow(_sprite_sheet)
/// @desc Builds the bow sprites for each direction.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_bow(_sprite_sheet) {
  #region Down

  var _spr_w = 16;
  var _spr_h = 24;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 16, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 0); // Source head
  global.link_spr_bow_down = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 16, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 1); // Source head
  sprite_add_from_surface(global.link_spr_bow_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 240, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_bow_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4-6
  repeat (3) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite(global.link_spr_bow_down, 2, 8, 21);
    sprite_add_from_surface(global.link_spr_bow_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_bow_down, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_bow_down, 32, spritespeed_framespersecond);

  #endregion

  #region Up

  _spr_w = 16;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 16, 32, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 0); // Source head
  global.link_spr_bow_up = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 192, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 1); // Source head
  sprite_add_from_surface(global.link_spr_bow_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 80, 240, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_bow_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4-6
  repeat (3) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite(global.link_spr_bow_up, 2, 8, 21);
    sprite_add_from_surface(global.link_spr_bow_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_bow_up, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_bow_up, 32, spritespeed_framespersecond);

  #endregion

  #region Right

  _spr_w = 18;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 96, 192, 16, 16, 1, 7); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 0, 0); // Source head
  global.link_spr_bow_right = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 21);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 32, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 1, 1); // Source head
  sprite_add_from_surface(global.link_spr_bow_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 96, 240, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_bow_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4-6
  repeat (3) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite(global.link_spr_bow_right, 2, 9, 21);
    sprite_add_from_surface(global.link_spr_bow_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_bow_right, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_bow_right, 32, spritespeed_framespersecond);

  #endregion

  #region Left

  _spr_w = 18;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_ext(global.link_spr_bow_right, 0, 9, 21, -1, 1, 0, c_white, 1);
  global.link_spr_bow_left = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 21);

  for (var i = 1; i < sprite_get_number(global.link_spr_bow_right); i++) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite_ext(global.link_spr_bow_right, i, 9, 21, -1, 1, 0, c_white, 1);
    sprite_add_from_surface(global.link_spr_bow_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_bow_left, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_bow_left, 32, spritespeed_framespersecond);

  #endregion
}

/// @function link_sprites_build_hookshot(_sprite_sheet)
/// @desc Builds the hookshot sprites for each direction.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_hookshot(_sprite_sheet) {
  #region Down

  var _spr_w = 16;
  var _spr_h = 24;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 48, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 2); // Source head
  global.link_spr_hookshot_down = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_hookshot_down, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_hookshot_down, 0, spritespeed_framespersecond);

  #endregion

  #region Up

  _spr_w = 16;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 96, 256, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 0); // Source head
  global.link_spr_hookshot_up = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_hookshot_up, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_hookshot_up, 0, spritespeed_framespersecond);

  #endregion

  #region Right

  _spr_w = 18;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 32, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 0, 1); // Source head
  global.link_spr_hookshot_right = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 21);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_set_speed(global.link_spr_hookshot_right, 0, spritespeed_framespersecond);
  sprite_collision_mask(global.link_spr_hookshot_right, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);

  #endregion

  #region Left

  _spr_w = 18;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_ext(global.link_spr_hookshot_right, 0, 9, 21, -1, 1, 0, c_white, 1); // Flip Right sprite Hor
  global.link_spr_hookshot_left = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 21);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_hookshot_left, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_hookshot_left, 0, spritespeed_framespersecond);

  #endregion
}

/// @function link_sprites_build_rod(_sprite_sheet)
/// @desc Builds the rod sprites for each direction.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_rod(_sprite_sheet) {
  #region Down

  var _spr_w = 16;
  var _spr_h = 24;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 24, 104, 16, 24, 0, 0);
  global.link_spr_rod_down = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 96, 208, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 48, 0, 16, 16, 0, 1); // Source head
  sprite_add_from_surface(global.link_spr_rod_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 48, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 48, 0, 16, 16, 0, 2); // Source head
  sprite_add_from_surface(global.link_spr_rod_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4-5
  repeat (2) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite(global.link_spr_rod_down, 2, 8, 21);
    sprite_add_from_surface(global.link_spr_rod_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_rod_down, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_rod_down, 16, spritespeed_framespersecond);

  #endregion

  #region Up

  _spr_w = 16;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 56, 104, 16, 24, 0, 0);
  global.link_spr_rod_up = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 20);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 48, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, -1); // Source head
  sprite_add_from_surface(global.link_spr_rod_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 80, 208, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, -1); // Source head
  sprite_add_from_surface(global.link_spr_rod_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4-5
  repeat (2) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite(global.link_spr_rod_up, 2, 8, 20);
    sprite_add_from_surface(global.link_spr_rod_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_rod_up, false, 2, 0, 6, 15, 21, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_rod_up, 16, spritespeed_framespersecond);

  #endregion

  #region Right

  _spr_w = 18;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 40, 104, 16, 24, 0, 0);
  global.link_spr_rod_right = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 21);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 32, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 1, 1); // Source head
  sprite_add_from_surface(global.link_spr_rod_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 208, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 1, 1); // Source head
  sprite_add_from_surface(global.link_spr_rod_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4-5
  repeat (2) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite(global.link_spr_rod_right, 2, 9, 21);
    sprite_add_from_surface(global.link_spr_rod_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_rod_right, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_rod_right, 16, spritespeed_framespersecond);

  #endregion

  #region Left

  _spr_w = 18;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_ext(global.link_spr_rod_right, 0, 9, 21, -1, 1, 0, c_white, 1);
  global.link_spr_rod_left = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 21);

  for (var i = 1; i < sprite_get_number(global.link_spr_rod_right); i++) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite_ext(global.link_spr_rod_right, i, 9, 21, -1, 1, 0, c_white, 1);
    sprite_add_from_surface(global.link_spr_rod_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_rod_left, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_rod_left, 16, spritespeed_framespersecond);

  #endregion
}

/// @function link_sprites_build_powder(_sprite_sheet)
/// @desc Builds the magic powder sprites for each direction.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_powder(_sprite_sheet) {
  #region Down

  var _spr_w = 16;
  var _spr_h = 24;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 80, 16, 24, 0, 0);
  global.link_spr_powder_down = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 96, 32, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 1); // Source head
  sprite_add_from_surface(global.link_spr_powder_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 48, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 48, 0, 16, 16, 0, 1); // Source head
  sprite_add_from_surface(global.link_spr_powder_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 176, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 48, 0, 16, 16, 0, 1); // Source head
  sprite_add_from_surface(global.link_spr_powder_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5-6
  repeat (2) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite(global.link_spr_powder_down, 3, 8, 21);
    sprite_add_from_surface(global.link_spr_powder_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_powder_down, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_powder_down, 12, spritespeed_framespersecond);

  #endregion

  #region Up

  _spr_w = 16;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 16, 80, 16, 24, 0, 0);
  global.link_spr_powder_up = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 16, 48, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, -1); // Source head
  sprite_add_from_surface(global.link_spr_powder_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 48, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, -1); // Source head
  sprite_add_from_surface(global.link_spr_powder_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 176, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_powder_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5-6
  repeat (2) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite(global.link_spr_powder_up, 3, 8, 21);
    sprite_add_from_surface(global.link_spr_powder_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_powder_up, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_powder_up, 12, spritespeed_framespersecond);

  #endregion

  #region Right

  _spr_w = 17;
  _spr_h = 22;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 32, 16, 16, 1, 6); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 0, -1); // Source head
  global.link_spr_powder_right = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 19);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 32, 16, 16, 1, 6); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 0, -1); // Source head
  sprite_add_from_surface(global.link_spr_powder_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 32, 16, 16, 1, 6); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 1, -1); // Source head
  sprite_add_from_surface(global.link_spr_powder_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 80, 32, 16, 16, 1, 6); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 1, -1); // Source head
  sprite_add_from_surface(global.link_spr_powder_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5-6
  repeat (2) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite(global.link_spr_powder_right, 3, 9, 19);
    sprite_add_from_surface(global.link_spr_powder_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_powder_right, false, 2, 1, 5, 16, 20, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_powder_right, 12, spritespeed_framespersecond);

  #endregion

  #region Left

  _spr_w = 17;
  _spr_h = 22;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_ext(global.link_spr_powder_right, 0, 8, 19, -1, 1, 0, c_white, 1);
  global.link_spr_powder_left = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 19);

  for (var i = 1; i < sprite_get_number(global.link_spr_powder_right); i++) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite_ext(global.link_spr_powder_right, i, 8, 19, -1, 1, 0, c_white, 1);
    sprite_add_from_surface(global.link_spr_powder_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_powder_left, false, 2, 0, 5, 15, 20, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_powder_left, 12, spritespeed_framespersecond);

  #endregion
}

/// @function link_sprites_build_hurt(_sprite_sheet)
/// @desc Builds the hurt sprites for each direction.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_hurt(_sprite_sheet) {
  #region Down

  var _spr_w = 16;
  var _spr_h = 24;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 80, _spr_w, _spr_h, 0, 0);
  global.link_spr_hurt_down = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_hurt_down, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_hurt_down, 0, spritespeed_framespersecond);

  #endregion

  #region Up

  _spr_w = 16;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 80, _spr_w, _spr_h, 0, 0);
  global.link_spr_hurt_up = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_hurt_up, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_hurt_up, 0, spritespeed_framespersecond);

  #endregion

  #region Right

  _spr_w = 16;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 80, _spr_w, _spr_h, 0, 0);
  global.link_spr_hurt_right = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_hurt_right, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_hurt_right, 0, spritespeed_framespersecond);

  #endregion

  #region Left

  _spr_w = 16;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_ext(global.link_spr_hurt_right, 0, 8, 21, -1, 1, 0, c_white, 1); // Flip Right sprite Hor
  global.link_spr_hurt_left = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_hurt_left, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_hurt_left, 0, spritespeed_framespersecond);

  #endregion
}

/// @function link_sprites_build_dead(_sprite_sheet)
/// @desc Builds the death sprite.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_dead(_sprite_sheet) {
  var _spr_w = 24;
  var _spr_h = 32;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 88, 144, 16, 16, 0, 8); // body
  draw_sprite_part(_sprite_sheet, 0, 32, 64, 16, 16, 2, 0); // head
  global.link_spr_dead = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 22);

  // 15,22

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(spr_link_dead_fall_hit, 0, 15, 22); // Fall hit effect
  draw_sprite_part(_sprite_sheet, 0, 104, 144, 24, 16, 0, 7);
  sprite_add_from_surface(global.link_spr_dead, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 104, 144, 24, 16, 0, 7);
  sprite_add_from_surface(global.link_spr_dead, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_set_speed(global.link_spr_dead, 12, spritespeed_framespersecond);
}

/// @function link_sprites_build_fall(_sprite_sheet)
/// @desc Builds the sprite for falling into a hole.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_fall(_sprite_sheet) {
  var _spr_w = 24;
  var _spr_h = 24;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 104, 24, 24, 0, 0);
  global.link_spr_falling = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 12, 12);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 80, 64, 16, 16, 4, 4);
  sprite_add_from_surface(global.link_spr_falling, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 96, 64, 16, 16, 4, 4);
  sprite_add_from_surface(global.link_spr_falling, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 72, 112, 8, 8, 8, 8);
  sprite_add_from_surface(global.link_spr_falling, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 72, 120, 8, 8, 8, 8);
  sprite_add_from_surface(global.link_spr_falling, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 6
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 72, 104, 8, 8, 8, 8);
  sprite_add_from_surface(global.link_spr_falling, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_set_speed(global.link_spr_falling, 6, spritespeed_framespersecond);
}

/// @function link_sprites_build_shock(_sprite_sheet)
/// @desc Builds the sprite for being electrocuted.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_shock(_sprite_sheet) {
  var _spr_w = 16;
  var _spr_h = 24;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 296, _spr_w, _spr_h, 0, 0);
  global.link_spr_shock = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 272, _spr_w, _spr_h, 0, 0);
  sprite_add_from_surface(global.link_spr_shock, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 296, _spr_w, _spr_h, 0, 0);
  sprite_add_from_surface(global.link_spr_shock, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 272, _spr_w, _spr_h, 0, 0);
  sprite_add_from_surface(global.link_spr_shock, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_shock, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_shock, 12, spritespeed_framespersecond);
}

/// @function link_sprites_build_star(_sprite_sheet)
/// @desc Builds the sprite for the star power-up.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_star(_sprite_sheet) {
  var _spr_w = 18;
  var _spr_h = 24;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  // Frame 1 Down 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 240, 16, 16, 1, 8); // body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 1, 0); // head
  global.link_spr_star = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 21);

  // Frame 2 Down 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_star, 0, 9, 21);
  sprite_add_from_surface(global.link_spr_star, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3 Left 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 16, 16, 16, 17, 8, -1, 1, c_white, 1); // body
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 0, 16, 16, 18, 0, -1, 1, c_white, 1); // Head
  sprite_add_from_surface(global.link_spr_star, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4 Left 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_star, 2, 9, 21);
  sprite_add_from_surface(global.link_spr_star, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5 Up 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 240, 16, 16, 1, 8); // body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 1, 0); // Head
  sprite_add_from_surface(global.link_spr_star, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 6 Up 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_star, 4, 9, 21);
  sprite_add_from_surface(global.link_spr_star, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 7 Right 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_ext(global.link_spr_star, 2, 9, 21, -1, 1, 0, c_white, 1); // Head
  sprite_add_from_surface(global.link_spr_star, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 8 Right 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_star, 6, 9, 21);
  sprite_add_from_surface(global.link_spr_star, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_star, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_star, 32, spritespeed_framespersecond);
}

/// @function link_sprites_build_stand_charge(_sprite_sheet)
/// @desc Builds the sprites for standing with a charged sword, for each direction.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_stand_charge(_sprite_sheet) {
  #region Stand Sword Spin Charge Down

  var _spr_w = 16;
  var _spr_h = 24;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 192, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 0); // Source head
  global.link_spr_stand_sword_charge_down = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_stand_sword_charge_down, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_stand_sword_charge_down, 0, spritespeed_framespersecond);

  #endregion

  #region Stand Sword Spin Charge Up

  _spr_w = 16;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 192, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 0); // Source head
  global.link_spr_stand_sword_charge_up = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_stand_sword_charge_up, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_stand_sword_charge_up, 0, spritespeed_framespersecond);

  #endregion

  #region Stand Sword Spin Charge Right

  _spr_w = 18;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 96, 192, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 0, 0); // Source head
  global.link_spr_stand_sword_charge_right = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 21);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_set_speed(global.link_spr_stand_sword_charge_right, 0, spritespeed_framespersecond);
  sprite_collision_mask(global.link_spr_stand_sword_charge_right, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);

  #endregion

  #region Stand Sword Spin Charge Left

  _spr_w = 18;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_ext(global.link_spr_stand_sword_charge_right, 0, 9, 21, -1, 1, 0, c_white, 1); // Flip Right sprite Hor
  global.link_spr_stand_sword_charge_left = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 21);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_stand_sword_charge_left, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_stand_sword_charge_left, 0, spritespeed_framespersecond);

  #endregion
}

/// @function link_sprites_build_walk_charge(_sprite_sheet)
/// @desc Builds the sprites for walking with a charged sword, for each direction.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_walk_charge(_sprite_sheet) {
  #region Walk Spin Charge Down

  var _spr_w = 16;
  var _spr_h = 24;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 16, 192, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 1); // Source head
  global.link_spr_walk_sword_charge_down = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 192, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 2); // Source head
  sprite_add_from_surface(global.link_spr_walk_sword_charge_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 192, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_walk_sword_charge_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 432, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 1); // Source head
  sprite_add_from_surface(global.link_spr_walk_sword_charge_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 432, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 2); // Source head
  sprite_add_from_surface(global.link_spr_walk_sword_charge_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 6
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 192, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_walk_sword_charge_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_walk_sword_charge_down, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_walk_sword_charge_down, 12, spritespeed_framespersecond);

  #endregion

  #region Walk Spin Charge Up

  _spr_w = 16;
  _spr_h = 24;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 192, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 1); // Source head
  global.link_spr_walk_sword_charge_up = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 80, 192, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 2); // Source head
  sprite_add_from_surface(global.link_spr_walk_sword_charge_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 192, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_walk_sword_charge_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 64, 192, 16, 16, 16, 8, -1, 1, c_white, 1); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 1); // Source head
  sprite_add_from_surface(global.link_spr_walk_sword_charge_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 80, 192, 16, 16, 16, 8, -1, 1, c_white, 1); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 2); // Source head
  sprite_add_from_surface(global.link_spr_walk_sword_charge_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 6
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 48, 192, 16, 16, 16, 8, -1, 1, c_white, 1); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_walk_sword_charge_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_walk_sword_charge_up, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_walk_sword_charge_up, 12, spritespeed_framespersecond);

  #endregion

  #region Walk Spin Charge Right

  _spr_w = 18;
  _spr_h = 24;
  var _orig_x = 9;
  var _orig_y = 21;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 16, 336, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 0, 1); // Source head
  global.link_spr_walk_sword_charge_right = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, _orig_x, _orig_y);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 112, 192, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 0, 2); // Source head
  sprite_add_from_surface(global.link_spr_walk_sword_charge_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 96, 192, 16, 16, 1, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_walk_sword_charge_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_walk_sword_charge_right, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_walk_sword_charge_right, 12, spritespeed_framespersecond);

  #endregion

  #region Walk Spin Charge Left

  _spr_w = 18;
  _spr_h = 24;
  _orig_x = 9;
  _orig_y = 21;
  _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_ext(global.link_spr_walk_sword_charge_right, 0, _orig_x, _orig_y, -1, 1, 0, c_white, 1); // Flip right sprite hor
  global.link_spr_walk_sword_charge_left = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, _orig_x, _orig_y);

  for (var _frame = 1; _frame < 3; _frame++) {
    draw_clear_alpha(c_black, 0.0);
    draw_sprite_ext(global.link_spr_walk_sword_charge_right, _frame, _orig_x, _orig_y, -1, 1, 0, c_white, 1); // Flip right sprite hor
    sprite_add_from_surface(global.link_spr_walk_sword_charge_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_walk_sword_charge_left, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_walk_sword_charge_left, 12, spritespeed_framespersecond);

  #endregion
}

/// @function link_sprites_build_spin_down(_sprite_sheet)
/// @desc Builds the spin attack sprite that starts facing down.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_spin_down(_sprite_sheet) {
  var _spr_w = 18;
  var _spr_h = 24;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  // Frame 0 Wind 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 96, 32, 16, 16, 17, 8, -1, 1, c_white, 1); // body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 1, 1); // head
  global.link_spr_sword_spin_down = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 21);

  // Frame 1 Wind 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 80, 16, 24, 17, 0, -1, 1, c_white, 1); // body
  sprite_add_from_surface(global.link_spr_sword_spin_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 2 Wind 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_down, 1, 9, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3 Wind 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_down, 0, 9, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4 Down 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 240, 16, 16, 1, 8); // body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 1, 0); // head
  sprite_add_from_surface(global.link_spr_sword_spin_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5 Down 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_down, 4, 9, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 6 Left 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 16, 16, 16, 17, 8, -1, 1, c_white, 1); // body
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 0, 16, 16, 18, 0, -1, 1, c_white, 1); // Head
  sprite_add_from_surface(global.link_spr_sword_spin_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 7 Left 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_down, 6, 9, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 8 Up 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 240, 16, 16, 1, 8); // body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 1, 0); // Head
  sprite_add_from_surface(global.link_spr_sword_spin_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 9 Up 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_down, 8, 9, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 10 Right 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_ext(global.link_spr_sword_spin_down, 6, 9, 21, -1, 1, 0, c_white, 1);
  sprite_add_from_surface(global.link_spr_sword_spin_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 11 Right 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_down, 10, 9, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 12 Wind 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_down, 0, 9, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_down, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_sword_spin_down, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_sword_spin_down, 32, spritespeed_framespersecond);
}

/// @function link_sprites_build_spin_up(_sprite_sheet)
/// @desc Builds the spin attack sprite that starts facing up.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_spin_up(_sprite_sheet) {
  var _spr_w = 18;
  var _spr_h = 24;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  // Frame 0 Wind 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 16, 48, 16, 16, 17, 8, -1, 1, c_white, 1); // body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 1, 0); // head
  global.link_spr_sword_spin_up = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 21);

  // Frame 1 Wind 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 16, 80, 16, 24, 17, 0, -1, 1, c_white, 1); // body
  sprite_add_from_surface(global.link_spr_sword_spin_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 2 Wind 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_up, 1, 9, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3 Wind 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_up, 0, 9, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4 Up 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 240, 16, 16, 1, 8); // body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 1, 0); // Head
  sprite_add_from_surface(global.link_spr_sword_spin_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5 Up 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_up, 4, 9, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 6 Right 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 16, 16, 16, 1, 8); // body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 0, 0); // Head
  sprite_add_from_surface(global.link_spr_sword_spin_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 7 Right 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_up, 6, 9, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 8 Down 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 240, 16, 16, 1, 8); // body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 1, 0); // head
  sprite_add_from_surface(global.link_spr_sword_spin_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 9 Down 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_up, 8, 9, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 10 Left 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 16, 16, 16, 17, 8, -1, 1, c_white, 1); // body
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 0, 16, 16, 18, 0, -1, 1, c_white, 1); // Head
  sprite_add_from_surface(global.link_spr_sword_spin_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 11 Left 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_up, 10, 9, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 12 Wind 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_up, 0, 9, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_up, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_sword_spin_up, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_sword_spin_up, 32, spritespeed_framespersecond);
}

/// @function link_sprites_build_spin_right(_sprite_sheet)
/// @desc Builds the spin attack sprite that starts facing right.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_spin_right(_sprite_sheet) {
  var _spr_w = 19;
  var _spr_h = 24;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  // Frame 0 Wind 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 128, 16, 16, 2, 8); // body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 1, 0); // head
  global.link_spr_sword_spin_right = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 10, 21);

  // Frame 1 Wind 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 16, 240, 16, 16, 1, 8); // body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 0, 0); // head
  sprite_add_from_surface(global.link_spr_sword_spin_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 2 Wind 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_right, 1, 10, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3 Wind 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_right, 0, 10, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4 Right 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 16, 16, 16, 2, 8); // body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 1, 0); // Head
  sprite_add_from_surface(global.link_spr_sword_spin_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5 Right 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_right, 4, 10, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 6 Down 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 240, 16, 16, 2, 8); // body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 2, 0); // head
  sprite_add_from_surface(global.link_spr_sword_spin_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 7 Down 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_right, 6, 10, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 8 Left 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_ext(global.link_spr_sword_spin_right, 4, 10, 21, -1, 1, 0, c_white, 1);
  sprite_add_from_surface(global.link_spr_sword_spin_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 9 Left 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_right, 8, 10, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 10 Up 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 240, 16, 16, 2, 8); // body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 2, 0); // Head
  sprite_add_from_surface(global.link_spr_sword_spin_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 11 Up 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_right, 10, 10, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 12
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_right, 0, 10, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_right, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_sword_spin_right, false, 2, 2, 7, 17, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_sword_spin_right, 32, spritespeed_framespersecond);
}

/// @function link_sprites_build_spin_left(_sprite_sheet)
/// @desc Builds the spin attack sprite that starts facing left.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_spin_left(_sprite_sheet) {
  var _spr_w = 19;
  var _spr_h = 24;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  // Frame 0 Wind 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 16, 128, 16, 16, 1, 8); // body
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 0, 16, 16, 18, 0, -1, 1, c_white, 1); // head
  global.link_spr_sword_spin_left = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 9, 21);

  // Frame 1 Wind 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 128, 16, 16, 2, 8); // body
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 0, 16, 16, 19, 0, -1, 1, c_white, 1); // head
  sprite_add_from_surface(global.link_spr_sword_spin_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 2 Wind 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_left, 1, 9, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3 Wind 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_left, 0, 9, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4 Left 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 16, 16, 16, 17, 8, -1, 1, c_white, 1); // body
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 0, 16, 16, 18, 0, -1, 1, c_white, 1); // Head
  sprite_add_from_surface(global.link_spr_sword_spin_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5 Left 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_left, 4, 9, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 6 Up 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 240, 16, 16, 1, 8); // body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 1, 0); // Head
  sprite_add_from_surface(global.link_spr_sword_spin_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 7 Up 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_left, 6, 9, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 8 Right 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_ext(global.link_spr_sword_spin_left, 4, 9, 21, -1, 1, 0, c_white, 1);
  sprite_add_from_surface(global.link_spr_sword_spin_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 9 Right 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_left, 8, 9, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 10 Down 1
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 240, 16, 16, 1, 8); // body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 1, 0); // head
  sprite_add_from_surface(global.link_spr_sword_spin_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 11 Down 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_left, 10, 9, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 12
  draw_clear_alpha(c_black, 0.0);
  draw_sprite(global.link_spr_sword_spin_left, 0, 9, 21);
  sprite_add_from_surface(global.link_spr_sword_spin_left, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_sword_spin_left, false, 2, 1, 7, 16, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_sword_spin_left, 32, spritespeed_framespersecond);
}

/// @function link_sprites_build_hold_item(_sprite_sheet)
/// @desc Builds the sprite for holding up a new item.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_hold_item(_sprite_sheet) {
  var _spr_w = 16;
  var _spr_h = 24;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 176, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 176, 16, 16, 0, 0); // Source head
  global.link_spr_holding_item = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_holding_item, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_holding_item, 0, spritespeed_framespersecond);
}

/// @function link_sprites_build_hold_triforce(_sprite_sheet)
/// @desc Builds the sprite for holding up the Triforce in the ending.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_hold_triforce(_sprite_sheet) {
  var _spr_w = 16;
  var _spr_h = 24;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 432, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 400, 16, 16, 0, 0); // Source head
  global.link_spr_holding_item2 = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_holding_item2, false, 2, 0, 7, 15, 22, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_holding_item2, 0, spritespeed_framespersecond);
}

/// @function link_sprites_build_descend_top1(_sprite_sheet)
/// @desc Builds the first half of walking down stairs at the top of the screen.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_descend_top1(_sprite_sheet) {
  var _spr_w = 16;
  var _spr_h = 16;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 16, 32, 16, 16, 0, 2); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, -6); // Source head
  global.link_spr_descending_top1 = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 15);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 80, 336, 16, 16, 0, 0); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, -7); // Source head
  sprite_add_from_surface(global.link_spr_descending_top1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 96, 336, 16, 16, 0, -1); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, -7); // Source head
  sprite_add_from_surface(global.link_spr_descending_top1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 16, 32, 16, 16, 0, 0); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, -8); // Source head
  sprite_add_from_surface(global.link_spr_descending_top1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 48, 16, 16, 0, -1); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, -8); // Source head
  sprite_add_from_surface(global.link_spr_descending_top1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 6
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 80, 192, 16, 16, 0 + 16, -3, -1, 1, c_white, 1); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, -9); // Source head
  sprite_add_from_surface(global.link_spr_descending_top1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 7
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 64, 384, 16, 16, -2 + 16, -2, -1, 1, c_white, 1); // Source body
  draw_sprite_part_ext(_sprite_sheet, 0, 16, 368, 16, 16, -2 + 16, -10, -1, 1, c_white, 1); // Source head
  sprite_add_from_surface(global.link_spr_descending_top1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 8
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 48, 384, 16, 16, -2 + 16, -2, -1, 1, c_white, 1); // Source body
  draw_sprite_part_ext(_sprite_sheet, 0, 16, 368, 16, 16, -2 + 16, -11, -1, 1, c_white, 1); // Source head
  sprite_add_from_surface(global.link_spr_descending_top1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 9
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 80, 384, 16, 16, -3 + 16, -4, -1, 1, c_white, 1); // Source body
  draw_sprite_part_ext(_sprite_sheet, 0, 16, 368, 16, 16, -3 + 16, -11, -1, 1, c_white, 1); // Source head
  sprite_add_from_surface(global.link_spr_descending_top1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 10
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 48, 384, 16, 16, -4 + 16, -1, -1, 1, c_white, 1); // Source body
  draw_sprite_part_ext(_sprite_sheet, 0, 16, 368, 16, 16, -4 + 16, -10, -1, 1, c_white, 1); // Source head
  sprite_add_from_surface(global.link_spr_descending_top1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 11
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 64, 384, 16, 16, -4 + 16, -3, -1, 1, c_white, 1); // Source body
  draw_sprite_part_ext(_sprite_sheet, 0, 16, 368, 16, 16, -4 + 16, -11, -1, 1, c_white, 1); // Source head
  sprite_add_from_surface(global.link_spr_descending_top1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 12
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 48, 384, 16, 16, -5 + 16, -2, -1, 1, c_white, 1); // Source body
  draw_sprite_part_ext(_sprite_sheet, 0, 16, 368, 16, 16, -5 + 16, -11, -1, 1, c_white, 1); // Source head
  sprite_add_from_surface(global.link_spr_descending_top1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 13
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 80, 384, 16, 16, -7 + 16, -4, -1, 1, c_white, 1); // Source body
  draw_sprite_part_ext(_sprite_sheet, 0, 16, 368, 16, 16, -7 + 16, -11, -1, 1, c_white, 1); // Source head
  sprite_add_from_surface(global.link_spr_descending_top1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 14
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 16, 16, 16, -7 + 16, -2, -1, 1, c_white, 1); // Source body
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 0, 16, 16, -6 + 16, -10, -1, 1, c_white, 1); // Source head
  sprite_add_from_surface(global.link_spr_descending_top1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 15
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 16, 336, 16, 16, -8 + 16, -3, -1, 1, c_white, 1); // Source body
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 0, 16, 16, -7 + 16, -10, -1, 1, c_white, 1); // Source head
  sprite_add_from_surface(global.link_spr_descending_top1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 16
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 32, 336, 16, 16, -9 + 16, -3, -1, 1, c_white, 1); // Source body
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 0, 16, 16, -8 + 16, -9, -1, 1, c_white, 1); // Source head
  sprite_add_from_surface(global.link_spr_descending_top1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 17
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 16, 336, 16, 16, -10 + 16, -3, -1, 1, c_white, 1); // Source body
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 0, 16, 16, -9 + 16, -10, -1, 1, c_white, 1); // Source head
  sprite_add_from_surface(global.link_spr_descending_top1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 18
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 16, 16, 16, -10 + 16, -1, -1, 1, c_white, 1); // Source body
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 0, 16, 16, -9 + 16, -9, -1, 1, c_white, 1); // Source head
  sprite_add_from_surface(global.link_spr_descending_top1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 19
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 16, 336, 16, 16, -11 + 16, -2, -1, 1, c_white, 1); // Source body
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 0, 16, 16, -10 + 16, -9, -1, 1, c_white, 1); // Source head
  sprite_add_from_surface(global.link_spr_descending_top1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 20
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 32, 336, 16, 16, -13 + 16, -2, -1, 1, c_white, 1); // Source body
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 0, 16, 16, -12 + 16, -8, -1, 1, c_white, 1); // Source head
  sprite_add_from_surface(global.link_spr_descending_top1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 21-22 (blank frames since last frame visible during loading)
  draw_clear_alpha(c_black, 0.0);
  sprite_add_from_surface(global.link_spr_descending_top1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  draw_clear_alpha(c_black, 0.0);
  sprite_add_from_surface(global.link_spr_descending_top1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_descending_top1, false, 0, 0, 0, 15, 14, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_descending_top1, 12, spritespeed_framespersecond);
}

/// @function link_sprites_build_descend_top2(_sprite_sheet)
/// @desc Builds the second half of walking down stairs at the top of the screen.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_descend_top2(_sprite_sheet) {
  var _spr_w = 16;
  var _spr_h = 16;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  // Frame 1-4
  draw_clear_alpha(c_black, 0.0);
  global.link_spr_descending_top2 = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 15);
  repeat (3)
    sprite_add_from_surface(global.link_spr_descending_top2, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 16, 336, 16, 16, 8 + 16, -11, -1, 1, c_white, 1); // Source body
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 0, 16, 16, 7 + 16, -18, -1, 1, c_white, 1); // Source head
  sprite_add_from_surface(global.link_spr_descending_top2, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 6
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 32, 336, 16, 16, 7 + 16, -10, -1, 1, c_white, 1); // Source body
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 0, 16, 16, 8 + 16, -16, -1, 1, c_white, 1); // Source head
  sprite_add_from_surface(global.link_spr_descending_top2, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 7
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 16, 384, 16, 16, 5 + 16, -8, -1, 1, c_white, 1); // Source body
  draw_sprite_part_ext(_sprite_sheet, 0, 212, 16, 16, 16, 5 + 16, -16, -1, 1, c_white, 1); // Source head
  sprite_add_from_surface(global.link_spr_descending_top2, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 8
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 384, 16, 16, 4 + 16, -7, -1, 1, c_white, 1); // Source body
  draw_sprite_part_ext(_sprite_sheet, 0, 212, 16, 16, 16, 4 + 16, -16, -1, 1, c_white, 1); // Source head
  sprite_add_from_surface(global.link_spr_descending_top2, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 9
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 32, 384, 16, 16, 3 + 16, -7, -1, 1, c_white, 1); // Source body
  draw_sprite_part_ext(_sprite_sheet, 0, 112, 16, 16, 16, 3 + 16, -14, -1, 1, c_white, 1); // Source head
  sprite_add_from_surface(global.link_spr_descending_top2, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 10
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 16, 384, 16, 16, 2 + 16, -5, -1, 1, c_white, 1); // Source body
  draw_sprite_part_ext(_sprite_sheet, 0, 112, 16, 16, 16, 2 + 16, -13, -1, 1, c_white, 1); // Source head
  sprite_add_from_surface(global.link_spr_descending_top2, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 11
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 0, 384, 16, 16, 1 + 16, -3, -1, 1, c_white, 1); // Source body
  draw_sprite_part_ext(_sprite_sheet, 0, 112, 16, 16, 16, 1 + 16, -12, -1, 1, c_white, 1); // Source head
  sprite_add_from_surface(global.link_spr_descending_top2, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 12
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 336, 16, 16, 0, -2); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, -9); // Source head
  sprite_add_from_surface(global.link_spr_descending_top2, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 13
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 336, 16, 16, 0, -2); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, -8); // Source head
  sprite_add_from_surface(global.link_spr_descending_top2, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_descending_top2, false, 0, 0, 0, 15, 13, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_descending_top2, 12, spritespeed_framespersecond);
}

/// @function link_sprites_build_descend_bottom1(_sprite_sheet)
/// @desc Builds the first half of walking down stairs at the bottom of the screen.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_descend_bottom1(_sprite_sheet) {
  var _spr_w = 16;
  var _spr_h = 32;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 16, 16, 16, 0, 7); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, -1); // Source head
  global.link_spr_descending_bottom1 = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 19);

  // Frame 2
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 336, 16, 16, 0, 7); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 3
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 336, 16, 16, 0, 7); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 1); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 16, 16, 16, 0, 11); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 3); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 48, 336, 16, 16, 0 + 16, 11, -1, 1, c_white, 1); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 4); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 6
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part_ext(_sprite_sheet, 0, 64, 336, 16, 16, 0 + 16, 11, -1, 1, c_white, 1); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 5); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 7
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 384, 16, 16, 0, 15); // Source body
  draw_sprite_part(_sprite_sheet, 0, 112, 16, 16, 16, 0, 6); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 8
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 16, 384, 16, 16, 1, 16); // Source body
  draw_sprite_part(_sprite_sheet, 0, 112, 16, 16, 16, 1, 8); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 9
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 384, 16, 16, 1, 18); // Source body
  draw_sprite_part(_sprite_sheet, 0, 112, 16, 16, 16, 1, 9); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 10
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 384, 16, 16, 2, 18); // Source body
  draw_sprite_part(_sprite_sheet, 0, 112, 16, 16, 16, 2, 11); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 11
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 384, 16, 16, 3, 21); // Source body
  draw_sprite_part(_sprite_sheet, 0, 112, 16, 16, 16, 3, 12); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 12
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 16, 384, 16, 16, 4, 22); // Source body
  draw_sprite_part(_sprite_sheet, 0, 112, 16, 16, 16, 4, 14); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 13
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 384, 16, 16, 6, 23); // Source body
  draw_sprite_part(_sprite_sheet, 0, 112, 16, 16, 16, 6, 14); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 14
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 32, 336, 16, 16, 7, 22); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 6, 16); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 15
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 16, 16, 16, 8, 25); // Source body
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 7, 17); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 16
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 8, 18); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 17
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 9, 18); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 18
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 10, 19); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 19
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 11, 20); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 20
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 0, 0, 16, 16, 13, 20); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 21-22 (blank frames since last frame visible during loading)
  draw_clear_alpha(c_black, 0.0);
  sprite_add_from_surface(global.link_spr_descending_bottom1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  draw_clear_alpha(c_black, 0.0);
  sprite_add_from_surface(global.link_spr_descending_bottom1, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_descending_bottom1, false, 0, 0, 0, 15, 14, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_descending_bottom1, 12, spritespeed_framespersecond);
}

/// @function link_sprites_build_descend_bottom2(_sprite_sheet)
/// @desc Builds the second half of walking down stairs at the bottom of the screen.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_descend_bottom2(_sprite_sheet) {
  var _spr_w = 16;
  var _spr_h = 21;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  // Frame 1-3
  draw_clear_alpha(c_black, 0.0);
  global.link_spr_descending_bottom2 = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 20);
  repeat (2)
    sprite_add_from_surface(global.link_spr_descending_bottom2, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 4
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 16, 368, 16, 16, -12, 4); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom2, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 5
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 384, 16, 16, -11, 13); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 368, 16, 16, -11, 4); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom2, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 6
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 80, 384, 16, 16, -10, 10); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 368, 16, 16, -10, 3); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom2, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 7
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 384, 16, 16, -8, 11); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 368, 16, 16, -8, 3); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom2, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 8
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 384, 16, 16, -8, 11); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 368, 16, 16, -8, 3); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom2, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 9
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 80, 384, 16, 16, -5, 9); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 368, 16, 16, -5, 2); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom2, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 10
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 384, 16, 16, -3, 10); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 368, 16, 16, -3, 2); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom2, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 11
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 64, 384, 16, 16, -1, 9); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 368, 16, 16, -1, 3); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom2, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 12
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 80, 336, 16, 16, 0, 7); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, 0); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom2, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  // Frame 13
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 96, 336, 16, 16, 0, 5); // Source body
  draw_sprite_part(_sprite_sheet, 0, 32, 0, 16, 16, 0, -1); // Source head
  sprite_add_from_surface(global.link_spr_descending_bottom2, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_descending_bottom2, false, 0, 0, 0, 15, 13, bboxkind_rectangular, 0);
  sprite_set_speed(global.link_spr_descending_bottom2, 12, spritespeed_framespersecond);
}

/// @function link_sprites_build_dungeon_icon(_sprite_sheet)
/// @desc Builds the small icon used on the dungeon progress bar.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_dungeon_icon(_sprite_sheet) {
  var _spr_w = 16;
  var _spr_h = 16;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 112, 160, 16, 16, 0, 0);
  global.link_spr_dungeon_icon = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_dungeon_icon, false, 0, 0, 7, 15, 22, bboxkind_rectangular, 0);
}

/// @function link_sprites_build_map_icon(_sprite_sheet)
/// @desc Builds the head icon used on the map.
/// @param {Asset.GMSprite} _sprite_sheet Sheet of the character the sprites are cut from
function link_sprites_build_map_icon(_sprite_sheet) {
  var _spr_w = 16;
  var _spr_h = 16;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 0);
  global.link_spr_map_icon = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 8, 21);

  surface_reset_target();
  surface_free(_spr_surface);

  sprite_collision_mask(global.link_spr_map_icon, false, 0, 0, 7, 15, 22, bboxkind_rectangular, 0);
}
