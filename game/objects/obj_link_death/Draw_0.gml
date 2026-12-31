/// @description obj_link_death Draw Event

if (show_red) {
  draw_set_color(#C60000);
  draw_rectangle(obj_camera.X, obj_camera.Y, obj_camera.X2, obj_camera.Y2, false);
}

if (!fade_to_game) {
  draw_set_color(c_black);
  draw_set_alpha(fade_to_black_alpha);
  draw_rectangle(obj_camera.X, obj_camera.Y, obj_camera.X2, obj_camera.Y2, false);
  draw_set_alpha(1);
}

if (show_menu) {
  draw_set_font(global.font_blue);
  draw_set_halign(fa_left);
  draw_set_color(c_white);

  var _menu_x = obj_camera.X + 92;
  var _menu_y = obj_camera.Y + 128;
  var _selector_x = _menu_x - 20;
  selector_y[0] = _menu_y;
  selector_y[1] = _menu_y + 16;
  selector_y[2] = _menu_y + 32;
  for (var i = 0; i < array_length(menu_text); i++) {
    draw_text(obj_camera.X + 92, obj_camera.Y + 128 + (i * 16), menu_text[i]);
  }

  draw_sprite(spr_menu_selector_active, selector_frame, _selector_x, selector_y[selector_index]);
} else {
  var _tunic_index = max(global.inventory.ItemData[ITEM_CLASS.TUNIC].Index, 0);
  if (revive_link) {
    pixel_render(false, false, obj_link.palette_spr != noone, obj_link.palette_spr, _tunic_index, true, obj_link.star_colors[obj_link.star_color_index]);
    draw_sprite(obj_link.sprite_index, obj_link.image_index, obj_link.x, obj_link.y);
    shader_reset();
  } else {
    if (!fade_to_game) {
      pixel_render(false, false, obj_link.palette_spr != noone, obj_link.palette_spr, _tunic_index, false, 0);
      draw_sprite(obj_link.sprite_index, obj_link.image_index, obj_link.x, obj_link.y);
      shader_reset();
    }
  }
}

if (pendant_ani) {
  draw_sprite(spr_item_pendant, PENDANT.REVIVAL, obj_link.x + 4, pendant_ani_y);
}

if (fade_to_white || fade_to_game) {
  draw_set_color(c_white);
  draw_set_alpha(fade_to_white_alpha);
  draw_rectangle(obj_camera.X, obj_camera.Y, obj_camera.X + CAM_W, obj_camera.Y + CAM_H, false);
  draw_set_alpha(1);
}
