/// @description obj_enemy_helmasaur Step Event

event_inherited();

if (alttp_logic)
  enemy_recoil_link();

if (knock_back_done || pushback_done || stun_done) {
  enemy_update_state(ENEMY_STATE.WALKING);
  if (!alttp_logic)
    alarm[1] = 1;
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.WALKING:
    if (alttp_logic) {
      helmasaur_step_alttp();
      break;
    }

    var _speed = (obj_link.cape || obj_link.in_door_full ? 0 : travel_speed);
    var _rotate_speed = (obj_link.cape ? 0 : rotate_speed);

    var _angle_diff = angle_difference(charge_angle, angle);
    angle = (angle + (_rotate_speed * sign(_angle_diff))) mod 360;
    if (angle < 0)
      angle += 360;

    vx = lengthdir_x(_speed, angle);
    vy = lengthdir_y(_speed, angle);

    break;
}
