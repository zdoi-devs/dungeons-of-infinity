/// @description obj_starfield Draw Event

for (var _layer_index = 0; _layer_index < 3; _layer_index++) {
  for (var i = 0; i < ds_grid_height(stars[_layer_index]); i++) {
    draw_sprite(spr_starfield_star, _layer_index, stars[_layer_index][# 0, i], stars[_layer_index][# 1, i]);
  }
}
