/// @description obj_music Alarm 0 Event - Start the song after its delay

// This keeps a fade that was asked for during the delay, unlike music_stop()
sound_stop(song_playing_inst);
song_playing_inst = noone;

if (song_playing_asset == noone) {
  music_stop();
  exit;
}

song_playing_inst = sound_play(song_playing_asset, song_index_assets.intro == noone);

_music_set_gain(1.0);
state = MUSIC_STATE.PLAYING;
