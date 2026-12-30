/// @description obj_enemy_bari Alarm 0 Event - Shock State

can_shock = !can_shock;

if (can_shock) {
  vx = 0;
  vy = 0;
  enemy_update_sprite(ENEMY_STATE.SHOCK);
} else {
  enemy_update_sprite(ENEMY_STATE.WALKING);
}

alarm[0] = irandom_range(120, 200);
