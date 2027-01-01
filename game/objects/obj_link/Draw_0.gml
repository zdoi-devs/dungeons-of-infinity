/// @description obj_link Draw Event

if (global.mosaic_do)
  exit;

// The dust of a dash is behind Link when he faces down. It stays visible while he flashes
if (facing == DIR_DOWN || hit_flashing_status)
  link_draw_dash_dust();

if (hit_flashing_status)
  exit;

// How high Link is in the air after running into a wall or a blast. Everything but his shadow is drawn higher
var _z = 0;
if (state == LINK_STATE.DASH_BONK)
  _z = max(0, dash_bonk_z);
else if (state == LINK_STATE.HIT && blast_frames > 0)
  _z = max(0, floor(blast_z));

// Use surface if descending so we can dim the sprite, something we can't do because of the shader
var _link_spr;
if (state == LINK_STATE.DESCENDING) {
  _link_spr = surface_create(sprite_width, sprite_height);
  surface_set_target(_link_spr);
  draw_clear_alpha(c_black, 0.0);
}

link_pixel_render();

if (state != LINK_STATE.DESCENDING && state != LINK_STATE.FALLING && (!in_water || _z > 0)) {
  draw_sprite(spr_shadow_large, 0, x, y);
}

y -= _z;

// Draw certain items in front of link when facing up
if (shield_dir == DIR_UP)
  shield_draw();

if (facing == DIR_UP) {
  switch (state) {
    case LINK_STATE.BOW:
      draw_sprite_ext(bow_sprite, 2, x - 12, y - 8, 1, -1, 0, c_white, 1.0);
      break;
  }
}

draw_set_alpha(0.5);
if (state == LINK_STATE.DESCENDING) {
  draw_sprite(sprite_index, image_index, sprite_xoffset, sprite_yoffset);
} else {
  if (!cape)
    draw_sprite(sprite_index, image_index, x, y);
}
draw_set_alpha(1);

shader_reset();

pixel_render(Lighting, Lighting, false, noone, 0, false, 0);
// Star was affecting in_water color, so seperate render
if (in_water && _z == 0)
  draw_sprite(global.in_water_sprite, global.in_water_img_index, x, y);

shader_reset();

link_pixel_render();

if (shield_dir != DIR_UP)
  shield_draw();

if (facing != DIR_UP) {
  switch (state) {
    case LINK_STATE.BOW:
      switch (image_index) {
        case 0:
          switch (facing) {
            case DIR_LEFT:
              draw_sprite_ext(bow_sprite, 0, x + 5, y - 10, -1, 1, 0, c_white, 1.0);
              break;
            case DIR_RIGHT:
              draw_sprite(bow_sprite, 0, x - 5, y - 10);
              break;
            case DIR_DOWN:
              draw_sprite(bow_sprite, 1, x + 2, y - 12);
              break;
          }
          break;
        default:
          switch (facing) {
            case DIR_LEFT:
              draw_sprite_ext(bow_sprite, 1, x - 4, y - 14, -1, 1, 0, c_white, 1.0);
              break;
            case DIR_RIGHT:
              draw_sprite(bow_sprite, 1, x + 4, y - 14);
              break;
            case DIR_DOWN:
              draw_sprite(bow_sprite, 2, x - 6, y - 7);
              break;
          }

          break;
      }
      break;
  }
}

var _c;
if (state == LINK_STATE.DESCENDING) {
  // Progressively dim the sprite when going down
  surface_reset_target();
  if (descending_phase == 1)
    _c = 255 - (image_index * 10);
  else
    _c = 80 + (image_index * 10);
  // For some reason, the surface is pushed 1 pixel when descending_phase == 1 && descending_location == DIR_BOTTOM, so subtract 1 if that's the case
  draw_surface_ext(_link_spr, x - sprite_xoffset, y - sprite_yoffset - (descending_phase == 1 && descending_location == DIR_BOTTOM ? 1 : 0), 1, 1, 0, make_color_rgb(_c, _c, _c), 1);
  surface_free(_link_spr);
}

shader_reset();

y += _z;

if (facing != DIR_DOWN)
  link_draw_dash_dust();

if (DEBUG) {
  if (global.show_link_mask)
    draw_mask(, 0.5);
}
