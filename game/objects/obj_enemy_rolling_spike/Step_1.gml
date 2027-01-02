/// @description obj_enemy_rolling_spike Begin Step Event

if (setup) {
  rolling_spikes_set_mask_sprite();
  vx = initial_vx;
  vy = initial_vy;
  setup = false;
}
