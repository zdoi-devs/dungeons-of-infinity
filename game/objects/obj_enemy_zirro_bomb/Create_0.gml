/// @description obj_enemy_zirro_bomb Create Event - Bomb dropped by a Zirro

event_inherited();

travel_speed = 1;

vx = 0;
vy = 0;
vz = 0;
az = -0.05;
z = 16;

obj_set_y(y);
floor_level = get_floor_level_id(x, y_base);

animation_end_destroy = false;

if (obj_camera.in_view(x, y_base)) {
  if (!audio_is_playing(snd_fall))
    audio_play_sound(snd_fall, 1, false);
}
