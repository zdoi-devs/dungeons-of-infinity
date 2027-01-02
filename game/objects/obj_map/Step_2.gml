/// @description obj_map End Step Event

if (close) {
  alpha -= alpha_speed;
  if (alpha <= 0) {
    instance_destroy(id);
  }
}
