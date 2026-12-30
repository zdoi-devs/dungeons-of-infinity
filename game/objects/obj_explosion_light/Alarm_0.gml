/// @description obj_explosion_light Alarm 0 Event - Next light step

light_frame++;

if (light_frame < light_frames) {
  light_update = true;
} else {
  instance_destroy(id);
}
