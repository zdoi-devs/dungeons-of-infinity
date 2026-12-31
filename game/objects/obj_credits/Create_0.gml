/// @description obj_credits Create Event - Credits screen

tile_w = 32;
tile_h = 22;

box_w = tile_w * 8;
box_h = tile_h * 8;

x = (camera_get_view_width(view_camera[0]) - box_w) / 2;
y = 24;

alpha = 0;
alpha_speed = 0.02;

open = true;
close = false;
destroy = false;

text_surface_w = (box_w - 10) * 4;
text_surface_h = (box_h - 10) * 4;
text_surface = surface_create(text_surface_w, text_surface_h);
text_surface_x = (x * 4) + 20;
text_surface_y = (y * 4) + 20;

text_x = text_surface_w / 2;
text_y = text_surface_h;

text_speed = 1.25;

text_array = text_get_lines("credits");

text_array_len = array_length(text_array);

text_array_h = text_array_len * 64;
text_y_max = -text_array_h + 480;

layer_set_visible(layer_get_id("Sparkles"), false);
layer_set_visible(layer_get_id("Instances"), false);

fx_bw = fx_create("_filter_greyscale");
fx_set_parameter(fx_bw, "g_Intensity", 0);
layer_set_fx("Effect_Contrast", fx_bw);

music = noone;
music_fade_time = (((1 / alpha_speed) / 60) * 1000) + 200;
