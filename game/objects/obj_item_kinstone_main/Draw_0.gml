/// @description obj_item_kinstone_main Draw Event

if (state == KINSTONE_STATE.TREASURE_POOF || state == KINSTONE_STATE.TREASURE_LIGHT || state == KINSTONE_STATE.FUSE_DONE)
  exit;

if (state == KINSTONE_STATE.FUSE || state == KINSTONE_STATE.FUSE_MERGE || state == KINSTONE_STATE.TREASURE_DROP) {
  if (!merge_connected)
    draw_sprite(spr_shadow_large, 0, base_x_other, base_y_other);
  draw_sprite(spr_item_kinstone, image_index, base_x_other, sprite_y_other);
}

if (state == KINSTONE_STATE.TREASURE_DROP || merge_connected) {
  draw_sprite(spr_shadow_large, 0, base_x - 3, base_y);
} else {
  draw_sprite(spr_shadow_large, 0, base_x, base_y);
}

draw_sprite(sprite_index, image_index, base_x, sprite_y);
