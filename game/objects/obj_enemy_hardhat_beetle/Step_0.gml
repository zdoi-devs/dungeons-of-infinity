/// @description obj_enemy_hardhat_beetle Step Event

event_inherited();

if (knock_back_done || stun_done) {
  enemy_update_state(ENEMY_STATE.WALKING);
}

if (hit_started) {
  if (hit_link_weapon_class == LINK_WEAPON_CLASS.SWORD) {
    if (!sword_level(SWORDS.MASTER) && !stop_watch && state != ENEMY_STATE.FROZEN) {
      var _d = point_direction(x, y, obj_link.x, obj_link.y);
      with (obj_link) {
        if (state != LINK_STATE.STAR)
          link_bounce_back(_d, 2.5, 8);
      }
    }
  }
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.WALKING:
    if (alttp_logic) {
      enemy_slide_to_link(y - 6, HARDHAT_BEETLE_MAX_SPEED, HARDHAT_BEETLE_ACCEL_DELAY);
      break;
    }

    var _speed = (obj_link.cape || obj_link.in_door_full ? 0 : travel_speed);
    var _link_dir = point_direction(x, y, obj_link.x, obj_link.y);
    vx = lengthdir_x(_speed, _link_dir);
    vy = lengthdir_y(_speed, _link_dir);

    break;
}
