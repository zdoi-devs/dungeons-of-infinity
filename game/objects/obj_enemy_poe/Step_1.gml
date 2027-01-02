/// @description obj_enemy_poe Begin Step Event

if (setup) {
  var _frames = irandom(frames);

  while (_frames > 0) {
    poe_update();
    x += vx;
    obj_set_y(y_base + vy);
    _frames--;

    if (_frames <= 0) {
      var _dist_to_door = distance_to_object(obj_door);
      if (_dist_to_door < 48) {
        _frames += irandom(100); // Keep moving poe until away from door
      }
    }
  }

  setup = false;
}
