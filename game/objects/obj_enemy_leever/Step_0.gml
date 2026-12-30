/// @description obj_enemy_leever Step Event

event_inherited();

if (knock_back_done || stun_done) {
  enemy_update_state(ENEMY_STATE.WALKING);
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.WALKING:

    if (wall_collide_x || wall_collide_y) {
      leever_update_dir();
    } else if (!obj_link.cape && !obj_link.in_door_full) {
      dir = point_direction(x, y, obj_link.x, obj_link.y);
    }

    vx = lengthdir_x(travel_speed, dir);
    vy = lengthdir_y(travel_speed, dir);

    break;
}
