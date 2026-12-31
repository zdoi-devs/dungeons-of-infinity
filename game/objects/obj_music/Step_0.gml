/// @description obj_music Step Event

switch (state) {
  case MUSIC_STATE.PLAYING:
    if (song_playing_intro && !audio_is_playing(song_playing_inst) && song_playing_index != -1) {
      song_playing_inst = audio_play_sound(global.music_song_asset[song_playing_index].main, 1, true);
      _music_set_gain(mute ? 0 : song_playing_gain);
      song_playing_intro = false;
    }

    if (fade) {
      _music_set_gain(song_playing_gain + fade_gain_per_frame);
      fade_frames--;
      if (fade_frames == 0) {
        if (fade_next_song_index != -1) {
          music_play(fade_next_song_index, 10);
        } else {
          if (song_playing_gain == 0)
            music_stop();
        }
        fade = false;
      }
    }

    break;
}

if (song_playing_inst != noone) {
  if (mute_enable) {
    switch (mute) {
      case true:
        _music_set_gain(0);
        break;

      case false:
        _music_set_gain(1.0, 500);
        break;
    }

    mute_enable = false;
  }
}
