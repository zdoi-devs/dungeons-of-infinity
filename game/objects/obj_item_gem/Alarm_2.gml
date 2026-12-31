/// @description obj_item_gem Alarm 2 Event - Shimmer frame delay

shimmer_frame++;
if (shimmer_frame > 2) {
  alarm[1] = shimmer_delay;
  shimmer = false;
} else {
  alarm[2] = shimmer_frame_delay;
}
