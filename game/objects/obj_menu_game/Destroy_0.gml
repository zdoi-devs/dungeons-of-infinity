/// @description obj_menu_game Destroy Event

global.menu_inst = noone;
global.paused = false;
if (!global.link_dead) {
  with (obj_link)
    link_close_menu();
}

if (sound_is_playing(obj_link.low_health_sound))
  sound_resume(obj_link.low_health_sound);

// Options that were changed in the menu
alttp_enemies_update_visuals();
rain_update(global.current_room_index);

time_pause_end();
