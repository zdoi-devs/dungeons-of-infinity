/// @description obj_enemy_guru_bar Begin Step Event

if (setup && guru_count > 0) {
  // Check if outter guru is close to a door or warp dest. If so increase angle until it's not

  var _angle_try_inc = 20;
  var _angle_tries = 360 / _angle_try_inc;
  var _outter_guru_index = guru_count - 1;

  for (var i = 0; i < _angle_tries; i++) {
    var _update_angle = false;
    with (guru_inst[_outter_guru_index]) {
      if (distance_to_object(obj_door) < 32 || distance_to_point(global.level.Rooms[room_index].warp_dest_x, global.level.Rooms[room_index].warp_dest_y) < 32) {
        _update_angle = true;
      }
    }

    if (_update_angle) {
      angle += _angle_try_inc;
      gurus_update();
    } else {
      break;
    }
  }

  setup = false;
}
