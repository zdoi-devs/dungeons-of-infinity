/// @description obj_final_boss_gate Step Event

if (destroyed && !destroyed_init) {
  instance_create_layer(bat_x, beam_y + 8, "ObjsHighest", obj_enemy_destroy);
  sound_play(SND_ENEMY_KILL);
  destroyed_init = true;
  alarm[0] = 40;
}

if (show_beam) {
  frame = (frame + 0.5) mod 4;
  lighting_update_light_radius(room_index, light_index, light_radius[irandom(5)]);
}
