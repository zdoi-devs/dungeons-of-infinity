/// @description obj_aghanim_end Step Event

// Feather disable GM2064
if (exiting) {
  exit_fade += 0.01;
  audio_sound_gain(music_id, 1 - exit_fade, 0);
  if (exit_fade >= 1) {
    instance_create_layer(0, 0, "System", obj_quit, { quit_to: 1 });
  }
  exit;
}

if (blackout) {
  blackout_fade += 0.0045;
  if (blackout_fade >= 1) {
    blackout_fade = 1;
    blackout = false;
    alarm[2] = 40;
  }
}

if (end_graphics) {
  end_graphics_fade -= 0.05;
  if (end_graphics_fade <= 0) {
    end_graphics_fade = 0;
  }
}

if (allow_exit) {
  if (input_check("menu_access") || input_check("sword") || input_check("action") || input_check("item") || input_check("inventory") || input_check("map")) {
    exiting = true;
  }
}
