/// @description obj_bone Step Event

PAUSE_IMAGE_EXIT;

x += vx;
obj_set_y(y_base + vy);

event_inherited();

if (wall_collided || destroyed) {
  instance_create_layer(x, y, effect_layer(floor_level), obj_pot_explosion);
  audio_play_sound_stopall(snd_pot_shatter);
  instance_destroy(id);
}
