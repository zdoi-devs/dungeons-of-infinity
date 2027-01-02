/// @description obj_enemy_hoarder Step Event

event_inherited();

if (knock_back_done || stun_done) {
  enemy_update_state(ENEMY_STATE.WALKING);
  travel_speed = angry_speed;
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.WALKING:
    if (alttp_logic) {
      hoarder_step_alttp();
      break;
    }

    if (wall_collide_x || wall_collide_y) {
      angle = angle + (irandom_range(90, 180) * choose(1, -1));
      angle = angle_check(angle);
      hoarder_update_dir();
    }

    var _angle_diff = angle_difference(charge_angle, angle);
    angle = (angle + (irandom_range(rotate_speed - 2, rotate_speed + 2) * sign(_angle_diff))) mod 360;
    angle = angle_check(angle);

    vx = lengthdir_x(travel_speed, angle);
    vy = lengthdir_y(travel_speed, angle);

    break;
}
