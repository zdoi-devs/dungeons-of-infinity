/// @function init_game()
/// @desc Starts the game: loads the templates, fills the data tables and reads the user data.
/// @self Id.Instance
function init_game() {
  math_set_epsilon(0.000001); // The default rounds rare probabilities at the 5th decimal place

  randomize();

  data_init_globals();

  dungeon_load_templates();

  room_templates_load();

  items_init_data();

  inventory_init_data();

  enemies_init_data();

  enemies_init_hit_boxes();

  projectiles_init_hit_boxes();

  rupee_patterns_init();

  pixel_render_init();

  music_init_data();

  controller_start_updates();
}

/// @function data_init_globals()
/// @desc Gives every global variable its starting value.
/// @self Id.Instance
function data_init_globals() {
  data_init_door_coordinates();

  global.room_size_index[1][1] = ROOM_SIZE._1X1;
  global.room_size_index[1][2] = ROOM_SIZE._1X2;
  global.room_size_index[2][1] = ROOM_SIZE._2X1;
  global.room_size_index[2][2] = ROOM_SIZE._2X2;

  // Lighting map for village level.
  global.village_lighting_map[0] = [1, 1, 1, 1, 0, 0, 0, 0];
  global.village_lighting_map[1] = [1, 1, 1, 1, 0, 0, 1, 1];
  global.village_lighting_map[2] = [1, 0, 0, 0, 0, 0, 0, 1];
  global.village_lighting_map[3] = [1, 0, 0, 0, 0, 0, 0, 1];
  global.village_lighting_map[4] = [1, 0, 0, 0, 0, 0, 0, 0];
  global.village_lighting_map[5] = [1, 0, 0, 0, 0, 0, 0, 0];
  global.village_lighting_map[6] = [0, 1, 0, 0, 0, 0, 1, 0];
  global.village_lighting_map[7] = [0, 0, 0, 0, 0, 0, 0, 0];

  global.main_templates_mine[0] = [-1, -1, -1, -1, -1, -1, 0, -1];
  global.main_templates_mine[1] = [-1, -1, -1, -1, -1, 1, 0, -1];
  global.main_templates_mine[2] = [-1, -1, -1, 2, 2, 3, 3, 4];
  global.main_templates_mine[3] = [-1, -1, -1, 2, 2, 3, 3, -1];
  global.main_templates_mine[4] = [8, 9, 10, 11, 5, 6, 6, 12];
  global.main_templates_mine[5] = [13, 14, 15, 16, 17, 18, 19, 20];
  global.main_templates_mine[6] = [21, 22, 23, 24, 25, 26, 27, 28];
  global.main_templates_mine[7] = [29, 30, 31, 32, 33, 34, 35, 36];

  global.large_map_items = ds_list_create();

  global.unused_prisoners = ds_list_create();
  global.unused_shop_keepers = ds_list_create();

  init_gem_prizes();

  global.is_continuing = false;
  global.save_level = false;
  global.continue_level = 0;

  global.crash_sound_id = 0;

  global.in_water_sprite = spr_in_water;

  var i = 0;
  global.dungeon_names[i++] = "dungeon.destroy_agahnim";
  global.dungeon_names[i++] = "dungeon.hyrule_castle";
  global.dungeon_names[i++] = "dungeon.castle_basement";
  global.dungeon_names[i++] = "dungeon.castle_prison";
  global.dungeon_names[i++] = "dungeon.catacombs";
  global.dungeon_names[i++] = "dungeon.sewers";
  global.dungeon_names[i++] = "dungeon.rebel_village";
  global.dungeon_names[i++] = "dungeon.lanmolas_lair";
  global.dungeon_names[i++] = "dungeon.ancient_ruins";
  global.dungeon_names[i++] = "dungeon.water_temple";
  global.dungeon_names[i++] = "dungeon.dwarven_mining_town";
  global.dungeon_names[i++] = "dungeon.moldorms_lair";
  global.dungeon_names[i++] = "dungeon.agahnims_fortress";
  global.dungeon_names[i++] = "dungeon.agahnim";
}
