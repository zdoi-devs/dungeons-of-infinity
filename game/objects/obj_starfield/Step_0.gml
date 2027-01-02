/// @description obj_starfield Step Event

if (init_stars) {
  for (var _layer_index = 0; _layer_index < 3; _layer_index++) {
    repeat ((50 - (_layer_index * 10)) * (room_h / 256)) {
      var _grid_y = ds_grid_height(stars[_layer_index]);
      ds_grid_resize(stars[_layer_index], 2, _grid_y + 1);

      ds_grid_add(stars[_layer_index], 0, _grid_y, x + irandom(255));
      ds_grid_add(stars[_layer_index], 1, _grid_y, y + irandom(room_h));
    }
  }

  init_stars = false;
}

for (var _layer_index = 0; _layer_index < 3; _layer_index++) {
  for (var i = 0; i < ds_grid_height(stars[_layer_index]); i++) {
    stars[_layer_index][# 1, i] += travel_speed[_layer_index];
    if (stars[_layer_index][# 1, i] > y + room_h)
      stars[_layer_index][# 1, i] = y;
  }
}
