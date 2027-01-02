/// @description obj_enemy_hover Step Event

if (!on_water_tile(tmid, x + vx, y))
  vx = 0;
if (!on_water_tile(tmid, x, y + vy))
  vy = 0;

event_inherited();

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.WALKING:
    travel_speed -= slowdown_speed;
    if (travel_speed <= 0) {
      travel_speed = 0;
      enemy_update_state(ENEMY_STATE.STANDING);
    } else {
      vx = lengthdir_x(travel_speed, dir);
      vy = lengthdir_y(travel_speed, dir);
    }
    break;
}
