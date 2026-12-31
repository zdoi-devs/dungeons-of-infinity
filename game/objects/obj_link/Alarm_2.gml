/// @description obj_link Alarm 2 Event - Shock/Bounceback timer

switch (state) {
  case LINK_STATE.FALLING_OVER_EDGE:
  case LINK_STATE.FALLING:
  case LINK_STATE.DEAD:
  case LINK_STATE.INVENTORY:
  case LINK_STATE.STAR:
    exit;
}

if (state == LINK_STATE.SHOCKED) {
  link_hit(point_direction(shock_enemy_x, shock_enemy_y, x, y), 1.25, 12, shock_enemy_attack);
} else {
  bounce_back = false;
  with (obj_wall) {
    if (is_stairs) {
      block_link = false;
    }
  }
  link_update_state(LINK_STATE.STANDING);
}
