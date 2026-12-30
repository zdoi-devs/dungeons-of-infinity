/// @description obj_inventory_full Draw Event

if (obj_link.state == LINK_STATE.TREASURE_OPENING)
  exit;

draw_sprite_stretched(spr_window_inventory_full, 0, X, Y, W, H);
draw_set_font(global.font_small);
draw_set_halign(fa_center);
draw_set_color(#FFFFFF);

if (maxed_out) {
  draw_text(obj_link.x, Y + 4, text_get("inventory_full.maxed"));
  draw_text(obj_link.x, Y + 11, text_get("inventory_full.out"));
} else {
  draw_text(obj_link.x, Y + 4, text_get("inventory_full.inventory"));
  draw_text(obj_link.x, Y + 11, text_get("inventory_full.full"));
}

if (can_consume) {
  draw_text(obj_link.x + 1, Y + 20, text_get("inventory_full.consume"));
} else if (can_pickup) {
  draw_text(obj_link.x + 1, Y + 20, text_get("inventory_full.pickup"));
}

draw_set_halign(fa_left);
