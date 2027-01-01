/// @description obj_boss_armos_c Alarm 2 Event - Shake alarm

state = ENEMY_STATE.JUMPING;
with (obj_boss_armos)
  enemy_update_state(ENEMY_STATE.JUMPING);
shake_offset = 0;
if (alttp_logic)
  armos_turn_circle();
else
  armos_waypoints_set();
