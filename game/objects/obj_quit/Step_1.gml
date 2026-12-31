/// @description obj_quit Begin Step Event

audio_stop_all();

user_save_stats();

inventory_clear_all();

dungeon_clear();

dungeon_destroy_level();

treasure_limiter_reset();

instance_destroy(self);

gc_collect();

global.save_level = false;

switch (quit_to) {
  case 0:
    room_goto(rm_dungeon);
    break;
  case 1:
    room_goto(rm_title);
    break;
  case 2:
    game_end();
    break;
}
