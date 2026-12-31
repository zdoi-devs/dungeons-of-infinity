/// @description obj_enemy_octorok Alarm 2 Event - Advance mouth frame

mouth_frame++;

if (mouth_frame >= 3) {
  octorok_shoot();
  alarm[4] = shot_delay / 2;
  mouth_frame = 0;
} else {
  alarm[2] = mouth_frame_delay;
}
