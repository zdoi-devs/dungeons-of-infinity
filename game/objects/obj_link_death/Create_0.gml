/// @description obj_link_death Create Event - Death scene and game over screen

global.paused = true;
global.link_dead = true;
last_song_index = obj_music.song_playing_index;
music_stop();
obj_music.song_playing_index = -1;
audio_stop_all();
audio_play_sound(snd_hurt, 1, false);

dungeon_destroy_unimportant_objs();

start_fade = false;
fade_to_black_alpha = 0;
show_red = false;
spin_dir = DIR_DOWN;
spin_delay = 6;
spin_count = 12;
falling = false;
fade_to_game_over = false;
game_over_seq = noone;
game_over = false;
show_menu = false;
quit = false;
menu_text[0] = text_get("menu.new_game");
menu_text[1] = text_get("menu.quit_to_title");
menu_text[2] = text_get("menu.quit_to_desktop");

selector_index = 0;
selector_frame = 0;

pendant_ani = false;
pendant_ani_y = obj_link.y - 5;
pendant_ani_v = -0.15;
pendant_ani_y_end = pendant_ani_y - 16;

revive_link = false;

fade_to_white = false;
fade_to_white_alpha = 0;

fade_to_game = false;

alarm[0] = 40;
