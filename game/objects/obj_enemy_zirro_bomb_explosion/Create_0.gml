/// @description obj_enemy_zirro_bomb_explosion Create Event - Explosion of a Zirro's bomb

event_inherited();

instance_create_layer(x, y, "ObjsHigher_" + floor_level_str, obj_explosion_light);

if (obj_camera.in_view(x, y)) {
  sound_restart(SND_BOMB_BLOW);
}
