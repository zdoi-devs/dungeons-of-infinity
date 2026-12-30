/// @description obj_menu_game Destroy Event

global.menu_inst = noone;
global.paused = false;
if (!global.link_dead) {
  with (obj_link)
    link_update_state(LINK_STATE.STANDING);
}

if (audio_is_playing(obj_link.low_health_sound))
  audio_resume_sound(obj_link.low_health_sound);

time_pause_end();
