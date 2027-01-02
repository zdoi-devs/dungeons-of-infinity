/// @description obj_game Create Event - Controls the run: menus, pausing, levels and debug keys

global.paused = false;

global.menu_inst = noone;

global.disable_menus = false;

global.link_dead = false;

global.final_boss = false;

global.game_beaten = false;

global.swordless = false;

global.shopkeeper_justin = false;

if (DEBUG) {
  global.test_game = false;

  global.swordless = false;

  restart = false;
  global.clip = false;
  global.show_used_spaces = false;
  global.show_link_mask = false;
  global.deactivate_objs = true;
}

user_update_music_sfx();

time_playing_start();

time_pause_start();

if (global.is_continuing) {
  global.save_level = true;
  user_load_game();
  dungeon_init_save_level(global.continue_level);
  obj_render.fade_in();
} else {
  if (DEBUG) {
    dungeon_init_level(DUNGEON_LEVEL.AGHANIM2);
  } else {
    dungeon_init_level(DUNGEON_LEVEL.START);
  }
}

if (!DEBUG)
  user_del_save_data();

time_pause_end();
