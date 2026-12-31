/// @description obj_enemy_soldier_mace Alarm 3 Event - spin_allowed

if (obj_link.cape) {
  enemy_update_state(ENEMY_STATE.STANDING);
  exit;
}

enemy_update_state(distance_to_object(obj_link) <= spin_start_dist ? ENEMY_STATE.SHOOTING : ENEMY_STATE.WALKING);
