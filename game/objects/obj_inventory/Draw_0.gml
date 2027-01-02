/// @description obj_inventory Draw Event

// Darken the room behind the inventory
draw_set_alpha(global.inventory.Bags[INVENTORY_BAG.MAIN].Position / 2.2);
draw_set_color(c_black);
draw_rectangle(obj_camera.X, obj_camera.Y, obj_camera.X + CAM_W - 1, obj_camera.Y + CAM_H - 1, false);
draw_set_color(c_white);
draw_set_alpha(1);

inventory_draw_bags();

// Item menu: every action in grey, then the possible ones over it in white
draw_set_alpha(global.inventory.Bags[INVENTORY_BAG.MAIN].Position);
draw_set_halign(fa_left);
draw_set_font(global.font_small);
draw_set_color(c_dkgrey);
draw_text(menu_x, menu_text_y, menu_str);
draw_set_color(c_white);

if (menu_enable) {
  for (var i = 0; i < menu_items; i++) {
    if (menu_item_enabled[i])
      draw_text(menu_x + menu_item_pos[i], menu_text_y, menu_item_labels[i]);
  }

  draw_sprite_stretched(spr_inventory_selection, 0, menu_x + menu_item_pos[menu_selection_index] - 2, menu_text_y - 2, menu_item_w[menu_selection_index] + 3, 9);
}

if (instance_exists(obj_dialogue_box) || db_init || db_started) {
  draw_set_alpha(1);
  exit;
}

// Curse window. It is in the same place as the dialogue box, so only one of them is shown
if (global.cursed) {
  var _curse_x = obj_camera.X + global.inventory.CurseBox_X;
  var _curse_y = obj_camera.Y + global.inventory.CurseBox_Y;

  var _text_x = _curse_x + (DIALOGUE_BOX_W_CURSE / 2);

  draw_sprite_stretched(spr_hud_window_curse, 0, _curse_x, _curse_y, DIALOGUE_BOX_W_CURSE, DIALOGUE_BOX_H_CURSE);

  draw_set_color(#E00000); // red
  draw_set_font(global.font_small);
  draw_set_halign(fa_center);
  draw_text(_text_x, _curse_y + 12, text_get("curse.inventory.title"));

  draw_set_color(c_white);
  draw_text(_text_x, _curse_y + 24, text_get("curse.inventory.effect", [string_upper(string_replace(global.curse_effect_str, "\\", " "))]));
  draw_text(_text_x, _curse_y + 34, text_get("curse.inventory.task", [string_upper(string_replace(global.curse_task_str, "\\", " ")), global.curse_task_count]));

  draw_set_halign(fa_left);
}

draw_set_alpha(1);
