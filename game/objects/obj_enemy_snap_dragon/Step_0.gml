/// @description obj_enemy_snap_dragon Step Event

event_inherited();

if (knock_back_done || stun_done) {
  enemy_update_state(ENEMY_STATE.WALKING);
}

PAUSE_CHECK;

if (wall_collide_x)
  snap_dragon_update_dir(dir == DIR_LEFT ? DIR_RIGHT : DIR_LEFT);
if (wall_collide_y)
  snap_dragon_update_dir(dir == DIR_UP ? DIR_DOWN : DIR_UP);

switch (state) {
  case ENEMY_STATE.WALKING:

    if (jump_landed) {
      hops--;

      if (hops <= 0) {
        enemy_update_state(ENEMY_STATE.STANDING);
      } else {
        gravity_status = true;
        vz = jump_speed;
      }
    }
    break;
}
