/// @function intro_show_link()
/// @desc Lets Link walk into view at the end of the intro and starts the music.
/// @self Id.Instance
function intro_show_link() {
  with (obj_link) {
    y += 40;
    link_set_auto_move(0, -1, walk_speed, 40);
  }
  obj_hud.show_level_name = true;
  music_play(global.music_level_song_index[DUNGEON_LEVEL.START], 10);
  audio_sound_gain(global.rain_sound, 0.7, 200);
  state = INTRO_STATE.FADE;
}
