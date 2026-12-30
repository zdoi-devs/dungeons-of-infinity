/// @description obj_wall_hit Create Event - Flash where something hits a wall

event_inherited();

if (play_sound) {
  if (obj_camera.in_view(x, y))
    audio_play_sound(snd_hookshot, 1, false, 0.7);
}

light_strength = 0.75;
light_index = lighting_create_light(room_index, x, y, light_strength, [0.2, 0.2, 0.2]);
