/// @description obj_title Create Event - Title screen

application_surface_draw_enable(true);

audio_group_set_gain(audiogroup_Music, global.music_vol, 0);
audio_group_set_gain(audiogroup_SFX, global.sfx_vol, 0);

fx_contrast = fx_create("_filter_contrast");
_contrast = 1.5;
_brightness = 0.0;
fx_set_parameter(fx_contrast, "g_ContrastIntensity", _contrast);
fx_set_parameter(fx_contrast, "g_ContrastBrightness", _brightness);
layer_set_fx("Effect_Contrast", fx_contrast);

show_bg = false;

allow_start = false;

var _start_frame = 45;
var _intro_music_frame = _start_frame + 150;
var _main_music_frame = _intro_music_frame + 370;
var _show_bg_frame = _main_music_frame + 40;
var _sword_frame = _show_bg_frame + 68;

alarm[0] = _start_frame; // Intro music
alarm[1] = _intro_music_frame; // Intro music
alarm[2] = _main_music_frame; // Main music
alarm[3] = _show_bg_frame; // sword
alarm[4] = _sword_frame; // sword

var i = 0;

_sparkle_pos_x[i] = 126;
_sparkle_pos_y[i++] = 67;
_sparkle_pos_x[i] = 265;
_sparkle_pos_y[i++] = 104;
_sparkle_pos_x[i] = 225;
_sparkle_pos_y[i++] = 65;
_sparkle_pos_x[i] = 184;
_sparkle_pos_y[i++] = 104;

sparkle_index = 0;
sparkle_delay = 30;
alarm[5] = _show_bg_frame + 30;

music = noone;

credit_start = 1500;
alarm[6] = credit_start;
