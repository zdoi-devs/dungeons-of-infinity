/// @description obj_zerberk_mini_arcade_game Create Event - Alien shooter played inside the Zerberk arcade

game_w = 128;
game_h = 112;
game_centre = game_w / 2;
game_surface = surface_create(game_w, game_h);

border_w = (sprite_width - 1) / 2;

screen_w = game_w + (2 * border_w);
screen_h = game_h + (2 * border_w);
screen_x = (global.arcade_active_inst.cam_w - screen_w) / 2;
screen_y = (global.arcade_active_inst.cam_h - screen_h) / 2;

score_points = 0;
hiscore = arcade_hiscore_load(ARCADE_GAME.SPORK_INVADERS);
if (hiscore == -1)
  hiscore = 200;

Level = 0;
state = MINI_ARCADE_STATE.TITLE;

show_level = false;
score_shown = false;

level_change = false;
generate_aliens = false;
explode_count = 0;
