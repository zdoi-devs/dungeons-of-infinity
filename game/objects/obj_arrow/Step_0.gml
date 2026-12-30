/// @description obj_arrow Step Event

event_inherited();

PAUSE_OBJ;

if (vx == 0 && vy < 0) { // Shooting up only
  var _arrow_switch_inst = instance_position(x, y - 2, obj_arrow_switch);
  if (_arrow_switch_inst != noone && _arrow_switch_inst.floor_level == floor_level) {
    _arrow_switch_inst.activated = true;
    vy = 0;
    obj_set_y(_arrow_switch_inst.y + 6);
  }
}

if (wall_collided) {
  // Once obj is done colliding with wall after delay. See alarm0 in obj_projectile
  vx = 0;
  vy = 0;
  image_index = 2;
  obj_set_image_speed(1);
  audio_play_sound_stopall(snd_arrow_hit);

  wall_collided = false;
}

if (image_index >= image_number - 1 && !destroy_timer) {
  alarm[0] = 60;
  image_index = 3;
  obj_set_image_speed(0);
  destroy_timer = true;
}

x += vx;
obj_set_y(y_base + vy);
