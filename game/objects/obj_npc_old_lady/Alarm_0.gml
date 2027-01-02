/// @description obj_npc_old_lady Alarm 0 Event - Wake up

wake_head_frame++;
image_index = wake_head_frames[wake_head_frame];

if (wake_head_frame < array_length(wake_head_frames) - 1) {
  alarm[0] = ani_delay;
} else {
  state = NPC_STATE_OLD_LADY.AWAKE;
  db_init = true;
}
