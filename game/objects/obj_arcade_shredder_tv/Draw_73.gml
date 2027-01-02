/// @description obj_arcade_shredder_tv Draw End Event

if (state != ARCADE_STATE.UN_USED) {
  // First copy the game surface on the arcade VP, then switch surface to arcade VP to draw anything that's an over-lay.

  surface_copy_part(global.arcade_vp_surface, 0, 0, game_surface, 0, 0, cam_w, cam_h);

  surface_set_target(global.arcade_vp_surface);

  draw_sprite(spr_shredder_tv_face, animation_frame_face, 50, 48);
  draw_sprite(spr_shredder_tv_mask, animation_frame_mask, 48, 53 + animation_frame_mask);

  if (animation_index >= 4) {
    draw_sprite(spr_shredder_tv_hand, 0, (animation_index >= 8 ? -4 : 0), 80);
  }
  surface_reset_target();
}
