/// @description obj_final_boss_gate Step Event

if (destroyed && !destroyed_init) {
  instance_create_layer(bat_x, beam_y + 8, "ObjsHighest", obj_enemy_destroy);
  audio_play_sound(snd_enemy_kill, 1, false);
  destroyed_init = true;
  alarm[0] = 40;
}

if (show_beam) {
  frame = (frame + 0.5) mod 4;
  lighting_update_light_radius(room_index, light_index, light_radius[irandom(5)]);
}
