/// @description obj_shop_keeper Draw Event

pixel_render_dim(true, true, false, noone, 0, false, []);

draw_self();

if (shop_type == SHOP_TYPES.VARIOUS && sold_out) {
  draw_sprite(spr_shadow_sign, 0, x, sign_y);
  draw_sprite(spr_sold_out, 0, x, sign_y);
}

shader_reset();
