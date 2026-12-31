/// @description obj_enemy_soldier_mace Alarm 4 Event - Turn while standing

// Choose random dir while standing
if (state != ENEMY_STATE.STANDING)
  exit;

dir = random_dir();
enemy_update_state(ENEMY_STATE.STANDING);
