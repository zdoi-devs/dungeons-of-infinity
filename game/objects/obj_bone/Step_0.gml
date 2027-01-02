/// @description obj_bone Step Event

PAUSE_IMAGE_EXIT;

x += vx;
obj_set_y(y_base + vy);

event_inherited();

if (wall_collided || destroyed) {
  instance_create_layer(x, y, effect_layer(floor_level), obj_pot_explosion);
  sound_restart(SND_POT_SHATTER);
  instance_destroy(id);
}
