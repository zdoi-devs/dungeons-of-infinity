/// @description obj_boss_lanmola_c Begin Step Event

if (init) {
  energy_index = enemy_check_energy_index(11);
  energy_max = enemy_get_max_energy(energy_index);

  energy[0] = energy_max;
  energy[1] = energy_max;
  energy[2] = energy_max;

  init = false;
}

if (destroyed[0] && destroyed[1] && destroyed[2] && instance_number(obj_boss_lanmola) == 0 && instance_number(obj_explosion_large) == 0) {
  instance_create_layer(heart_spawn_x, heart_spawn_y, "System", obj_boss_heart_crystal);
  instance_destroy(id);
}
