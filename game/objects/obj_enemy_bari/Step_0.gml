/// @description obj_enemy_bari Step Event

event_inherited();

var _knock_back_or_stun = (knock_back_done || stun_done);
if (_knock_back_or_stun || shock_done) {
  can_shock = false;
  enemy_update_state(ENEMY_STATE.WALKING);
  if (_knock_back_or_stun && !alttp_logic)
    alarm[0] = 25;
}

PAUSE_CHECK;

if (alttp_logic) {
  bari_step_alttp();
  exit;
}

if (!can_shock) {
  circle_a = (circle_a + (circle_dir * circle_v)) mod 360;
  vx = lengthdir_x(travel_speed, (circle_a + 90) mod 360);
  vy = lengthdir_y(travel_speed, (circle_a + 90) mod 360);
}
