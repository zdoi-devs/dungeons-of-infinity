/// @description obj_pendant_alert Step Event

if (_init) {
  alpha += alpha_inc;
  if (alpha >= 1) {
    alpha = 1;
    alarm[0] = 120;
    _init = false;
  }
}

if (_end_reached) {
  alpha -= alpha_inc;
  if (alpha <= 0) {
    alpha = 0;
    instance_destroy(id);
  }
}
