/// @description obj_enemy_bari Alarm 0 Event - Shock State

if (alttp_logic && !can_shock && choose(true, false)) {
  alarm[0] = BARI_SHOCK_DELAY;
  exit;
}

can_shock = !can_shock;

if (can_shock) {
  vx = 0;
  vy = 0;
  enemy_update_sprite(ENEMY_STATE.SHOCK);
} else {
  enemy_update_sprite(ENEMY_STATE.WALKING);
}

if (alttp_logic)
  alarm[0] = (can_shock ? BARI_SHOCK_TIME : BARI_SHOCK_DELAY);
else
  alarm[0] = irandom_range(120, 200);
