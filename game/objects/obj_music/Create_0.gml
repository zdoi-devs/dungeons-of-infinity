/// @description obj_music Create Event - Plays, loops and fades the music

state = MUSIC_STATE.STOPPED;

song_playing_index = -1;
song_playing_asset = noone;
song_playing_inst = noone;
song_playing_intro = false;
song_playing_gain = 1.0;

song_index_assets = noone;

fade = false;
fade_frames = 0;
fade_gain_per_frame = 0;
fade_to_gain = 0;
fade_next_song_index = -1;

mute = false;
mute_enable = false;
