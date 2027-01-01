/// @description obj_enemy_rat Alarm 0 Event - Change state

// Like in A Link to the Past, it squeaks when it stops to rest
if (state == ENEMY_STATE.WALKING && obj_camera.in_view(x, y_base))
  sound_play(SND_RAT);

enemy_update_state(state == ENEMY_STATE.STANDING ? ENEMY_STATE.WALKING : ENEMY_STATE.STANDING);
