/// @description obj_render Step Event

if (DEBUG) {
  if (++fps_update_counter mod 30 == 0) {
    fps_real_average = fps_real;
    fps_game = fps;
    fps_updates++;
    fps_average_addition += fps_real_average;
    fps_average = fps_average_addition / fps_updates;
  }
}

if (global.mosaic_do) {
  mosaic_size_index = mosaic_size_index + (mosaic_speed * mosaic_size_dir);

  if (mosaic_size_dir == 1 && mosaic_size_index >= mosaic_size_count) {
    mosaic_size_index = mosaic_size_count - 1;
    mosaic_size_dir = -1;
  }
  if (mosaic_size_dir == -1 && mosaic_size_index <= 0) {
    mosaic_size_index = 0;
    mosaic_size = 0;
    mosaic_size_dir = 1;
    mosaic_warp = false;
    global.mosaic_do = false;
    global.paused = false;
    obj_hud.check_pendent_secret = true;
  }

  mosaic_size = mosaic_sizes[floor(mosaic_size_index)];
}

heat_do = (global.transition_room_index == -1 && global.level.Rooms[global.current_room_index].heat);
if (heat_do) {
  heat_index += (heat_index_dir * 0.08);
  if (heat_index_dir == 1 && heat_index > heat_index_max)
    heat_index_dir = -1;
  if (heat_index_dir == -1 && heat_index <= heat_index_min)
    heat_index_dir = 1;
}

if (global.fade_in) { // Circle starting small and getting larger, black to full reveal
  global.fade_radius += global.fade_radius_v;
  global.fade_radius_v += 0.25;
  if (global.fade_radius >= 450) {
    global.fade_in = false;
  }
}

if (global.fade_out) { // Circle starting large and getting smaller, full reveal to black
  global.fade_radius -= global.fade_radius_v;
  global.fade_radius_v -= 0.28;
  if (global.fade_radius <= -5) {
    global.fade_out = false;
    global.room_fade_black_out = true;
  }
}

global.level_fade = clamp(global.level_fade + global.level_fade_speed, 0, LEVEL_FADE_FRAMES);

global.in_water_frame = (global.in_water_frame + 1) mod 24;
global.in_water_img_index = floor(global.in_water_frame / 8);
