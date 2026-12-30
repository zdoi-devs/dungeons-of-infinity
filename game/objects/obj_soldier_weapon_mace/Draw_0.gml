/// @description obj_soldier_weapon_mace Draw Event

if (global.link_dead)
  exit;

enemy_pixel_render(true, spr_enemy_soldier_palette, soldier_inst.color_index);

for (var i = 1; i < 5; i++) {
  var _chain_dist = i * (spin_dist / 5);
  draw_sprite(spr_soldier_weapon_mace_chain, 0, start_x + lengthdir_x(_chain_dist, spin_angle), start_y + lengthdir_y(_chain_dist, spin_angle));
}
draw_sprite_ext(sprite_index, 0, x, y, 1, 1, 0, c_white, 0.2);

shader_reset();
