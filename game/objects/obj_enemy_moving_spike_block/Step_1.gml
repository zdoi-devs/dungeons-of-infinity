/// @description obj_enemy_moving_spike_block Begin Step Event

if (setup) {
  var _dir = (W > 16 ? HORIZONTAL : VERTICAL);

  switch (_dir) {
    case HORIZONTAL:

      var _tile_w = W / 8;
      x += (irandom(_tile_w - 2) * 8);
      vx = travel_speed;

      break;

    case VERTICAL:

      var _tile_h = H / 8;
      obj_set_y(y + (irandom(_tile_h - 2) * 8));
      vy = travel_speed;

      break;
  }

  setup = false;
}
