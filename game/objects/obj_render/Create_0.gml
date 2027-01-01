/// @description obj_render Create Event - Draws the finished frame: lighting, fades, mosaic, CRT and debug text

if (DEBUG) {
  Stats = false;
  fps_real_average = 0;
  fps_game = 0;
  fps_update_counter = 0;
  fps_updates = 0;
  fps_average_addition = 0;
  fps_average = 0;
}

application_surface_draw_enable(false);

view1_x = view_get_xport(1);
view1_y = view_get_yport(1);
view1_w = view_get_wport(1);
view1_h = view_get_hport(1);
view1_x2 = view1_x + view1_w - 1;
view1_y2 = view1_y + view1_h - 1;

u_mosaic_size = shader_get_uniform(shd_mosaic, "mosaic_size");
u_mosaic_brightness = shader_get_uniform(shd_mosaic, "mosaic_brightness");
global.mosaic_do = false;
mosaic_screen_buffer = surface_create(1024, 896);
mosaic_sizes = [255, 211, 166, 122, 83, 61, 55.30, 49.95, 38.8];
mosaic_size_index = 0;
mosaic_size = mosaic_sizes[0];
mosaic_size_count = array_length(mosaic_sizes);
mosaic_size_dir = 1;
mosaic_speed = 0;
mosaic_type = 0; // 0 = standing, 1 = shock with sword
mosaic_warp = false;
mosaic_heat_timer = 0;

heat_do = false;
heat_index_min = 1720;
heat_index_max = 1740;
heat_index = heat_index_min;
heat_index_dir = 1;

crt_sizes = array_create(4);
crt_sizes[0] = 400;
crt_sizes[1] = 225;
crt_sizes[2] = crt_sizes[0] * 3;
crt_sizes[3] = crt_sizes[1] * 3;

global.uni_crt_sizes = shader_get_uniform(shd_crt, "uni_crt_sizes");
global.uni_radial_distortion_amount = shader_get_uniform(shd_crt, "uni_radial_distortion_amount");
global.uni_use_radial_distortion = shader_get_uniform(shd_crt, "uni_use_radial_distortion");
global.uni_use_border = shader_get_uniform(shd_crt, "uni_use_border");
global.uni_use_rgb_separation = shader_get_uniform(shd_crt, "uni_use_RGB_separation");
global.uni_use_scanlines = shader_get_uniform(shd_crt, "uni_use_scanlines");
global.uni_use_noise = shader_get_uniform(shd_crt, "uni_use_noise");
global.uni_border_corner_size = shader_get_uniform(shd_crt, "uni_border_corner_size");
global.uni_border_corner_smoothness = shader_get_uniform(shd_crt, "uni_border_corner_smoothness");
global.uni_brightness = shader_get_uniform(shd_crt, "uni_brightness");
global.uni_noise_strength = shader_get_uniform(shd_crt, "uni_noise_strength");
global.uni_timer = shader_get_uniform(shd_crt, "uni_timer");

// Water Tiles
global.water_tile_start1 = get_tile_id(86, 0);
global.water_tile_start2 = get_tile_id(86, 1);
global.water_tile_start3 = get_tile_id(92, 0);
global.water_tile_start4 = get_tile_id(92, 1);
global.water_tile_start5 = get_tile_id(98, 0);
global.water_tile_start6 = get_tile_id(98, 1);
global.in_water_frame = 0;
global.in_water_img_index = 0;

var _sand_start_tile_y = (4 + ((DUNGEON_LEVEL.LANMOLAS_LAIR - 1) * 6));
global.sand_tile[0] = get_tile_id(42, _sand_start_tile_y);
global.sand_tile[1] = get_tile_id(43, _sand_start_tile_y);
global.sand_tile[2] = get_tile_id(44, _sand_start_tile_y);
global.sand_tile[3] = get_tile_id(45, _sand_start_tile_y);
global.sand_tile[4] = get_tile_id(42, _sand_start_tile_y + 1);
global.sand_tile[5] = get_tile_id(43, _sand_start_tile_y + 1);
global.sand_tile[6] = get_tile_id(44, _sand_start_tile_y + 1);
global.sand_tile[7] = get_tile_id(45, _sand_start_tile_y + 1);

global.fade_in = false;
global.fade_out = false;
global.fade_in_radius_start = 5;
global.fade_out_radius_start = 450;
global.fade_radius = global.fade_out_radius_start;
global.fade_radius_v = 0;
global.room_fade_surface = surface_create(256, 224);
global.room_fade_black_out = false;

// Fade between levels, from 0 (visible) to LEVEL_FADE_FRAMES (black)
global.level_fade = 0;
global.level_fade_speed = 0;

instance_create_layer(0, 0, "ObjsHighest", obj_depth_draw_objs);
instance_create_layer(0, 0, "ObjsHigher_Upper", obj_depth_draw_objs);
instance_create_layer(0, 0, "Objs_Upper", obj_depth_draw_objs);
instance_create_layer(0, 0, "ObjsHigher_Lower", obj_depth_draw_objs);
instance_create_layer(0, 0, "Objs_Lower", obj_depth_draw_objs);

/// @function fade_in()
/// @desc Fades the room in with a growing circle.
function fade_in() {
  global.fade_radius = global.fade_in_radius_start;
  global.fade_radius_v = 5;
  global.fade_in = true;
  global.room_fade_black_out = false;
}

/// @function fade_out()
/// @desc Fades the room out with a shrinking circle.
function fade_out() {
  global.fade_radius = global.fade_out_radius_start;
  global.fade_radius_v = 16;
  global.fade_out = true;
}

/// @function level_fade_out()
/// @desc Fades to black in steps, before the next level loads.
function level_fade_out() {
  global.level_fade_speed = 1;
}

/// @function level_fade_in()
/// @desc Fades back from black in steps, after the next level has loaded.
function level_fade_in() {
  global.level_fade_speed = -1;
}

// Cheat watermark

win_size_mult = 4;
cheat_watermark_size = 16 * win_size_mult;

screen_boundary_left = 289;
screen_boundary_right = 289 + view1_w - cheat_watermark_size;
screen_boundary_top = 0;
screen_boundary_bottom = 0 + view1_h - cheat_watermark_size;
cheat_watermark_x = 0;
cheat_watermark_y = 0;
cheat_watermark_vsp = 1;
cheat_watermark_hsp = 1;
