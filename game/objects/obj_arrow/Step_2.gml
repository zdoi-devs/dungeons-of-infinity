/// @description obj_arrow End Step Event

if (vx != 0 || vy != 0) {
  var _inst = check_projectile_collision(floor_level);

  if (_inst != noone) {
    if (_inst.object_index != obj_bush && _inst.object_index != obj_pot) {
      audio_play_sound_stopall(snd_arrow_hit);

      instance_destroy(id);
    }
  }
}
