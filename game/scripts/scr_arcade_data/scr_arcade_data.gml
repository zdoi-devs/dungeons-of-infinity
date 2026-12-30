enum ARCADE_GAME {
  PITFALL,
  ZERBERK,
  SPORK_INVADERS
}

enum ARCADE_STATE {
  UN_USED,
  RESET,
  ATTRACT_SCREEN,
  GAME_START_INIT,
  GAME_STARTED,
  GAME_OVER,
  UNLOAD,
  SPECIAL
}

global.arcade_font = font_add_sprite_ext(spr_video_game_font, " !'#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\]^_'abcdefghijklmnopqrstuvwxyz{|}", false, 0);
global.arcade_font2 = font_add_sprite_ext(spr_video_game_font2, " !'#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\]^_'abcdefghijklmnopqrstuvwxyz{|}", false, 0);

global.arcade_vp_sizes = array_create(4);

global.arcade_vp_surface = 0;

global.arcade_vp_show = false;

global.arcade_cam_w = 200;
global.arcade_cam_h = 150;

global.arcade_vp_render_x = 0;
global.arcade_vp_render_y = 0;
global.arcade_vp_render_w = 0;
global.arcade_vp_render_h = 0;

global.arcade_active_inst = noone;

global.arcade_used_players = ds_list_create();
