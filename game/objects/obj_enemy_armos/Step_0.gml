/// @description obj_enemy_armos Step Event

event_inherited();

if (knock_back_done || stun_done) {
  enemy_update_state(ENEMY_STATE.WALKING);
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.IDLE:
    if (!obj_link.cape && distance_to_object(obj_link) <= 24) {
      enemy_update_state(ENEMY_STATE.WAKE);
    }
    break;

  case ENEMY_STATE.WAKE:
    wake_color_frame = (wake_color_frame + 1) mod 3;
    break;

  case ENEMY_STATE.WALKING:

    var _speed = (obj_link.cape ? 0 : travel_speed);

    var _link_dir = point_direction(x, y, obj_link.x, obj_link.y);
    vx = lengthdir_x(_speed, _link_dir);
    vy = lengthdir_y(_speed, _link_dir);

    if (jump_landed) {
      vz = jump_vz;
      gravity_status = true;
    }

    break;
}
