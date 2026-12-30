/// @description obj_save Create Event - Menu that asks whether to save and quit

depth = -1000;

alpha = 0;
alpha_speed = 0.18;

open = true;

frame_w = 104;
frame_h = 96;
frame_x = obj_camera.X + 48;
frame_y = obj_camera.Y + 48;
frame_centre = frame_x + (frame_w / 2);

audio_play_sound(snd_antidote, 1, false);

var i = 0;
menu_text[i++] = text_get("menu.quit_to_title");
menu_text[i++] = text_get("menu.quit_to_desktop");

menu_items = array_length(menu_text);

selector_pos = 0;

quit_to = 0;

user_save_game();

with (obj_link) {
  link_update_state(LINK_STATE.DIALOGUE);
}
global.paused = true;
