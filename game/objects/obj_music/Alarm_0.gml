/// @description obj_music Alarm 0 Event - Start the song after its delay

music_stop();

if (song_playing_asset == noone)
  exit;

song_playing_inst = audio_play_sound(song_playing_asset, 1, song_index_assets.intro == noone);

_music_set_gain(1.0);
state = MUSIC_STATE.PLAYING;
