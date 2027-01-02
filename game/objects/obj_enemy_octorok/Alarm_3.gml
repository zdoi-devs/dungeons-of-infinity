/// @description obj_enemy_octorok Alarm 3 Event - Shot delay

if (shot_count <= 0) {
  enemy_update_state(ENEMY_STATE.WALKING);
} else {
  octorok_shoot();
}
