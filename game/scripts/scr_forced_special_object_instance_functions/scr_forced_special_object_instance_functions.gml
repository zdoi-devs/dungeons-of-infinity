// Feather disable GM2064

/// @function dungeon_draw_special_objs_forced(_room_index)
/// @desc Creates and draws every object that a room template places at a fixed spot: treasures, shops,
/// NPCs, furniture, altars and so on.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function dungeon_draw_special_objs_forced(_room_index) {
  if (global.level.Index != DUNGEON_LEVEL.START && global.level.Index != DUNGEON_LEVEL.AGHANIM2) {
    if (!variable_struct_exists(CURRENT_ROOM.Template, "Objs"))
      exit;
  }

  var _special_room_objs_array = CURRENT_ROOM.Template.Objs;

  var _obj_count = array_length(_special_room_objs_array);

  var _monument_style_selected = false;
  var _column_style = irandom(1);

  var _monument_style, _inst, _x, _wall_inst, _y, _spawned_inst, _pos_x, _pos_y, _x_pos, _index;
  for (var _special_room_obj_index = 0; _special_room_obj_index < _obj_count; _special_room_obj_index++) {
    var _obj = _special_room_objs_array[_special_room_obj_index];
    var _obj_x = CURRENT_ROOM.x + _obj.x;
    var _obj_y = CURRENT_ROOM.y + _obj.y;
    var _obj_w = _obj.width;
    var _obj_h = _obj.height;
    var _obj_tile_w = _obj_w / 8;
    var _obj_tile_h = _obj_h / 8;
    var _obj_rot = _obj.rotation;

    var _obj_x2 = _obj_x + _obj_w - 8; // Coordinates of the opposite edge tiles
    var _obj_y2 = _obj_y + _obj_h - 8;

    var _obj_gid = variable_struct_exists(_obj, "gid") ? _obj.gid : -1;
    var _floor_tmid = get_floor_level_tmid("Tiles_Floor", _obj_x, _obj_y);
    var _water_tmid = get_floor_level_tmid("Tiles_Water", _obj_x, _obj_y);
    var _wall_tmid = get_floor_level_tmid("Tiles_Walls", _obj_x, _obj_y);
    var _decor_tmid = get_floor_level_tmid("Tiles_Decor", _obj_x, _obj_y);
    var _floor_level = get_floor_level_id(_obj_x, _obj_y);
    var _floor_level_str = get_floor_level_string(_floor_level);
    var _properties_array = _obj.properties;
    var _obj_name = _obj[$ "name"];
    var _obj_type = _obj[$ "type"];
    var _area = {
      x: _obj_x,
      y: _obj_y,
      x2: _obj_x2,
      y2: _obj_y2,
      w: _obj_w,
      h: _obj_h,
      tile_w: _obj_tile_w,
      tile_h: _obj_tile_h,
      rotation: _obj_rot,
      gid: _obj_gid,
      name: _obj_name,
      type: _obj_type,
      properties: _properties_array,
      floor_level: _floor_level,
      floor_level_str: _floor_level_str,
      floor_tmid: _floor_tmid,
      water_tmid: _water_tmid,
      wall_tmid: _wall_tmid,
      decor_tmid: _decor_tmid,
      template_id: _obj[$ "id"]
    };

    switch (_obj_gid) {
      case TEMPLATE_OBJ_GID.POT:
        pot_create(_room_index, _obj_x, _obj_y, probs_random_item_class_pot(false));
        break;

      case TEMPLATE_OBJ_GID.MONUMENT:
        if (!_monument_style_selected) {
          _monument_style = decor_monuments_allowed_style(_obj_x, _obj_y, true);

          switch (global.level.Index) {
            case DUNGEON_LEVEL.CATACOMBS:
              if (_monument_style == 2)
                _monument_style = 3; // Don't use graves in special rooms
              break;
          }

          _monument_style_selected = true;
        }

        if (_obj_type != "") {
          _monument_style = real(_obj_type); // Force a style using the type field
        }
        forced_monument_create(_area, _monument_style, _room_index);

        break;

      case TEMPLATE_OBJ_GID.KINSTONE:
        forced_kinstone_create(_area, _room_index);
        break;

      case TEMPLATE_OBJ_GID.TREASURE:
        var _item = RANDOM_ITEM;
        var _forced_item = get_property_value(_properties_array, "Item");

        if (_forced_item != -1) {
          var _asset_index = asset_get_index(asset_name_from_template(_forced_item));
          if (_asset_index != -1) {
            _item = item_class_from_obj_index(_asset_index);
          }
        }

        _inst = treasure_create(_room_index, _obj_x, _obj_y, _item, true);

        break;

      case TEMPLATE_OBJ_GID.TREASURE_LARGE:
        _spawned_inst = instance_create_layer(_obj_x, _obj_y, "Objs_" + _floor_level_str, obj_treasure_large);
        break;

      case TEMPLATE_OBJ_GID.ALTAR:
        forced_altar_draw(_area);
        break;

      case TEMPLATE_OBJ_GID.SHOP:
        forced_shop_create(_area, _room_index);
        break;

      case TEMPLATE_OBJ_GID.GEM_POND:
      case TEMPLATE_OBJ_GID.WISH_POND:
        forced_pond_create(_area, _room_index);
        break;

      case TEMPLATE_OBJ_GID.RUPEE5:
      case TEMPLATE_OBJ_GID.RUPEE10:
      case TEMPLATE_OBJ_GID.RUPEE20:
        forced_rupees_create(_area);
        break;

      case TEMPLATE_OBJ_GID.COLUMN:
        var _column_tile_x_base = 138 + (_column_style * 8);
        var _column_tile_x_top = 136 + (_column_style * 4);

        // base
        draw_tile_block(_floor_tmid, _obj_x, _obj_y + 16, _column_tile_x_base, LEVEL_TILES_Y + 4, 2, 2);
        wall_obj_create("Objs_" + _floor_level_str, _obj_x, _obj_y + 16, 2, 2);

        // top
        draw_tile_block(global.tmid_tiles_highest, _obj_x, _obj_y, _column_tile_x_top, LEVEL_TILES_Y + 4, 2, 2);

        break;

      case TEMPLATE_OBJ_GID.FAIRY:
        forced_fairy_create(_area, _room_index);
        break;

      case TEMPLATE_OBJ_GID.HOUSE:
        forced_house_create(_area);
        break;

      case TEMPLATE_OBJ_GID.STORE_SIGN:
        _index = get_property_value(_properties_array, "Index");
        _inst = instance_create_layer(_obj_x, _obj_y, "ObjsHigher_Upper", obj_store_sign, { image_index: _index });
        break;

      case TEMPLATE_OBJ_GID.TEMPLE:
        forced_temple_create(_area);
        break;

      case TEMPLATE_OBJ_GID.BRIDGE:
        forced_bridge_draw(_area);
        break;

      case TEMPLATE_OBJ_GID.WATERFALL:
        _inst = instance_create_layer(_obj_x, _obj_y, "ObjsHigher_Upper", obj_waterfall, { W: _obj_w, H: _obj_h });
        break;

      case TEMPLATE_OBJ_GID.SHADOW:
        for (var i = 0; i < _obj_tile_h; i++) {
          for (var j = 0; j < _obj_tile_w; j++) {
            draw_tile_block(global.tmid_tiles_higher, _obj_x + (j * 8), _obj_y + (i * 8), 37, VILLAGE_TILES_Y + 5, 1, 1);
          }
        }
        break;

      case TEMPLATE_OBJ_GID.VILLAGE_ENTRANCE_SIGN:
        draw_tile_block(global.tmid_tiles_higher, _obj_x, _obj_y, 19, VILLAGE_TILES_Y, 6, 3);
        // shadow
        for (var i = 0; i < _obj_tile_w; i++) {
          draw_tile_block(global.tmid_tiles_higher, _obj_x + (i * 8), _obj_y + 32, 36, VILLAGE_TILES_Y + 5, 1, 1);
        }
        break;

      case TEMPLATE_OBJ_GID.VILLAGE_FORT_WALL:
        for (_x = 0; _x < _obj_tile_w; _x++) {
          _pos_x = _obj_x + (_x * 8);
          draw_tile_block(global.tmid_tiles_higher, _pos_x, _obj_y, 18, VILLAGE_TILES_Y, 1, 1);
          for (_y = 0; _y < _obj_tile_h - 2; _y++) {
            _pos_y = _obj_y + 8 + (_y * 8);
            draw_tile_block(global.tmid_tiles_higher, _pos_x, _pos_y, 18, VILLAGE_TILES_Y + 1, 1, 1);
          }
          draw_tile_block(_wall_tmid, _pos_x, _obj_y2, 18, VILLAGE_TILES_Y + 2, 1, 1);
        }
        wall_obj_create("Objs_" + _floor_level_str, _obj_x, _obj_y2 - 1, _obj_tile_w, 1);
        break;

      case TEMPLATE_OBJ_GID.ARCADE:
        forced_arcade_create(_area, _room_index);
        break;

      case TEMPLATE_OBJ_GID.POOL_TABLE:
        _inst = instance_create_layer(_obj_x, _obj_y, "Objs_Upper", obj_pool_table);
        _wall_inst = wall_obj_create("Objs_Upper", _obj_x, _obj_y, _obj_tile_w, _obj_tile_h);
        _wall_inst.block_projectiles = false;
        break;

      case TEMPLATE_OBJ_GID.BAR_CORNER_TL:
      case TEMPLATE_OBJ_GID.BAR_CORNER_TR:
      case TEMPLATE_OBJ_GID.BAR_CORNER_BL:
      case TEMPLATE_OBJ_GID.BAR_CORNER_BR:
      case TEMPLATE_OBJ_GID.BAR_HOR:
      case TEMPLATE_OBJ_GID.BAR_VER:
      case TEMPLATE_OBJ_GID.BAR_L:
      case TEMPLATE_OBJ_GID.BAR_R:
      case TEMPLATE_OBJ_GID.BAR_T:
      case TEMPLATE_OBJ_GID.BAR_B:
        forced_bar_draw(_area);
        break;

      case TEMPLATE_OBJ_GID.CASH_REGISTER:
        draw_tile_block(_decor_tmid, _obj_x, _obj_y, 52, VILLAGE_TILES_Y + 10, 2, 2, _obj_type == "Flip");
        break;

      case TEMPLATE_OBJ_GID.KEG:
        var _style = real(_obj_type);
        draw_tile_block(_decor_tmid, _obj_x, _obj_y, 74 + (_style * 2), VILLAGE_TILES_Y + 14, 2, 3);
        // Wall
        wall_obj_create("Objs_" + _floor_level_str, _obj_x, _obj_y + 8, _obj_tile_w, _obj_tile_h - 1);
        break;

      case TEMPLATE_OBJ_GID.BLACKSMITH_IRON:
        draw_tile_block(_wall_tmid, _obj_x, _obj_y, 81, VILLAGE_TILES_Y + 10, 4, 4);
        // Wall
        wall_obj_create("Objs_" + _floor_level_str, _obj_x, _obj_y, _obj_tile_w, _obj_tile_h);
        break;

      case TEMPLATE_OBJ_GID.BLACKSMITH_TOOLS:
        draw_tile_block(_decor_tmid, _obj_x, _obj_y, 80, VILLAGE_TILES_Y + 14, 6, 3);
        break;

      case TEMPLATE_OBJ_GID.NPC:
        forced_npc_create(_area);
        break;

      case TEMPLATE_OBJ_GID.SIGN:
        sign_create(_obj_x + 8, _obj_y + 16, text_get_or("sign.room." + string(_area.template_id), get_property_value(_properties_array, "Text")), get_property_value(_properties_array, "Hidden") != -1);
        break;

      case TEMPLATE_OBJ_GID.STATUE:
        draw_tile_block(global.tmid_tiles_higher, _obj_x, _obj_y, 36, VILLAGE_TILES_Y + 11, 4, 3);
        draw_tile_block(_wall_tmid, _obj_x, _obj_y + 24, 36, VILLAGE_TILES_Y + 14, 4, 3);
        wall_obj_create("Objs_" + _floor_level_str, _obj_x, _obj_y + 16, 4, 4);
        break;

      case TEMPLATE_OBJ_GID.PILLAR_LARGE:
        forced_pillar_large_draw(_area);
        break;

      case TEMPLATE_OBJ_GID.BIRD_STATUE:
        // bases
        draw_tile_block(_wall_tmid, _obj_x, _obj_y + 24, 40, VILLAGE_TILES_Y + 13, 4, 4);
        wall_obj_create("Objs_" + _floor_level_str, _obj_x, _obj_y + 24, 4, 4);

        // Bird
        draw_tile_block(global.tmid_tiles_higher, _obj_x, _obj_y, 40, VILLAGE_TILES_Y + 10, 3, 3);
        // fan
        draw_tile_block(global.tmid_tiles_higher, _obj_x2, _obj_y, 43, VILLAGE_TILES_Y + 11, 1, 2);
        break;

      case TEMPLATE_OBJ_GID.TREE1:
      case TEMPLATE_OBJ_GID.TREE2:
      case TEMPLATE_OBJ_GID.TREE3:
      case TEMPLATE_OBJ_GID.TREE4:
        forced_tree_draw(_area);
        break;

      case TEMPLATE_OBJ_GID.FENCE_HOR:
      case TEMPLATE_OBJ_GID.FENCE_VER:
        forced_fence_draw(_area);
        break;

      case TEMPLATE_OBJ_GID.HEDGE_TL:
      case TEMPLATE_OBJ_GID.HEDGE_TR:
      case TEMPLATE_OBJ_GID.HEDGE_BL:
      case TEMPLATE_OBJ_GID.HEDGE_BR:
      case TEMPLATE_OBJ_GID.HEDGE_HOR:
      case TEMPLATE_OBJ_GID.HEDGE_VER:
      case TEMPLATE_OBJ_GID.HEDGE_END_T:
      case TEMPLATE_OBJ_GID.HEDGE_END_B:
      case TEMPLATE_OBJ_GID.HEDGE_END_L:
      case TEMPLATE_OBJ_GID.HEDGE_END_R:
        forced_hedge_draw(_area);
        break;

      case TEMPLATE_OBJ_GID.TOMBSTONE:
        draw_tile_block(_wall_tmid, _obj_x, _obj_y, 46, VILLAGE_TILES_Y + 9, 4, 4);
        wall_obj_create("Objs_" + _floor_level_str, _obj_x, _obj_y, _obj_tile_w, _obj_tile_h);
        break;

      case TEMPLATE_OBJ_GID.CEMETARY_WALL:
        for (_y = 0; _y < floor(_obj_tile_h / 2); _y++) {
          for (_x = 0; _x < floor(_obj_tile_w / 2); _x++) {
            _pos_x = _obj_x + (_x * 16);
            _pos_y = _obj_y + (_y * 16);
            draw_tile_block(_wall_tmid, _pos_x, _pos_y, 48, VILLAGE_TILES_Y + 13, 2, 2);
          }
        }

        wall_obj_create("Objs_" + _floor_level_str, _obj_x, _obj_y, _obj_tile_w, _obj_tile_h);
        break;

      case TEMPLATE_OBJ_GID.PILLAR:
        draw_tile_block(global.tmid_tiles_higher, _obj_x, _obj_y, 34, VILLAGE_TILES_Y + 13, 2, 1);
        draw_tile_block(_wall_tmid, _obj_x, _obj_y + 8, 34, VILLAGE_TILES_Y + 14, 2, 3);

        wall_obj_create("Objs_" + _floor_level_str, _obj_x, _obj_y + 8, _obj_tile_w, _obj_tile_h - 1);
        break;

      case TEMPLATE_OBJ_GID.GATE:
        for (_x = 0; _x < _obj_tile_w; _x++) {
          _pos_x = _obj_x + (_x * 8);
          draw_tile_block(_wall_tmid, _pos_x, _obj_y, 48 + (_x mod 2), VILLAGE_TILES_Y + 4, 1, 3);
        }
        wall_obj_create("Objs_" + _floor_level_str, _obj_x, _obj_y, _obj_tile_w, _obj_tile_h);
        break;

      case TEMPLATE_OBJ_GID.ANIMAL_BONES:
        draw_tile_block(_wall_tmid, _obj_x, _obj_y, 42, VILLAGE_TILES_Y + 6, 4, 4);
        wall_obj_create("Objs_" + _floor_level_str, _obj_x + 8, _obj_y, _obj_tile_w - 2, _obj_tile_h);
        break;

      case TEMPLATE_OBJ_GID.WATER_TROUGH1:
        draw_tile_block(_wall_tmid, _obj_x, _obj_y, 26, VILLAGE_TILES_Y + 10, 4, 3);
        wall_obj_create("Objs_" + _floor_level_str, _obj_x, _obj_y, _obj_tile_w, _obj_tile_h);
        break;
      case TEMPLATE_OBJ_GID.WATER_TROUGH2:
        draw_tile_block(_wall_tmid, _obj_x, _obj_y, 27, VILLAGE_TILES_Y + 13, 3, 3);
        wall_obj_create("Objs_" + _floor_level_str, _obj_x, _obj_y, _obj_tile_w, _obj_tile_h);
        break;

      case TEMPLATE_OBJ_GID.VILLAGE_RIVER_DRAIN:
        draw_tile_block(_wall_tmid, _obj_x, _obj_y, 142, 31, 4, 2);
        break;

      case TEMPLATE_OBJ_GID.BED1:
      case TEMPLATE_OBJ_GID.BED2:
      case TEMPLATE_OBJ_GID.TABLE1:
      case TEMPLATE_OBJ_GID.TABLE2:
      case TEMPLATE_OBJ_GID.STOVE1:
      case TEMPLATE_OBJ_GID.STOVE2:
      case TEMPLATE_OBJ_GID.CABINET1:
      case TEMPLATE_OBJ_GID.CABINET2:
      case TEMPLATE_OBJ_GID.CABINET3:
      case TEMPLATE_OBJ_GID.FURNITURE1:
      case TEMPLATE_OBJ_GID.FURNITURE2:
      case TEMPLATE_OBJ_GID.SHELVES:
      case TEMPLATE_OBJ_GID.BENCH:
      case TEMPLATE_OBJ_GID.PAINTING:
      case TEMPLATE_OBJ_GID.FOOD:
      case TEMPLATE_OBJ_GID.CRATE:
        forced_furniture_draw(_area);
        break;

      case TEMPLATE_OBJ_GID.CHICKEN:
        var _var_struct = { floor_level: get_floor_level_id(_obj_x, _obj_y), item_holding: -1, section_id: 0, room_index: _room_index };
        instance_create_layer(_obj_x, _obj_y, "Objs_" + _floor_level_str, obj_enemy_chicken, _var_struct);
        break;

      case TEMPLATE_OBJ_GID.RUIN_WALL:
        // Left edge
        draw_tile_block(_wall_tmid, _obj_x, _obj_y, 46, VILLAGE_TILES_Y + 7, 1, 2);
        // middle
        for (var i = 0; i < _obj_tile_w - 2; i++) {
          _x_pos = _obj_x + 8 + (i * 8);
          draw_tile_block(_wall_tmid, _x_pos, _obj_y, 47 + (i mod 2), VILLAGE_TILES_Y + 7, 1, 2);
        }
        // Right edge
        draw_tile_block(_wall_tmid, _x_pos + 8, _obj_y, 49, VILLAGE_TILES_Y + 7, 1, 2);

        wall_obj_create("Objs_" + _floor_level_str, _obj_x, _obj_y, _obj_tile_w, _obj_tile_h);
        break;

      case TEMPLATE_OBJ_GID.LIBRARY_SHELVES:
        // top
        draw_tile_block(global.tmid_tiles_higher, _obj_x, _obj_y, 74, VILLAGE_TILES_Y + 5, 6, 3);

        // bottom
        draw_tile_block(_decor_tmid, _obj_x, _obj_y + 24, 74, VILLAGE_TILES_Y + 8, 6, 1);

        wall_obj_create("Objs_" + _floor_level_str, _obj_x, _obj_y + 16, _obj_tile_w, 2);
        break;

      case TEMPLATE_OBJ_GID.BOOK:
        _inst = instance_create_layer(_obj_x, _obj_y, "Objs_" + _floor_level_str, obj_book);
        break;

      case TEMPLATE_OBJ_GID.GARBAGE:
        draw_tile_block(_decor_tmid, _obj_x, _obj_y, 52, VILLAGE_TILES_Y + choose(14, 16), 2, 2, flip_coin_bool());
        break;

      case TEMPLATE_OBJ_GID.BOTTLE1:
        draw_tile_block(_decor_tmid, _obj_x, _obj_y, 52, VILLAGE_TILES_Y + 12, 1, 2);
        break;

      case TEMPLATE_OBJ_GID.BOTTLE2:
        draw_tile_block(_decor_tmid, _obj_x, _obj_y, 53, VILLAGE_TILES_Y + 12, 1, 2);
        break;

      case TEMPLATE_OBJ_GID.DECOR_MURAL_T:
      case TEMPLATE_OBJ_GID.DECOR_MURAL_B:
      case TEMPLATE_OBJ_GID.DECOR_MURAL_L:
      case TEMPLATE_OBJ_GID.DECOR_MURAL_R:
        forced_mural_draw(_area, _room_index);
        break;

      case TEMPLATE_OBJ_GID.TREE_LARGE_T:
      case TEMPLATE_OBJ_GID.TREE_LARGE_B:
      case TEMPLATE_OBJ_GID.TREE_LARGE_L:
      case TEMPLATE_OBJ_GID.TREE_LARGE_R:
        forced_tree_large_draw(_obj_x, _obj_y, _obj_tile_w, _obj_gid);
        break;

      case TEMPLATE_OBJ_GID.CASTLE_WALL_H:
      case TEMPLATE_OBJ_GID.CASTLE_WALL_V:
      case TEMPLATE_OBJ_GID.CASTLE_WALL_FLOOR:
      case TEMPLATE_OBJ_GID.CASTLE_WALL_DOOR:
        forced_castle_wall_draw(_area);
        break;

      case TEMPLATE_OBJ_GID.BUSH:
        forced_bush_create(_area);
        break;

      case TEMPLATE_OBJ_GID.TMNT_COUCH1:
      case TEMPLATE_OBJ_GID.TMNT_COUCH2:
      case TEMPLATE_OBJ_GID.TMNT_ELECTRICAL_PANEL:
      case TEMPLATE_OBJ_GID.TMNT_FOOT_SOLDIER_FLOOR:
      case TEMPLATE_OBJ_GID.TMNT_MUTAGEN:
      case TEMPLATE_OBJ_GID.TMNT_SEWER:
      case TEMPLATE_OBJ_GID.TMNT_SWORD:
      case TEMPLATE_OBJ_GID.TMNT_TV:
      case TEMPLATE_OBJ_GID.TMNT_PIZZA:
        forced_tmnt_object_create(_area, _room_index);
        break;

      case TEMPLATE_OBJ_GID.GEM:
        forced_gem_create(_obj_x, _obj_y, _floor_level_str, _room_index);
        break;

      case TEMPLATE_OBJ_GID.TORCH:
        if (global.challenge_options[CHALLENGE_OPTION.DARKNESS] == CHALLENGE_OPTION_DARKNESS.NO_LIGHTS)
          break;

        var _lit = get_property_value(_properties_array, "Lit");
        var _torch_inst = instance_create_layer(_obj_x, _obj_y, "Objs_" + _floor_level_str, obj_torch, { room_index: _room_index, lit: _lit != -1 });
        break;

      case TEMPLATE_OBJ_GID.COLUMN_T:
      case TEMPLATE_OBJ_GID.COLUMN_B:
      case TEMPLATE_OBJ_GID.COLUMN_L:
      case TEMPLATE_OBJ_GID.COLUMN_R:
        forced_column_side_draw(_area);
        break;

      case TEMPLATE_OBJ_GID.MINE_COAL_PIT:
        forced_coal_pit_create(_area, _room_index);
        break;

      case TEMPLATE_OBJ_GID.DOOR_T:
      case TEMPLATE_OBJ_GID.DOOR_B:
      case TEMPLATE_OBJ_GID.DOOR_L:
      case TEMPLATE_OBJ_GID.DOOR_R:
        forced_door_create(_area);
        break;

      case TEMPLATE_OBJ_GID.MINE_CART:
        var _dir = get_property_value(_properties_array, "Dir");
        var _cart_inst = instance_create_layer(_obj_x, _obj_y, "Objs_" + _floor_level_str, obj_mine_cart, { dir: _dir });
        break;

      case TEMPLATE_OBJ_GID.MINE_DWARF_WORKER:
        var _flip = get_property_value(_properties_array, "Flip") != -1;
        var _worker_inst = instance_create_layer(_obj_x, _obj_y, "Objs_" + _floor_level_str, obj_dwarf_worker, { flip: _flip });
        break;

      case TEMPLATE_OBJ_GID.MINE_GEM_ROCK:
        _index = irandom(9);
        var _gem_rock_inst = instance_create_layer(_obj_x + 8, _obj_y + 16, "ObjsFloor_" + _floor_level_str, obj_gem_rock, { image_index: _index });
        break;

      case TEMPLATE_OBJ_GID.MINE_GEM_WALL:
        _index = irandom(9);
        draw_tile_block(_decor_tmid, _obj_x, _obj_y, 118 + ((_index mod 5) * 2), VILLAGE_TILES_Y + 4 + ((_index div 5) * 2), 2, 2, chance_roll(0.5));
        break;

      case TEMPLATE_OBJ_GID.MINE_MUSHROOMS:
        _index = get_property_value(_properties_array, "Index") * 2;
        _index = choose(_index, _index + 1);
        draw_tile_block(_decor_tmid, _obj_x, _obj_y, 128 + ((_index mod 4) * 2), VILLAGE_TILES_Y + 4 + ((_index div 4) * 2), 2, 2, chance_roll(0.5));
        break;

      case TEMPLATE_OBJ_GID.MINE_DRAW_BRIDGE_H:
      case TEMPLATE_OBJ_GID.MINE_DRAW_BRIDGE_V:
        forced_draw_bridge_create(_area);
        break;

      case TEMPLATE_OBJ_GID.JAIL:
        dungeon_draw_jail(_room_index, _obj_x, _obj_y, _obj_tile_w, _obj_tile_h, choose(JAIL_TYPE.PRISONER, JAIL_TYPE.OPEN, JAIL_TYPE.OPEN));
        break;

      case TEMPLATE_OBJ_GID.SAVE_TENT:
        var _tent_inst = instance_create_layer(_obj_x, _obj_y, "Objs_" + _floor_level_str, obj_save_tent);
        wall_obj_create("Objs_" + _floor_level_str, _obj_x, _obj_y + 8, 4, 3);
        break;

      case TEMPLATE_OBJ_GID.FROGS:
        var _frogs_inst = instance_create_layer(_obj_x, _obj_y, "Objs_" + _floor_level_str, obj_simon_frogs);
        wall_obj_create("Objs_" + _floor_level_str, _obj_x, _obj_y, _obj_tile_w, 1);
        break;

      case TEMPLATE_OBJ_GID.HOOKSHOT_TARGET:
        wall_obj_create("ObjsDoors_" + _floor_level_str, _obj_x, _obj_y, _obj_tile_w, _obj_tile_h, DIR_NONE, _obj_gid,
          obj_hookshot_target);
        break;
    }

    switch (_obj_name) {
      case "MineCartAction":
        var _val1 = get_property_value(_properties_array, "Val1");
        var _val2 = get_property_value(_properties_array, "Val2");
        var _mine_cart_action_inst = instance_create_layer(_obj_x, _obj_y, "Objs_" + _floor_level_str, obj_mine_cart_action, { action: _obj_type, value1: _val1, value2: _val2 });
        break;
    }
  }
}

/// @function forced_monument_create(_area, _monument_style, _room_index)
/// @desc Draws a fixed monument with its decorations and walls.
/// @self Id.Instance
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
/// @param {Real} _monument_style Index of the monument look
/// @param {Real} _room_index Index of the room in global.level.Rooms
function forced_monument_create(_area, _monument_style, _room_index) {
  var _draw_monument_items = true;

  var _tile_x = 116 + (_monument_style * 4);
  var _tile_y = LEVEL_TILES_Y;
  var _mirrored = flip_coin_bool();

  switch (global.level.Index) {
    case DUNGEON_LEVEL.CASTLE_JAILS:
      _draw_monument_items = false;
      break;

    case DUNGEON_LEVEL.VILLAGE:
      if ((DUNGEON_ROOM.GridX == 6 && DUNGEON_ROOM.GridY == 6) ||
        (DUNGEON_ROOM.GridX == 7 && DUNGEON_ROOM.GridY == 1)) { // Secret exit room, rock monument only
        _tile_x = 120;
        _draw_monument_items = false;
      }
      break;

    case DUNGEON_LEVEL.MINES:
      if ((DUNGEON_ROOM.GridX == 4 && DUNGEON_ROOM.GridY == 1) || // Secret rooms, rock monument only
        (DUNGEON_ROOM.GridX == 7 && DUNGEON_ROOM.GridY == 3) ||
        (DUNGEON_ROOM.GridX == 7 && DUNGEON_ROOM.GridY == 4)) {
        _tile_x = 124;
        _draw_monument_items = false;
      }
      break;

    case DUNGEON_LEVEL.AGHANIM2:
      _tile_x = 134;
      _tile_y = VILLAGE_TILES_Y + 8;
      _mirrored = false;
      break;
  }

  if (_area.name == "Fairy") {
    _tile_x = 28;
    _tile_y = 0;
    _draw_monument_items = false;
    _mirrored = false;
  }

  draw_tile_block(_area.wall_tmid, _area.x, _area.y, _tile_x, _tile_y, 4, 4, _mirrored);

  // Extra items on top
  if (_draw_monument_items)
    decor_monument_items(_area.decor_tmid, _area.x, _area.y, _monument_style, _mirrored);

  var _wall_inst1 = wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, 4, 4);
  _wall_inst1.block_projectiles = false;
  var _wall_inst2 = wall_obj_create("Objs_" + _area.floor_level_str, _area.x + 8, _area.y + 8, 2, 2);
  _wall_inst2.block_projectiles = true;
}

/// @function forced_kinstone_create(_area, _room_index)
/// @desc Creates a fixed kinstone lock, or a rod charger in its place.
/// @self Id.Instance
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
/// @param {Real} _room_index Index of the room in global.level.Rooms
function forced_kinstone_create(_area, _room_index) {
  var _rod_charger = (get_property_value(_area.properties, "RodCharger") != -1) || (!global.level.rod_charger && chance_roll(CHANCE_SPAWN_ROD_CHARGER_SPECIAL) && get_property_value(_area.properties, "NoCharger") == -1);

  draw_tile_block(get_floor_level_tmid("Tiles_Walls", _area.x, _area.y), _area.x, _area.y, 32 + (_rod_charger ? 4 : 0), 0, 4, 4);

  wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, 1, 4);
  wall_obj_create("Objs_" + _area.floor_level_str, _area.x + 8, _area.y + 8, 2, 3);
  wall_obj_create("Objs_" + _area.floor_level_str, _area.x + 24, _area.y, 1, 4);
  var _wall_inst = wall_obj_create("Objs_" + _area.floor_level_str, _area.x + 8, _area.y, 2, 1);
  _wall_inst.block_link = false;

  var _inst;
  if (_rod_charger) {
    _inst = instance_create_layer(_area.x + 16, _area.y + 14, "ObjsHigher_" + _area.floor_level_str, obj_rod_charger, { room_index: _room_index });
    sign_create(_area.x + 16, _area.y + 32, text_get(global.rod_charger_sign_text), true);
    global.level.rod_charger = true;
  } else {
    _inst = instance_create_layer(_area.x + 16, _area.y + 14, "ObjsHigher_" + _area.floor_level_str, obj_item_kinstone_main, { Index: kinstone_pick_index(), room_index: _room_index });
    var _color = get_property_value(_area.properties, "Color");
    if (_color != -1) {
      with (_inst) {
        switch (_color) {
          case "G":
            kinstone_main_set_index(KINSTONE_COLOR.GREEN);
            break;
          case "B":
            kinstone_main_set_index(KINSTONE_COLOR.BLUE);
            break;
          case "R":
            kinstone_main_set_index(KINSTONE_COLOR.RED);
            break;
          case "Y":
            kinstone_main_set_index(KINSTONE_COLOR.GOLD);
            break;
          case "Random":
            kinstone_main_set_index(irandom(3));
            break;
        }
      }
    }
    sign_create(_area.x + 16, _area.y + 32, text_get(global.kinstone_sign_text), true);
  }

  // Add kinstone to large map items so we can draw the icon if Link has a compass
  ds_list_add(global.large_map_items, _inst);
}

/// @function forced_altar_draw(_area)
/// @desc Draws a fixed altar with its stairs and creates its walls.
/// @self Id.Instance
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
function forced_altar_draw(_area) {
  // First clear any blood or bones that may have been drawn in floor draw function which would be on water layer above
  clear_tile_block(global.tmid_water_upper, _area.x, _area.y, _area.tile_w, _area.tile_h);
  clear_tile_block(global.tmid_water_lower, _area.x, _area.y, _area.tile_w, _area.tile_h);

  // Draw floor
  for (var _y = 0; _y < _area.tile_h; _y++) {
    for (var _x = 0; _x < _area.tile_w; _x++) {
      var _floor_x = _area.x + (_x * 8);
      var _floor_y = _area.y + (_y * 8);
      draw_tile_block(_area.floor_tmid, _floor_x, _floor_y, 111, LEVEL_TILES_Y + 2, 1, 1);
    }
  }

  // Draw Corners
  draw_tile_block(_area.wall_tmid, _area.x, _area.y, 110, LEVEL_TILES_Y + 1, 1, 1); // TL
  draw_tile_block(_area.wall_tmid, _area.x + _area.w - 8, _area.y, 112, LEVEL_TILES_Y + 1, 1, 1); // TR
  draw_tile_block(_area.wall_tmid, _area.x, _area.y + _area.h - 8, 110, LEVEL_TILES_Y + 3, 1, 1); // BL
  draw_tile_block(_area.wall_tmid, _area.x + _area.w - 8, _area.y + _area.h - 8, 112, LEVEL_TILES_Y + 3, 1, 1); // BR

  // Draw Top
  for (var _x = 0; _x < _area.tile_w - 2; _x++) {
    var _side_x = _area.x + 8 + (_x * 8);
    draw_tile_block(_area.wall_tmid, _side_x, _area.y, 111, LEVEL_TILES_Y + 1, 1, 1);
  }
  var _wall_inst = wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, 1);
  _wall_inst.block_projectiles = false;
  _wall_inst.block_items = false;

  var _side_xr;
  // Draw L/R sides
  for (var _y = 0; _y < _area.tile_h - 2; _y++) {
    _side_xr = _area.x + _area.w - 8;
    var _side_y = _area.y + 8 + (_y * 8);

    draw_tile_block(_area.wall_tmid, _area.x, _side_y, 110, LEVEL_TILES_Y + 2, 1, 1);
    draw_tile_block(_area.wall_tmid, _side_xr, _side_y, 112, LEVEL_TILES_Y + 2, 1, 1);
  }
  _wall_inst = wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, 1, _area.tile_h);
  _wall_inst.block_projectiles = false;
  _wall_inst.block_items = false;
  _wall_inst = wall_obj_create("Objs_" + _area.floor_level_str, _side_xr, _area.y, 1, _area.tile_h);
  _wall_inst.block_projectiles = false;
  _wall_inst.block_items = false;

  // Draw Stairs
  var _stairs_w = _area.tile_w - 6;
  var _stairs_x = _area.x + (4 * (_area.tile_w - _stairs_w));
  var _stairs_y = _area.y + _area.h - 16;
  for (var _y = 0; _y < 2; _y++) {
    for (var _x = 0; _x < _stairs_w; _x++) {
      var _sx = _stairs_x + (_x * 8);
      var _sy = _stairs_y + (_y * 8);
      draw_tile_block(_area.floor_tmid, _sx, _sy, 111, LEVEL_TILES_Y, 1, 1);
    }
  }

  // Place an EnemyWall on stairs to prevent enemies from going through them
  //**Replace with wall_obj_create
  var _inst = wall_obj_create("Objs_" + _area.floor_level_str, _stairs_x, _stairs_y, _stairs_w, 2);
  _inst.floor_level = get_floor_level_id(_area.floor_level_str);
  _inst.block_link = false;
  _inst.block_link_carry = false;
  _inst.block_projectiles = false;
  _inst.block_items = false;

  // Draw Stair Edges
  draw_tile_block(_area.wall_tmid, _stairs_x - 8, _stairs_y, 112, LEVEL_TILES_Y, 1, 1); // TL
  draw_tile_block(_area.wall_tmid, _stairs_x + (_stairs_w * 8), _stairs_y, 110, LEVEL_TILES_Y, 1, 1); // TR
  draw_tile_block(_area.wall_tmid, _stairs_x - 8, _stairs_y + 8, 112, LEVEL_TILES_Y + 3, 1, 1); // BL
  draw_tile_block(_area.wall_tmid, _stairs_x + (_stairs_w * 8), _stairs_y + 8, 110, LEVEL_TILES_Y + 3, 1, 1); // TR
  _wall_inst = wall_obj_create("Objs_" + _area.floor_level_str, _stairs_x - 8, _stairs_y, 1, 2);
  _wall_inst.block_projectiles = false;
  _wall_inst.block_items = false;
  _wall_inst = wall_obj_create("Objs_" + _area.floor_level_str, _stairs_x + (_stairs_w * 8), _stairs_y, 1, 2);
  _wall_inst.block_projectiles = false;
  _wall_inst.block_items = false;

  // Draw Bottom Sides
  var _side_len = (_area.tile_w - _stairs_w - 4) / 2;

  for (var _x = 0; _x < _side_len; _x++) {
    draw_tile_block(_area.wall_tmid, _area.x + 8 + (_x * 8), _stairs_y + 8, 111, LEVEL_TILES_Y + 3, 1, 1);
    draw_tile_block(_area.wall_tmid, _stairs_x + (_stairs_w * 8) + 8 + (_x * 8), _stairs_y + 8, 111, LEVEL_TILES_Y + 3, 1, 1);
  }
  _wall_inst = wall_obj_create("Objs_" + _area.floor_level_str, _stairs_x - 16, _stairs_y + 8, 2, 1);
  _wall_inst.block_projectiles = false;
  _wall_inst.block_items = false;
  _wall_inst = wall_obj_create("Objs_" + _area.floor_level_str, _stairs_x + (_stairs_w * 8), _stairs_y + 8, 2, 1);
  _wall_inst.block_projectiles = false;
  _wall_inst.block_items = false;
}

/// @function forced_shop_create(_area, _room_index)
/// @desc Creates a shop, draws its counter and creates its walls.
/// @self Id.Instance
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
/// @param {Real} _room_index Index of the room in global.level.Rooms
function forced_shop_create(_area, _room_index) {
  var _shop_type = get_shop_type(_area.type);
  var _shop_inst = instance_create_layer(_area.x, _area.y, "ObjsFloor_" + _area.floor_level_str, obj_shop, { room_index: _room_index, shop_w: _area.w, shop_h: _area.h, shop_type: _shop_type });

  var _wall_inst;
  switch (_shop_type) {
    case SHOP_TYPES.WEAPONS:
    case SHOP_TYPES.FOODS:
    case SHOP_TYPES.POTIONS:
    case SHOP_TYPES.TREASURES:
    case SHOP_TYPES.MAGIC:
    case SHOP_TYPES.BOMBS:
      _wall_inst = forced_shop_draw_counter(_area, _shop_inst);

      break;

    case SHOP_TYPES.VARIOUS:
      // Draw floor

      _wall_inst = forced_shop_draw_rug(_area, _shop_inst);

      break;
  }

  _wall_inst.shop_inst = _shop_inst;
  _wall_inst.block_projectiles = false;
}

/// @function forced_shop_draw_counter(_area, _shop_inst)
/// @desc Draws the L-shaped counter of a shop that sells one kind of item.
/// @self Id.Instance
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
/// @param {Id.Instance} _shop_inst Shop the rug or counter belongs to
/// @return {Id.Instance} The wall in front of the shop
function forced_shop_draw_counter(_area, _shop_inst) {
  // Draw bar
  // TL
  draw_tile_block(_area.wall_tmid, _area.x, _area.y, 82, VILLAGE_TILES_Y + 4, 1, 1);
  // TR
  draw_tile_block(_area.wall_tmid, _area.x2, _area.y, 84, VILLAGE_TILES_Y + 4, 1, 1);
  // BL
  draw_tile_block(_area.wall_tmid, _area.x, _area.y2 - 8, 82, VILLAGE_TILES_Y + 5, 1, 2);
  // BL
  draw_tile_block(_area.wall_tmid, _area.x2, _area.y2 - 8, 84, VILLAGE_TILES_Y + 5, 1, 2);

  // Sides
  draw_tile_block(_area.wall_tmid, _area.x, _area.y + 8, 81, VILLAGE_TILES_Y + 5, 1, 1); // L
  draw_tile_block(_area.wall_tmid, _area.x2, _area.y + 8, 80, VILLAGE_TILES_Y + 5, 1, 1); // R

  // Top/Bottom/counter edges
  for (var i = 0; i < _area.tile_w - 2; i++) {
    draw_tile_block(_area.wall_tmid, _area.x + 8 + (i * 8), _area.y, 83, VILLAGE_TILES_Y + 4, 1, 1); // Top
    draw_tile_block(_area.wall_tmid, _area.x + 8 + (i * 8), _area.y + 8, 85, VILLAGE_TILES_Y + 4, 1, 1); // Counter
    draw_tile_block(_area.wall_tmid, _area.x + 8 + (i * 8), _area.y2 - 8, 83, VILLAGE_TILES_Y + 5, 1, 2); // Bottom
  }

  // Create wall obj
  var _wall_inst = wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _shop_inst.tile_w, _shop_inst.tile_h - 1,,, obj_shop_wall);

  return _wall_inst;
}

/// @function forced_shop_draw_rug(_area, _shop_inst)
/// @desc Draws the rug of a travelling shop that sells various items.
/// @self Id.Instance
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
/// @param {Id.Instance} _shop_inst Shop the rug or counter belongs to
/// @return {Id.Instance} The wall in front of the shop
function forced_shop_draw_rug(_area, _shop_inst) {
  // First clear any blood or bones that may have been drawn in floor draw function which would be on water layer above
  clear_tile_block(global.tmid_water_upper, _area.x, _area.y, _area.tile_w, _area.tile_h);
  clear_tile_block(global.tmid_water_lower, _area.x, _area.y, _area.tile_w, _area.tile_h);

  // TL Corner
  draw_tile_block(_area.floor_tmid, _area.x, _area.y, 15, 0, 1, 1);
  // TR Corner
  draw_tile_block(_area.floor_tmid, _area.x2, _area.y, 17, 0, 1, 1);
  // BL Corner
  draw_tile_block(_area.floor_tmid, _area.x, _area.y2, 15, 2, 1, 1);
  // BR Corner
  draw_tile_block(_area.floor_tmid, _area.x2, _area.y2, 17, 2, 1, 1);

  // Top & Bottom Edges
  for (var _x = 1; _x < _area.tile_w - 1; _x++) {
    var _floor_x = _area.x + (_x * 8);
    draw_tile_block(_area.floor_tmid, _floor_x, _area.y, 16, 0, 1, 1);
    draw_tile_block(_area.floor_tmid, _floor_x, _area.y2, 16, 2, 1, 1);
  }

  // Top & Bottom Edges
  for (var _y = 1; _y < _area.tile_h - 1; _y++) {
    var _floor_y = _area.y + (_y * 8);
    draw_tile_block(_area.floor_tmid, _area.x, _floor_y, 15, 1, 1, 1);
    draw_tile_block(_area.floor_tmid, _area.x2, _floor_y, 17, 1, 1, 1);
  }

  // Main floor
  for (var _y = 1; _y < _area.tile_h - 1; _y++) {
    for (var _x = 1; _x < _area.tile_w - 1; _x++) {
      var _floor_x = _area.x + (_x * 8);
      var _floor_y = _area.y + (_y * 8);
      draw_tile_block(_area.floor_tmid, _floor_x, _floor_y, 16, 1, 1, 1);
    }
  }

  // Add shop to large map items so we can draw the icon if Link has a compass
  ds_list_add(global.large_map_items, _shop_inst);

  // Create wall obj
  var _wall_inst = wall_obj_create("Objs_" + _area.floor_level_str, _area.x + 8, _area.y + 8, _shop_inst.tile_w - 2, _shop_inst.tile_h - 2,,, obj_shop_wall);

  global.level.shop_count++;

  return _wall_inst;
}

/// @function forced_pond_create(_area, _room_index)
/// @desc Creates a gem pond or wish pond and draws its edge.
/// @self Id.Instance
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
/// @param {Real} _room_index Index of the room in global.level.Rooms
function forced_pond_create(_area, _room_index) {
  var _feature_inst = instance_create_layer(_area.x + 8, _area.y + 8, "ObjsFloor_" + _area.floor_level_str, obj_gem_pond_water, { room_index: _room_index, W: _area.w - 16, H: _area.h - 16, tile_gid: _area.gid });

  // Draw Corners
  draw_tile_block(_area.wall_tmid, _area.x, _area.y, 110, LEVEL_TILES_Y + 1, 1, 1); // TL
  draw_tile_block(_area.wall_tmid, _area.x + _area.w - 8, _area.y, 112, LEVEL_TILES_Y + 1, 1, 1); // TR
  draw_tile_block(_area.wall_tmid, _area.x, _area.y + _area.h - 8, 110, LEVEL_TILES_Y + 3, 1, 1); // BL
  draw_tile_block(_area.wall_tmid, _area.x + _area.w - 8, _area.y + _area.h - 8, 112, LEVEL_TILES_Y + 3, 1, 1); // BR

  // Draw Top//bottom
  for (var _x = 0; _x < _area.tile_w - 2; _x++) {
    var _side_x = _area.x + 8 + (_x * 8);
    draw_tile_block(_area.wall_tmid, _side_x, _area.y, 111, LEVEL_TILES_Y + 1, 1, 1);
    draw_tile_block(_area.wall_tmid, _side_x, _area.y + _area.h - 8, 111, LEVEL_TILES_Y + 3, 1, 1);
  }

  // Draw L/R sides
  for (var _y = 0; _y < _area.tile_h - 2; _y++) {
    var _side_xr = _area.x + _area.w - 8;
    var _side_y = _area.y + 8 + (_y * 8);

    draw_tile_block(_area.wall_tmid, _area.x, _side_y, 110, LEVEL_TILES_Y + 2, 1, 1);
    draw_tile_block(_area.wall_tmid, _side_xr, _side_y, 112, LEVEL_TILES_Y + 2, 1, 1);
  }

  var _wall_inst = wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
  _wall_inst.block_projectiles = false;
  _wall_inst.block_items = false;

  // sign
  var _sign_text = "";
  switch (_area.gid) {
    case TEMPLATE_OBJ_GID.GEM_POND:
      _sign_text = text_get("sign.gem_pond");
      // Add GemPond to large map items so we can draw the icon if Link has a compass
      ds_list_add(global.large_map_items, _feature_inst);
      break;
    case TEMPLATE_OBJ_GID.WISH_POND:
      _sign_text = text_get("sign.wishing_pond");
      break;
  }

  sign_create(_area.x + 24, _area.y + _area.h + 16, _sign_text);
}

/// @function forced_rupees_create(_area)
/// @desc Fills an area with rupees of one value.
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
function forced_rupees_create(_area) {
  var _rupee_count_w = _area.tile_w / 2;
  var _rupee_count_h = _area.tile_h / 2;
  var _pattern_size = global.rupee_pattern_size_id[_rupee_count_w][_rupee_count_h];
  var _patterns = array_length(global.rupee_patterns[_pattern_size]);
  var _pattern = irandom(_patterns - 1);
  var _pattern_array = global.rupee_patterns[_pattern_size, _pattern];

  for (var _rupee_y = 0; _rupee_y < _rupee_count_h; _rupee_y++) {
    for (var _rupee_x = 0; _rupee_x < _rupee_count_w; _rupee_x++) {
      var _pattern_symbol = string_char_at(_pattern_array[_rupee_y], _rupee_x + 1);

      var _rupee_pos_x = _area.x + (_rupee_x * 16);
      var _rupee_pos_y = _area.y + (_rupee_y * 16);

      var _spawn_rupee = false;
      var _spawn_treasure = false;

      switch (_pattern_symbol) {
        case "0":
          _spawn_rupee = true;
          break;

        case "T":
          if (_spawn_treasure) {} else {
            _spawn_rupee = true;
          }
          break;

        case "t":
          if (_spawn_treasure) {}
          break;
      }

      if (_spawn_rupee) {
        var _spawned_inst = instance_create_layer(_rupee_pos_x + 8, _rupee_pos_y + 14, "Objs_" + _area.floor_level_str, obj_item_rupee, { from: ITEM_FROM.POT });
        with (_spawned_inst) {
          setup = false;
          rupee_init(_area.gid == TEMPLATE_OBJ_GID.RUPEE5 ? 5 : (_area.gid == TEMPLATE_OBJ_GID.RUPEE10 ? 10 : 20));
          var _floor_level = get_floor_level_id(_area.floor_level_str);
        }
      }
    }
  }
}

/// @function forced_fairy_create(_area, _room_index)
/// @desc Creates a fairy fountain with a small or large fairy.
/// @self Id.Instance
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
/// @param {Real} _room_index Index of the room in global.level.Rooms
function forced_fairy_create(_area, _room_index) {
  if (chance_roll(CHANCE_LARGE_FAIRY)) {
    var _spawned_inst = instance_create_layer(_area.x + 16, _area.y + 14, "Objs_" + _area.floor_level_str, obj_fairy_health, { room_index: _room_index });
    ds_list_add(global.large_map_items, _spawned_inst);
  } else {
    repeat (choose(2, 3)) {
      var _spawned_inst = instance_create_layer(_area.x + irandom_range(-8, 40), _area.y + irandom_range(16, 64), "Objs_" + _area.floor_level_str, obj_item_fairy, { from: ITEM_FROM.POT });
      _spawned_inst.setup = false;
      _spawned_inst.contain_x1 = _area.x - 8;
      _spawned_inst.contain_x2 = _area.x + 40;
      _spawned_inst.contain_y1 = _area.y + 16;
      _spawned_inst.contain_y2 = _area.y + 64;
      ds_list_add(global.large_map_items, _spawned_inst);
    }
  }

  var _monument1_x = _area.x - 48;
  var _monument2_x = _area.x + 48;
  var _monument_y = _area.y + 48;

  draw_tile_block(_area.wall_tmid, _monument1_x, _monument_y, 28, 0, 4, 4);
  wall_obj_create("Objs_" + _area.floor_level_str, _monument1_x, _monument_y, 4, 4);

  draw_tile_block(_area.wall_tmid, _monument2_x, _monument_y, 28, 0, 4, 4);
  wall_obj_create("Objs_" + _area.floor_level_str, _monument2_x, _monument_y, 4, 4);
}

/// @function forced_house_create(_area)
/// @desc Draws a house and creates its door and walls.
/// @self Id.Instance
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
function forced_house_create(_area) {
  var _wall_style = get_property_value(_area.properties, "Walls");
  var _roof_style = get_property_value(_area.properties, "Roof");

  // only use style 1(grass house) if house is exactly 12 tiles wide
  if (_wall_style == 1 && _area.tile_w != 12)
    _wall_style = 0;

  var _roof_x2 = _area.x + (_area.tile_w * 8) - 8;
  var _roof_y2 = _area.y + (_area.tile_h * 8) - 32;

  forced_house_draw_roof(_area, _roof_style, _roof_x2, _roof_y2);

  var _wall_y = _area.y + (_area.tile_h * 8) - 24;
  var _wall_x2 = _area.x + (_area.tile_w * 8) - 8;
  var _door_x = _area.x + (floor(_area.tile_w / 2) * 8) - 16;
  var _door_y = _wall_y - 16;

  // Determine which Room index the door will warp to
  var _door_warp_template_id = get_property_value(_area.properties, "House");

  var _template_class, _template_sub_class;
  switch (global.level.Index) {
    case DUNGEON_LEVEL.VILLAGE:
      _template_class = ROOM_TEMPLATE_CLASS.VILLAGE;
      _template_sub_class = ROOM_TEMPLATE_CLASS_VILLAGE.HOUSE;
      break;

    case DUNGEON_LEVEL.MINES:
      _template_class = ROOM_TEMPLATE_CLASS.MINES;
      _template_sub_class = ROOM_TEMPLATE_CLASS_MINES.HOUSE;
      break;
  }

  var _template_array = global.templates_room[_template_class][_template_sub_class];
  var _door_warp_template_index;
  for (var _room_template_index = 0; _room_template_index < global.templates_room_count[_template_class][_template_sub_class]; _room_template_index++) {
    var _template = _template_array[_room_template_index];
    if (_template.id == _door_warp_template_id) {
      _door_warp_template_index = _room_template_index;
      break;
    }
  }
  var _house_map_grid_x = get_property_value(_template_array[_door_warp_template_index][$ "properties"], "House_MapGridX");
  var _house_map_grid_y = get_property_value(_template_array[_door_warp_template_index][$ "properties"], "House_MapGridY");
  var _door_room_index_warp = global.level.map_room_index[_house_map_grid_y][_house_map_grid_x];
  forced_house_draw_front(_area, _house_map_grid_x, _house_map_grid_y, _door_room_index_warp, _wall_style, _wall_y, _wall_x2, _door_x, _door_y);

  var _wall1_tile_w = _area.tile_w - ((_door_x - _area.x) / 8) - 3;
  var _wall2_tile_w = _area.tile_w - _wall1_tile_w - 2;
  var _door_wall_inst = wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y + 8, _wall1_tile_w, _area.tile_h - 2);
  _door_wall_inst.block_link_carry = true;
  wall_obj_create("Objs_" + _area.floor_level_str, _door_x + 24, _area.y + 8, _wall2_tile_w, _area.tile_h - 2);
  wall_obj_create("Objs_" + _area.floor_level_str, _door_x + 8, _area.y + 8, 2, 2);
}

/// @function forced_house_draw_roof(_area, _roof_style, _roof_x2, _roof_y2)
/// @desc Draws the roof of a house in the style set in the template.
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
/// @param {Real} _roof_style Roof look: 0 blue, 1 red, 2 arcade, 3 grass, 4 mines, 6 green
/// @param {Real} _roof_x2 X position of the last roof tile
/// @param {Real} _roof_y2 Y position of the last roof row
function forced_house_draw_roof(_area, _roof_style, _roof_x2, _roof_y2) {
  switch (_roof_style) {
    case 0: // Regular blue
    case 1: // Regular red
    case 2: // Arcade
    case 6: // Regular green

      forced_house_draw_tiled_roof(_area, _roof_style, _roof_x2, _roof_y2);

      break;

    case 3: // Grass

      forced_house_draw_grass_roof(_area, _roof_x2, _roof_y2);

      break;

    case 4: // wood

      forced_house_draw_mine_roof(_area, _roof_x2, _roof_y2);

      break;
  }
}

/// @function forced_house_draw_tiled_roof(_area, _roof_style, _roof_x2, _roof_y2)
/// @desc Draws a blue, red, green or arcade roof.
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
/// @param {Real} _roof_style Roof look: 0 blue, 1 red, 2 arcade, 3 grass, 4 mines, 6 green
/// @param {Real} _roof_x2 X position of the last roof tile
/// @param {Real} _roof_y2 Y position of the last roof row
function forced_house_draw_tiled_roof(_area, _roof_style, _roof_x2, _roof_y2) {
  var _x_offset = 0;
  var _y_offset = 0;
  switch (_roof_style) {
    case 1:
      _x_offset = 7;
      break;
    case 2:
      _y_offset = 8;
      break;
    case 6:
      _x_offset = 18;
      _y_offset = 3;
      break;
  }

  var _tile_start_y = VILLAGE_TILES_Y + _y_offset;

  // TL corner
  draw_tile_block(global.tmid_tiles_higher, _area.x, _area.y, _x_offset, _tile_start_y, 3, 1);

  // top//bottom edge
  for (var _x = 0; _x < _area.tile_w - 6; _x++) {
    draw_tile_block(global.tmid_tiles_higher, _area.x + 24 + (_x * 8), _area.y, 3 + _x_offset, _tile_start_y, 1, 1); // top
    draw_tile_block(global.tmid_tiles_higher, _area.x + 24 + (_x * 8), _roof_y2 - 24, 3 + _x_offset, _tile_start_y + 2, 1, 4); // Bottom
  }

  // TR corner
  draw_tile_block(global.tmid_tiles_higher, _roof_x2 - 16, _area.y, 4 + _x_offset, _tile_start_y, 3, 1);

  // Left/Right side
  for (var _y = 0; _y < _area.tile_h - 8; _y++) {
    draw_tile_block(global.tmid_tiles_higher, _area.x, _area.y + 8 + (_y * 8), _x_offset, _tile_start_y + 1, 3, 1); // Left
    draw_tile_block(global.tmid_tiles_higher, _roof_x2 - 16, _area.y + 8 + (_y * 8), 4 + _x_offset, _tile_start_y + 1, 3, 1); // Right
  }

  // Bottom Left corner
  draw_tile_block(global.tmid_tiles_higher, _area.x, _roof_y2 - 24, _x_offset, _tile_start_y + 2, 3, 4);

  // BottomRight Corner
  draw_tile_block(global.tmid_tiles_higher, _roof_x2 - 16, _roof_y2 - 24, 4 + _x_offset, _tile_start_y + 2, 3, 4);

  // Top
  for (var _y = 0; _y < _area.tile_h - 8; _y++) {
    for (var _x = 0; _x < _area.tile_w - 6; _x++) {
      var _pos_x = _area.x + 24 + (_x * 8);
      var _pos_y = _area.y + 8 + (_y * 8);
      draw_tile_block(global.tmid_tiles_higher, _pos_x, _pos_y, 3 + _x_offset, _tile_start_y + 1, 1, 1);
    }
  }

  // Four Cirlces
  draw_tile_block(_area.decor_tmid, _area.x + 24, _area.y + 8, 7, _tile_start_y + 6, 1, 1);
  draw_tile_block(_area.decor_tmid, _roof_x2 - 24, _area.y + 8, 7, _tile_start_y + 6, 1, 1);
  draw_tile_block(_area.decor_tmid, _area.x + 24, _roof_y2 - 32, 7, _tile_start_y + 6, 1, 1);
  draw_tile_block(_area.decor_tmid, _roof_x2 - 24, _roof_y2 - 32, 7, _tile_start_y + 6, 1, 1);
}

/// @function forced_house_draw_grass_roof(_area, _roof_x2, _roof_y2)
/// @desc Draws a grass roof.
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
/// @param {Real} _roof_x2 X position of the last roof tile
/// @param {Real} _roof_y2 Y position of the last roof row
function forced_house_draw_grass_roof(_area, _roof_x2, _roof_y2) {
  // TL corner
  draw_tile_block(global.tmid_tiles_higher, _area.x, _area.y, 7, VILLAGE_TILES_Y + 8, 1, 1);

  // top//bottom edge
  for (var _x = 0; _x < _area.tile_w - 2; _x++) {
    var _x_pos = _area.x + 8 + (_x * 8);
    var _x_tile = 8 + (_x mod 2);
    draw_tile_block(global.tmid_tiles_higher, _x_pos, _area.y, _x_tile, VILLAGE_TILES_Y + 8, 1, 1); // top
    draw_tile_block(global.tmid_tiles_higher, _x_pos, _roof_y2, _x_tile, VILLAGE_TILES_Y + 11, 1, 1); // Bottom
  }

  // TR corner
  draw_tile_block(global.tmid_tiles_higher, _area.x + (_area.tile_w * 8) - 8, _area.y, 10, VILLAGE_TILES_Y + 8, 1, 1);

  // Left/Right side
  for (var _y = 0; _y < _area.tile_h - 4; _y++) {
    var _pos_y = _area.y + 8 + (_y * 8);
    draw_tile_block(global.tmid_tiles_higher, _area.x, _pos_y, 7, VILLAGE_TILES_Y + 9, 1, 1); // Left
    draw_tile_block(global.tmid_tiles_higher, _roof_x2, _pos_y, 10, VILLAGE_TILES_Y + 9, 1, 1); // Right
  }

  // Bottom Left corner
  draw_tile_block(global.tmid_tiles_higher, _area.x, _roof_y2, 7, VILLAGE_TILES_Y + 11, 1, 1);

  // BottomRight Corner
  draw_tile_block(global.tmid_tiles_higher, _roof_x2, _roof_y2, 10, VILLAGE_TILES_Y + 11, 1, 1);

  // Top
  for (var _y = 0; _y < _area.tile_h - 5; _y++) {
    for (var _x = 0; _x < _area.tile_w - 2; _x++) {
      var _pos_x = _area.x + 8 + (_x * 8);
      var _pos_y = _area.y + 8 + (_y * 8);
      draw_tile_block(global.tmid_tiles_higher, _pos_x, _pos_y, 8 + (_x mod 2), VILLAGE_TILES_Y + 9 + (_y mod 2), 1, 1);
    }
  }
}

/// @function forced_house_draw_mine_roof(_area, _roof_x2, _roof_y2)
/// @desc Draws the roof of a house in the mines.
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
/// @param {Real} _roof_x2 X position of the last roof tile
/// @param {Real} _roof_y2 Y position of the last roof row
function forced_house_draw_mine_roof(_area, _roof_x2, _roof_y2) {
  // TL corner
  draw_tile_block(global.tmid_tiles_higher, _area.x, _area.y, 11, VILLAGE_TILES_Y + 6, 1, 1);

  // top//bottom edge
  for (var _x = 0; _x < _area.tile_w - 2; _x++) {
    var _x_pos = _area.x + 8 + (_x * 8);
    draw_tile_block(global.tmid_tiles_higher, _x_pos, _area.y, 12, VILLAGE_TILES_Y + 6, 1, 1); // top
    draw_tile_block(global.tmid_tiles_higher, _x_pos, _roof_y2, 12, VILLAGE_TILES_Y + 8, 1, 1); // Bottom
  }

  // TR corner
  draw_tile_block(global.tmid_tiles_higher, _area.x + (_area.tile_w * 8) - 8, _area.y, 13, VILLAGE_TILES_Y + 6, 1, 1);

  // Left/Right side
  for (var _y = 0; _y < _area.tile_h - 4; _y++) {
    var _pos_y = _area.y + 8 + (_y * 8);
    draw_tile_block(global.tmid_tiles_higher, _area.x, _pos_y, 11, VILLAGE_TILES_Y + 7, 1, 1); // Left
    draw_tile_block(global.tmid_tiles_higher, _roof_x2, _pos_y, 13, VILLAGE_TILES_Y + 7, 1, 1); // Right
  }

  // Bottom Left corner
  draw_tile_block(global.tmid_tiles_higher, _area.x, _roof_y2, 11, VILLAGE_TILES_Y + 8, 1, 1);

  // BottomRight Corner
  draw_tile_block(global.tmid_tiles_higher, _roof_x2, _roof_y2, 13, VILLAGE_TILES_Y + 8, 1, 1);

  // Top
  for (var _y = 0; _y < _area.tile_h - 5; _y++) {
    for (var _x = 0; _x < _area.tile_w - 2; _x++) {
      var _pos_x = _area.x + 8 + (_x * 8);
      var _pos_y = _area.y + 8 + (_y * 8);
      draw_tile_block(global.tmid_tiles_higher, _pos_x, _pos_y, 12, VILLAGE_TILES_Y + 7, 1, 1);
    }
  }
}

/// @function forced_house_draw_front(_area, _house_map_grid_x, _house_map_grid_y, _door_room_index_warp, _wall_style, _wall_y, _wall_x2, _door_x, _door_y)
/// @desc Draws the front wall of a house and creates its door.
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
/// @param {Real} _house_map_grid_x Grid x of the room behind the door
/// @param {Real} _house_map_grid_y Grid y of the room behind the door
/// @param {Real} _door_room_index_warp Index of the room behind the door
/// @param {Real} _wall_style Wall look: 0 regular, 1 arcade, 2 grass, 3 mines
/// @param {Real} _wall_y Y position of the wall
/// @param {Real} _wall_x2 X position of the last wall tile
/// @param {Real} _door_x X position of the door
/// @param {Real} _door_y Y position of the door
function forced_house_draw_front(_area, _house_map_grid_x, _house_map_grid_y, _door_room_index_warp, _wall_style, _wall_y, _wall_x2, _door_x, _door_y) {
  switch (_wall_style) {
    case 0: // regular
    case 1: // arcade

      var _tile_start_y = VILLAGE_TILES_Y + (_wall_style == 1 ? 8 : 0);

      // Front Wall
      draw_tile_block(_area.wall_tmid, _area.x, _wall_y, 0, _tile_start_y + 6, 1, 2);

      for (var i = 0; i < _area.tile_w - 2; i++) {
        draw_tile_block(_area.wall_tmid, _area.x + 8 + (i * 8), _wall_y, 1 + (i mod 2), _tile_start_y + 6, 1, 2);
      }

      draw_tile_block(_area.wall_tmid, _wall_x2, _wall_y, 6, _tile_start_y + 6, 1, 2);

      // Door
      draw_tile_block(_area.decor_tmid, _door_x, _door_y, 14, _tile_start_y, 4, 5);
      var _inst = instance_create_layer(_door_x + 8, _door_y + 16, "Objs_" + _area.floor_level_str, obj_house_door);
      _inst.image_index = (_wall_style == 0 ? 0 : 1);
      _inst.house_room_index = _door_room_index_warp;
      _inst.house_x = _house_map_grid_x * 256;
      _inst.house_y = _house_map_grid_y * 256;

      // Windows
      draw_tile_block(_area.decor_tmid, _door_x - 24, _door_y + 16, 8, _tile_start_y + 6, 3, 2);
      draw_tile_block(_area.decor_tmid, _door_x + 32, _door_y + 16, 8, _tile_start_y + 6, 3, 2);

      break;

    case 2: // grass

      // Front Wall

      // Left side
      draw_tile_block(_area.wall_tmid, _area.x, _wall_y, 7, VILLAGE_TILES_Y + 12, 4, 2);

      // Door sides
      draw_tile_block(_area.wall_tmid, _area.x + 32, _wall_y, 10, VILLAGE_TILES_Y + 12, 1, 2);
      draw_tile_block(_area.wall_tmid, _area.x + 56, _wall_y, 7, VILLAGE_TILES_Y + 12, 1, 2);
      // Door
      draw_tile_block(_area.wall_tmid, _area.x + 40, _wall_y, 11, VILLAGE_TILES_Y + 11, 2, 2);
      _inst = instance_create_layer(_door_x + 8, _door_y + 16, "Objs_" + _area.floor_level_str, obj_house_door);
      _inst.image_index = 0;
      _inst.house_room_index = _door_room_index_warp;
      _inst.house_x = _house_map_grid_x * 256;
      _inst.house_y = _house_map_grid_y * 256;
      _inst.passage_area[3] = _inst.y; // The top of the door passage is a little different from the other house doors, so change it here

      // Right side
      draw_tile_block(_area.wall_tmid, _wall_x2 - 24, _wall_y, 7, VILLAGE_TILES_Y + 12, 4, 2);

      break;

    case 3: // red

      // Front Wall

      // Left side
      draw_tile_block(_area.wall_tmid, _area.x, _wall_y, 11, VILLAGE_TILES_Y + 9, 1, 2);

      for (var i = 0; i < _area.tile_w - 2; i++) {
        draw_tile_block(_area.wall_tmid, _area.x + 8 + (i * 8), _wall_y, 12, VILLAGE_TILES_Y + 9, 1, 2);
      }

      // Door
      draw_tile_block(_area.decor_tmid, _door_x, _door_y, 14, VILLAGE_TILES_Y, 4, 5);
      _inst = instance_create_layer(_door_x + 8, _door_y + 16, "Objs_" + _area.floor_level_str, obj_house_door);
      _inst.house_room_index = _door_room_index_warp;
      _inst.house_x = _house_map_grid_x * 256;
      _inst.house_y = _house_map_grid_y * 256;

      // Right side
      draw_tile_block(_area.wall_tmid, _wall_x2, _wall_y, 13, VILLAGE_TILES_Y + 9, 1, 2);

      // Tools
      for (var i = 0; i < (_wall_x2 - _door_x - 32) / 8; i++) {
        draw_tile_block(_area.decor_tmid, _door_x + 32 + (i * 8), _wall_y, 13, VILLAGE_TILES_Y + 11, 1, 2);
      }

      break;
  }
}

/// @function forced_temple_create(_area)
/// @desc Draws the temple and creates its door and walls.
/// @self Id.Instance
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
function forced_temple_create(_area) {
  // TL corner
  draw_tile_block(global.tmid_tiles_highest, _area.x, _area.y, 18, VILLAGE_TILES_Y + 13, 1, 1);

  // Top edge
  for (var _x = 0; _x < 8; _x++) {
    var _x_pos = _area.x + 8 + (_x * 8);
    draw_tile_block(global.tmid_tiles_highest, _x_pos, _area.y, 19, VILLAGE_TILES_Y + 13, 1, 1); // top
  }

  // TR corner
  draw_tile_block(global.tmid_tiles_highest, _area.x2, _area.y, 20, VILLAGE_TILES_Y + 13, 1, 1);

  // Left/Right side
  for (var _y = 0; _y < 3; _y++) {
    var _pos_y = _area.y + 8 + (_y * 8);
    draw_tile_block(global.tmid_tiles_highest, _area.x, _pos_y, 18, VILLAGE_TILES_Y + 14, 1, 1); // Left
    draw_tile_block(global.tmid_tiles_highest, _area.x2, _pos_y, 20, VILLAGE_TILES_Y + 14, 1, 1); // Right
  }
  draw_tile_block(_area.wall_tmid, _area.x + 16, _area.y2 - 32, 18, VILLAGE_TILES_Y + 14, 1, 1); // Left
  draw_tile_block(_area.wall_tmid, _area.x2 - 16, _area.y2 - 32, 20, VILLAGE_TILES_Y + 14, 1, 1); // Right

  // Bottom Left corner
  draw_tile_block(_area.wall_tmid, _area.x, _area.y + 32, 18, VILLAGE_TILES_Y + 15, 1, 1);
  draw_tile_block(_area.wall_tmid, _area.x + 16, _area.y2 - 24, 18, VILLAGE_TILES_Y + 15, 1, 1);

  // Bottom Right corner
  draw_tile_block(_area.wall_tmid, _area.x2, _area.y + 32, 20, VILLAGE_TILES_Y + 15, 1, 1);
  draw_tile_block(_area.wall_tmid, _area.x2 - 16, _area.y2 - 24, 20, VILLAGE_TILES_Y + 15, 1, 1);

  // Bottom edge
  for (var _x = 0; _x < 4; _x++) {
    var _x_pos = _area.x + 24 + (_x * 8);
    draw_tile_block(global.tmid_tiles_highest, _x_pos, _area.y2 - 24, 19, VILLAGE_TILES_Y + 15, 1, 1);
  }
  draw_tile_block(_area.wall_tmid, _area.x + 8, _area.y + 32, 19, VILLAGE_TILES_Y + 15, 1, 1);
  draw_tile_block(_area.wall_tmid, _area.x + 16, _area.y + 32, 17, VILLAGE_TILES_Y + 14, 1, 1);
  draw_tile_block(_area.wall_tmid, _area.x2 - 8, _area.y + 32, 19, VILLAGE_TILES_Y + 15, 1, 1);
  draw_tile_block(_area.wall_tmid, _area.x2 - 16, _area.y + 32, 17, VILLAGE_TILES_Y + 13, 1, 1);

  // Top
  for (var _y = 0; _y < 3; _y++) {
    for (var _x = 0; _x < 8; _x++) {
      var _pos_x = _area.x + 8 + (_x * 8);
      var _pos_y = _area.y + 8 + (_y * 8);
      draw_tile_block(global.tmid_tiles_highest, _pos_x, _pos_y, 19, VILLAGE_TILES_Y + 14, 1, 1);
    }
  }
  for (var _y = 0; _y < 2; _y++) {
    for (var _x = 0; _x < 4; _x++) {
      var _pos_x = _area.x + 24 + (_x * 8);
      var _pos_y = _area.y + 32 + (_y * 8);
      draw_tile_block(global.tmid_tiles_highest, _pos_x, _pos_y, 19, VILLAGE_TILES_Y + 14, 1, 1);
    }
  }

  // columns
  draw_tile_block(_area.wall_tmid, _area.x, _area.y2 - 32, 15, VILLAGE_TILES_Y + 13, 2, 3);
  draw_tile_block(_area.wall_tmid, _area.x2 - 8, _area.y2 - 32, 15, VILLAGE_TILES_Y + 13, 2, 3);
  draw_tile_block(_area.wall_tmid, _area.x + 16, _area.y2 - 16, 15, VILLAGE_TILES_Y + 13, 2, 3);
  draw_tile_block(_area.wall_tmid, _area.x2 - 24, _area.y2 - 16, 15, VILLAGE_TILES_Y + 13, 2, 3);

  // door
  draw_tile_block(_area.wall_tmid, _area.x + 32, _area.y2 - 16, 15, VILLAGE_TILES_Y + 10, 2, 1);
  draw_tile_block(_area.wall_tmid, _area.x + 32, _area.y2 - 8, 17, VILLAGE_TILES_Y + 15, 1, 1);
  draw_tile_block(_area.wall_tmid, _area.x + 40, _area.y2 - 8, 17, VILLAGE_TILES_Y + 15, 1, 1);

  // Determine which Room index the door will warp to

  var _door_warp_template_id = get_property_value(_area.properties, "House");
  var _template_array = global.templates_room[ROOM_TEMPLATE_CLASS.VILLAGE][ROOM_TEMPLATE_CLASS_VILLAGE.HOUSE];
  var _door_warp_template_index;
  for (var _room_template_index = 0; _room_template_index < global.templates_room_count[ROOM_TEMPLATE_CLASS.VILLAGE][ROOM_TEMPLATE_CLASS_VILLAGE.HOUSE]; _room_template_index++) {
    var _template = _template_array[_room_template_index];
    if (_template.id == _door_warp_template_id) {
      _door_warp_template_index = _room_template_index;
      break;
    }
  }
  var _house_map_grid_x = get_property_value(_template_array[_door_warp_template_index][$ "properties"], "House_MapGridX");
  var _house_map_grid_y = get_property_value(_template_array[_door_warp_template_index][$ "properties"], "House_MapGridY");
  var _door_room_index_warp = global.level.map_room_index[_house_map_grid_y][_house_map_grid_x];

  var _inst = instance_create_layer(_area.x + 32, _area.y2 - 16, "Objs_" + _area.floor_level_str, obj_house_door);
  _inst.image_index = 2;
  _inst.house_room_index = _door_room_index_warp;
  _inst.house_x = _house_map_grid_x * 256;
  _inst.house_y = _house_map_grid_y * 256;
  _inst.passage_area[3] = _inst.y; // The top of the door passage is a little different from the other house doors, so change it here

  wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y + 8, 4, _area.tile_h - 3);
  wall_obj_create("Objs_" + _area.floor_level_str, _area.x2 - 24, _area.y + 8, 4, _area.tile_h - 3);
  wall_obj_create("Objs_" + _area.floor_level_str, _area.x + 32, _area.y + 8, 2, 2);

  wall_obj_create("Objs_" + _area.floor_level_str, _area.x + 16, _area.y2 - 8, 2, 2);
  wall_obj_create("Objs_" + _area.floor_level_str, _area.x2 - 24, _area.y2 - 8, 2, 2);
}

/// @function forced_bridge_draw(_area)
/// @desc Draws a bridge, with rails, and creates its walls.
/// @self Id.Instance
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
function forced_bridge_draw(_area) {
  switch (_area.rotation) {
    case 0: // Horizontal

      forced_bridge_draw_horizontal(_area);

      break;

    case 90: // vertical

      forced_bridge_draw_vertical(_area);

      break;
  }
}

/// @function forced_bridge_draw_horizontal(_area)
/// @desc Draws a bridge that is crossed from left to right.
/// @self Id.Instance
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
function forced_bridge_draw_horizontal(_area) {
  // rails
  for (var i = 0; i < _area.tile_w; i++) {
    var _pos_x = _area.x + (i * 8);
    // Top
    draw_tile_block(_area.decor_tmid, _pos_x, _area.y, 27 + (i mod 2), VILLAGE_TILES_Y, 1, 2);
    // Bottom
    draw_tile_block(_area.decor_tmid, _pos_x, _area.y2 - 8, 27 + (i mod 2), VILLAGE_TILES_Y + 3, 1, 2);
  }

  // Floor
  for (var _y = 0; _y < _area.tile_h - 4; _y++) {
    for (var _x = 0; _x < _area.tile_w; _x++) {
      var _pos_x = _area.x + (_x * 8);
      var _pos_y = _area.y + 16 + (_y * 8);
      draw_tile_block(_area.wall_tmid, _pos_x, _pos_y, 28, VILLAGE_TILES_Y + 2, 1, 1);
    }
  }

  // Draw the end rails only if there's no NoEnd_L or NoEnd_R
  if (get_property_value(_area.properties, "NoEnd_L") == -1) {
    // TL
    draw_tile_block(_area.decor_tmid, _area.x, _area.y, 26, VILLAGE_TILES_Y, 1, 2);
    // BL
    draw_tile_block(_area.decor_tmid, _area.x, _area.y2 - 8, 26, VILLAGE_TILES_Y + 3, 1, 2);

    for (var i = 0; i < _area.tile_h - 4; i++) {
      draw_tile_block(_area.decor_tmid, _area.x, _area.y + 16 + (i * 8), 26, VILLAGE_TILES_Y + 2, 1, 1);
    }
  }
  if (get_property_value(_area.properties, "NoEnd_R") == -1) {
    // TR
    draw_tile_block(_area.decor_tmid, _area.x2, _area.y, 29, VILLAGE_TILES_Y, 1, 2);
    // BR
    draw_tile_block(_area.decor_tmid, _area.x2, _area.y2 - 8, 29, VILLAGE_TILES_Y + 3, 1, 2);

    for (var i = 0; i < _area.tile_h - 4; i++) {
      draw_tile_block(_area.decor_tmid, _area.x2, _area.y + 16 + (i * 8), 29, VILLAGE_TILES_Y + 2, 1, 1);
    }
  }

  wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, 1); // Top rail
  wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y2 - 8, _area.tile_w, 1); // Bottom rail
}

/// @function forced_bridge_draw_vertical(_area)
/// @desc Draws a bridge that is crossed from top to bottom.
/// @self Id.Instance
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
function forced_bridge_draw_vertical(_area) {
  // rails
  // TL
  draw_tile_block(_area.decor_tmid, _area.x, _area.y, 30, VILLAGE_TILES_Y, 2, 1);
  for (var i = 0; i < _area.tile_h - 2; i++) {
    var _pos_y = _area.y + 8 + (i * 8);
    // Left
    draw_tile_block(_area.decor_tmid, _area.x, _pos_y, 30, VILLAGE_TILES_Y + 1 + (i mod 2), 2, 1);
    // Right
    draw_tile_block(_area.decor_tmid, _area.x2 - 8, _pos_y, 33, VILLAGE_TILES_Y + 1 + (i mod 2), 2, 1);
  }
  // TR
  draw_tile_block(_area.decor_tmid, _area.x2 - 8, _area.y, 33, VILLAGE_TILES_Y, 2, 1);
  // BL
  draw_tile_block(_area.decor_tmid, _area.x, _area.y2, 30, VILLAGE_TILES_Y + 3, 2, 1);
  // BR
  draw_tile_block(_area.decor_tmid, _area.x2 - 8, _area.y2, 33, VILLAGE_TILES_Y + 3, 2, 1);

  // Floor
  for (var _y = 0; _y < _area.tile_h; _y++) {
    for (var _x = 0; _x < _area.tile_w - 4; _x++) {
      var _pos_x = _area.x + 16 + (_x * 8);
      var _pos_y = _area.y + (_y * 8);
      var _tile = VILLAGE_TILES_Y + (_y == 0 ? 0 : (_y == _area.tile_h - 1 ? 3 : 1));
      draw_tile_block(_area.wall_tmid, _pos_x, _pos_y, 32, _tile, 1, 1);
    }
  }

  wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, 1, _area.tile_h); // Left rail
  wall_obj_create("Objs_" + _area.floor_level_str, _area.x2, _area.y, 1, _area.tile_h); // Right rail
}

/// @function forced_arcade_create(_area, _room_index)
/// @desc Creates the arcade machine named in the template.
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
/// @param {Real} _room_index Index of the room in global.level.Rooms
function forced_arcade_create(_area, _room_index) {
  var _pos_x = _area.x + 12;
  var _pos_y = _area.y + 40;
  var _arcade_type;
  switch (_area.type) {
    case "Pitfall":
      _arcade_type = obj_arcade_pitfall;
      break;
    case "Zerberk":
      _arcade_type = obj_arcade_zerberk;
      break;
    case "PopMachine":
      _arcade_type = obj_pop_machine;
      _pos_x = _area.x;
      _pos_y = _area.y;
      break;
    case "ClawMachine":
      _arcade_type = obj_claw_machine;
      _pos_x = _area.x;
      _pos_y = _area.y;
      break;
    case "Poker":
      _arcade_type = obj_arcade_poker;
      break;
    case "Mothula":
      _arcade_type = obj_arcade_mothula;
      break;
    case "ShredderTV":
      _arcade_type = obj_arcade_shredder_tv;
      break;
    default:
      _arcade_type = obj_arcade_fake;
  }
  var _inst = instance_create_layer(_pos_x, _pos_y, "Objs_" + _area.floor_level_str, _arcade_type, { room_index: _room_index });
}

/// @function forced_bar_draw(_area)
/// @desc Draws one part of a bar counter and creates its wall.
/// @self Id.Instance
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
function forced_bar_draw(_area) {
  switch (_area.gid) {
    case TEMPLATE_OBJ_GID.BAR_CORNER_TL:
      draw_tile_block(_area.wall_tmid, _area.x, _area.y, 82, VILLAGE_TILES_Y + 4, 1, 1);
      draw_tile_block(_area.wall_tmid, _area.x + 8, _area.y, 83, VILLAGE_TILES_Y + 4, 1, 1);
      draw_tile_block(_area.wall_tmid, _area.x, _area.y + 8, 81, VILLAGE_TILES_Y + 5, 1, 1);
      draw_tile_block(_area.wall_tmid, _area.x + 8, _area.y + 8, 80, VILLAGE_TILES_Y + 4, 1, 1);
      // Wall
      var _wall_inst = wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      _wall_inst.block_projectiles = false;
      break;

    case TEMPLATE_OBJ_GID.BAR_CORNER_TR:
      draw_tile_block(_area.wall_tmid, _area.x, _area.y, 83, VILLAGE_TILES_Y + 4, 1, 1);
      draw_tile_block(_area.wall_tmid, _area.x + 8, _area.y, 84, VILLAGE_TILES_Y + 4, 1, 1);
      draw_tile_block(_area.wall_tmid, _area.x, _area.y + 8, 81, VILLAGE_TILES_Y + 4, 1, 1);
      draw_tile_block(_area.wall_tmid, _area.x + 8, _area.y + 8, 80, VILLAGE_TILES_Y + 5, 1, 1);
      // Wall
      _wall_inst = wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      _wall_inst.block_projectiles = false;
      break;

    case TEMPLATE_OBJ_GID.BAR_CORNER_BL:
      draw_tile_block(_area.wall_tmid, _area.x, _area.y, 81, VILLAGE_TILES_Y + 5, 1, 1);
      draw_tile_block(_area.wall_tmid, _area.x + 8, _area.y, 80, VILLAGE_TILES_Y + 6, 1, 1);
      draw_tile_block(_area.wall_tmid, _area.x, _area.y + 8, 82, VILLAGE_TILES_Y + 5, 1, 2);
      draw_tile_block(_area.wall_tmid, _area.x + 8, _area.y + 8, 83, VILLAGE_TILES_Y + 5, 1, 2);
      // Wall
      _wall_inst = wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      _wall_inst.block_projectiles = false;
      break;

    case TEMPLATE_OBJ_GID.BAR_CORNER_BR:
      draw_tile_block(_area.wall_tmid, _area.x, _area.y, 81, VILLAGE_TILES_Y + 6, 1, 1);
      draw_tile_block(_area.wall_tmid, _area.x + 8, _area.y, 80, VILLAGE_TILES_Y + 5, 1, 1);
      draw_tile_block(_area.wall_tmid, _area.x, _area.y + 8, 83, VILLAGE_TILES_Y + 5, 1, 2);
      draw_tile_block(_area.wall_tmid, _area.x + 8, _area.y + 8, 84, VILLAGE_TILES_Y + 5, 1, 2);
      // Wall
      _wall_inst = wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      _wall_inst.block_projectiles = false;
      break;

    case TEMPLATE_OBJ_GID.BAR_HOR:
      // Hor
      for (var i = 0; i < _area.tile_w; i++) {
        var _pos_x = _area.x + (i * 8);
        draw_tile_block(_area.wall_tmid, _pos_x, _area.y, 83, VILLAGE_TILES_Y + 4, 1, 1);
        draw_tile_block(_area.wall_tmid, _pos_x, _area.y + 8, 83, VILLAGE_TILES_Y + 5, 1, 2);
      }
      // Wall
      _wall_inst = wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      _wall_inst.block_projectiles = false;
      break;

    case TEMPLATE_OBJ_GID.BAR_VER:
      // Hor
      for (var i = 0; i < _area.tile_h; i++) {
        var _pos_y = _area.y + (i * 8);
        draw_tile_block(_area.wall_tmid, _area.x + 8, _pos_y, 80, VILLAGE_TILES_Y + 5, 1, 1);
        draw_tile_block(_area.wall_tmid, _area.x, _pos_y, 81, VILLAGE_TILES_Y + 5, 1, 1);
      }
      // Wall
      _wall_inst = wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      _wall_inst.block_projectiles = false;
      break;

    case TEMPLATE_OBJ_GID.BAR_L:
      draw_tile_block(_area.wall_tmid, _area.x, _area.y, 82, VILLAGE_TILES_Y + 4, 1, 1);
      draw_tile_block(_area.wall_tmid, _area.x, _area.y + 8, 82, VILLAGE_TILES_Y + 5, 1, 2);
      // Wall
      _wall_inst = wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      _wall_inst.block_projectiles = false;
      break;

    case TEMPLATE_OBJ_GID.BAR_R:
      draw_tile_block(_area.wall_tmid, _area.x, _area.y, 84, VILLAGE_TILES_Y + 4, 1, 1);
      draw_tile_block(_area.wall_tmid, _area.x, _area.y + 8, 84, VILLAGE_TILES_Y + 5, 1, 2);
      // Wall
      _wall_inst = wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      _wall_inst.block_projectiles = false;
      break;

    case TEMPLATE_OBJ_GID.BAR_T:
      draw_tile_block(_area.wall_tmid, _area.x, _area.y, 82, VILLAGE_TILES_Y + 4, 1, 1);
      draw_tile_block(_area.wall_tmid, _area.x + 8, _area.y, 84, VILLAGE_TILES_Y + 4, 1, 1);
      break;

    case TEMPLATE_OBJ_GID.BAR_B:
      draw_tile_block(_area.wall_tmid, _area.x, _area.y, 82, VILLAGE_TILES_Y + 5, 1, 2);
      draw_tile_block(_area.wall_tmid, _area.x + 8, _area.y, 84, VILLAGE_TILES_Y + 5, 1, 2);
      // Wall
      _wall_inst = wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      _wall_inst.block_projectiles = false;
      break;
  }
}

/// @function forced_npc_create(_area)
/// @desc Creates the villager named in the template.
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
function forced_npc_create(_area) {
  switch (_area.type) {
    default:
      // The text sheet has the lines of each villager. New villagers use the lines from their room template until they are in the sheet.
      var _name = string_to_snake_case(_area.name);
      var _text_key = "npc." + _name + "." + string(_area.template_id);
      var _inst = instance_create_layer(_area.x, _area.y, "Objs_" + _area.floor_level_str, asset_get_index("obj_" + _name),
        { Name: _area.name,
          dialogue: text_get_lines(_text_key + ".dialogue", split_str_to_array(get_property_value(_area.properties, "Dialogue"), "\n")),
          response: text_get_lines(_text_key + ".response", split_str_to_array(get_property_value(_area.properties, "Response"), "\n")),
          add_wall: get_property_value(_area.properties, "NoWall") == -1
        });
      if (get_property_value(_area.properties, "RandomizeDialogue") != -1) {
        _inst.dialogue = array_shuffle(_inst.dialogue);
      }

      break;

    case "OldLady":
      _inst = instance_create_layer(_area.x + 8, _area.y + 3, "Objs_" + _area.floor_level_str, obj_npc_old_lady);
      break;

    case "ShopKeeper":
      _inst = instance_create_layer(_area.x, _area.y, "Objs_" + _area.floor_level_str, obj_shop_keeper, { shop_type: get_shop_type(_area.name) });
      _inst.sprite_index = asset_get_index("spr_shop_keeper_" + string_to_snake_case(_area.name));
      _inst.x += sprite_get_xoffset(_inst.sprite_index);
      _inst.y += sprite_get_yoffset(_inst.sprite_index);

      break;
  }
}

/// @function forced_pillar_large_draw(_area)
/// @desc Draws a large pillar and creates its wall.
/// @self Id.Instance
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
function forced_pillar_large_draw(_area) {
  // top
  draw_tile_block(global.tmid_tiles_higher, _area.x, _area.y, 30, VILLAGE_TILES_Y + 10, 4, 3);
  draw_tile_block(global.tmid_tiles_higher, _area.x2 - 24, _area.y, 30, VILLAGE_TILES_Y + 10, 4, 3, true);
  for (var i = 0; i < (_area.tile_w - 8) / 2; i++) {
    draw_tile_block(global.tmid_tiles_higher, _area.x + 32 + (i * 8), _area.y, 34 + (i mod 2), VILLAGE_TILES_Y + 10, 1, 3);
    draw_tile_block(global.tmid_tiles_higher, _area.x2 - 32 - (i * 8), _area.y, 34 + (i mod 2), VILLAGE_TILES_Y + 10, 1, 3, true);
  }

  // bases
  draw_tile_block(_area.wall_tmid, _area.x, _area.y + 24, 30, VILLAGE_TILES_Y + 13, 4, 4);
  draw_tile_block(_area.wall_tmid, _area.x2 - 24, _area.y + 24, 30, VILLAGE_TILES_Y + 13, 4, 4);

  // shadow
  for (var i = 0; i < _area.tile_w - 8; i++) {
    draw_tile_block(global.tmid_tiles_higher, _area.x + 32 + (i * 8), _area.y + 40, 35, VILLAGE_TILES_Y + 3, 1, 2);
  }

  wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y + 24, 4, 4);
  wall_obj_create("Objs_" + _area.floor_level_str, _area.x2 - 24, _area.y + 24, 4, 4);
}

/// @function forced_tree_draw(_area)
/// @desc Draws one of the four tree types and creates its wall.
/// @self Id.Instance
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
function forced_tree_draw(_area) {
  switch (_area.gid) {
    case TEMPLATE_OBJ_GID.TREE1:
      for (var _y = 0; _y < floor(_area.tile_h / 4); _y++) {
        for (var _x = 0; _x < floor(_area.tile_w / 4); _x++) {
          var _tree_x = _area.x + (_x * 32);
          var _tree_y = _area.y + (_y * 32);
          draw_tile_block(_area.wall_tmid, _tree_x, _tree_y, 34 + (get_property_value(_area.properties, "Pink") != -1 ? 4 : 0), VILLAGE_TILES_Y + 6, 4, 4);
        }
      }

      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);

      break;

    case TEMPLATE_OBJ_GID.TREE2:
      for (var _y = 0; _y < floor(_area.tile_h / 4); _y++) {
        for (var _x = 0; _x < floor(_area.tile_w / 3); _x++) {
          var _tree_x = _area.x + (_x * 24);
          var _tree_y = _area.y + (_y * 32);
          draw_tile_block(_area.wall_tmid, _tree_x, _tree_y, 47, VILLAGE_TILES_Y, 3, 4);
        }
      }

      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      break;

    case TEMPLATE_OBJ_GID.TREE3:
      for (var _y = 0; _y < floor(_area.tile_h / 3); _y++) {
        for (var _x = 0; _x < floor(_area.tile_w / 2); _x++) {
          var _tree_x = _area.x + (_x * 16);
          var _tree_y = _area.y + (_y * 24);
          draw_tile_block(_area.wall_tmid, _tree_x, _tree_y, 45, VILLAGE_TILES_Y, 2, 3);
        }
      }

      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      break;

    case TEMPLATE_OBJ_GID.TREE4:
      for (var _y = 0; _y < floor(_area.tile_h / 3); _y++) {
        for (var _x = 0; _x < floor(_area.tile_w / 2); _x++) {
          var _tree_x = _area.x + (_x * 16);
          var _tree_y = _area.y + (_y * 24);
          draw_tile_block(_area.wall_tmid, _tree_x, _tree_y, 45, VILLAGE_TILES_Y + 3, 2, 3);
        }
      }

      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      break;
  }
}

/// @function forced_fence_draw(_area)
/// @desc Draws a fence and creates its wall.
/// @self Id.Instance
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
function forced_fence_draw(_area) {
  switch (_area.gid) {
    case TEMPLATE_OBJ_GID.FENCE_HOR:
      for (var _x = 0; _x < _area.tile_w; _x++) {
        var _pos_x = _area.x + (_x * 8);
        if (_x mod 2 == 0)
          draw_tile_block(_area.wall_tmid, _pos_x, _area.y, 26, VILLAGE_TILES_Y + 8, 1, 2);
        else
          draw_tile_block(_area.wall_tmid, _pos_x, _area.y, 27, VILLAGE_TILES_Y + 8, 1, 1);
      }

      var _solid_wall_inst = wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      _solid_wall_inst.block_projectiles = false;
      break;

    case TEMPLATE_OBJ_GID.FENCE_VER:
      for (var _y = 0; _y < floor(_area.tile_h / 2); _y++) {
        var _pos_y = _area.y + (_y * 16);
        draw_tile_block(_area.wall_tmid, _area.x, _pos_y, 29, VILLAGE_TILES_Y + 8, 1, 2);
      }

      draw_tile_block(_area.wall_tmid, _area.x, _area.y2 - 8, 26, VILLAGE_TILES_Y + 8, 1, 2);

      _solid_wall_inst = wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      _solid_wall_inst.block_projectiles = false;

      break;
  }
}

/// @function forced_hedge_draw(_area)
/// @desc Draws one part of a hedge and creates its wall.
/// @self Id.Instance
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
function forced_hedge_draw(_area) {
  switch (_area.gid) {
    // Hedges
    case TEMPLATE_OBJ_GID.HEDGE_TL:
      draw_tile_block(_area.wall_tmid, _area.x, _area.y, 40, VILLAGE_TILES_Y, 2, 2);
      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      break;
    case TEMPLATE_OBJ_GID.HEDGE_TR:
      draw_tile_block(_area.wall_tmid, _area.x, _area.y, 43, VILLAGE_TILES_Y, 2, 2);
      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      break;
    case TEMPLATE_OBJ_GID.HEDGE_BL:
      draw_tile_block(_area.wall_tmid, _area.x, _area.y, 40, VILLAGE_TILES_Y + 3, 2, 3);
      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      break;
    case TEMPLATE_OBJ_GID.HEDGE_BR:
      draw_tile_block(_area.wall_tmid, _area.x, _area.y, 43, VILLAGE_TILES_Y + 3, 2, 3);
      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      break;
    case TEMPLATE_OBJ_GID.HEDGE_HOR:
      for (var i = 0; i < _area.tile_w; i++) {
        draw_tile_block(_area.wall_tmid, _area.x + (i * 8), _area.y, 42, VILLAGE_TILES_Y, 1, 3);
      }
      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      break;
    case TEMPLATE_OBJ_GID.HEDGE_VER:
      for (var i = 0; i < _area.tile_h; i++) {
        draw_tile_block(_area.wall_tmid, _area.x, _area.y + (i * 8), 40, VILLAGE_TILES_Y + 2, 2, 1);
      }
      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      break;
    case TEMPLATE_OBJ_GID.HEDGE_END_T:
      draw_tile_block(_area.wall_tmid, _area.x, _area.y, 40, VILLAGE_TILES_Y, 1, 1);
      draw_tile_block(_area.wall_tmid, _area.x + 8, _area.y, 44, VILLAGE_TILES_Y, 1, 1);
      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      break;
    case TEMPLATE_OBJ_GID.HEDGE_END_B:
      draw_tile_block(_area.wall_tmid, _area.x, _area.y, 40, VILLAGE_TILES_Y + 4, 1, 2);
      draw_tile_block(_area.wall_tmid, _area.x + 8, _area.y, 44, VILLAGE_TILES_Y + 4, 1, 2);
      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      break;
    case TEMPLATE_OBJ_GID.HEDGE_END_L:
      draw_tile_block(_area.wall_tmid, _area.x, _area.y, 40, VILLAGE_TILES_Y, 1, 1);
      draw_tile_block(_area.wall_tmid, _area.x, _area.y + 8, 40, VILLAGE_TILES_Y + 4, 1, 2);
      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      break;
    case TEMPLATE_OBJ_GID.HEDGE_END_R:
      draw_tile_block(_area.wall_tmid, _area.x, _area.y, 44, VILLAGE_TILES_Y, 1, 1);
      draw_tile_block(_area.wall_tmid, _area.x, _area.y + 8, 44, VILLAGE_TILES_Y + 4, 1, 2);
      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      break;
  }
}

/// @function forced_furniture_draw(_area)
/// @desc Draws a piece of household furniture and creates its wall.
/// @self Id.Instance
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
function forced_furniture_draw(_area) {
  switch (_area.gid) {
    case TEMPLATE_OBJ_GID.BED1:
      draw_tile_block(_area.wall_tmid, _area.x, _area.y, 50, VILLAGE_TILES_Y + 4, 4, 6);
      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, 4, 6);
      break;

    case TEMPLATE_OBJ_GID.BED2:
      draw_tile_block(_area.wall_tmid, _area.x, _area.y, 58, VILLAGE_TILES_Y + 4, 4, 5);
      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, 4, 5);
      break;

    case TEMPLATE_OBJ_GID.TABLE1:
      draw_tile_block(_area.decor_tmid, _area.x, _area.y, 50 + (real(_area.type) * 4), VILLAGE_TILES_Y, 4, 4);
      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, 4, 4);
      break;

    case TEMPLATE_OBJ_GID.TABLE2:
      draw_tile_block(_area.wall_tmid, _area.x, _area.y, 66 + (real(_area.type) * 3), VILLAGE_TILES_Y, 3, 4);
      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, 3, 4);
      break;

    case TEMPLATE_OBJ_GID.STOVE1:
      draw_tile_block(_area.decor_tmid, _area.x, _area.y, 72 + (real(_area.type) * 4), VILLAGE_TILES_Y, 4, 4);
      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, 4, 4);
      break;

    case TEMPLATE_OBJ_GID.STOVE2:
      draw_tile_block(_area.decor_tmid, _area.x, _area.y, 80, VILLAGE_TILES_Y, 6, 3);
      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, 6, 3);
      break;

    case TEMPLATE_OBJ_GID.CABINET1:
      draw_tile_block(_area.decor_tmid, _area.x, _area.y, 62, VILLAGE_TILES_Y + 4, 6, 5);
      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, 6, 5);
      break;

    case TEMPLATE_OBJ_GID.CABINET2:
      draw_tile_block(_area.decor_tmid, _area.x, _area.y, 58 + (real(_area.type) * 4), VILLAGE_TILES_Y + 9, 4, 5);
      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, 4, 5);
      break;

    case TEMPLATE_OBJ_GID.CABINET3:
      draw_tile_block(_area.decor_tmid, _area.x, _area.y, 66 + (real(_area.type) * 3), VILLAGE_TILES_Y + 9, 3, 5);
      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, 3, 5);
      break;

    case TEMPLATE_OBJ_GID.FURNITURE1:
      draw_tile_block(_area.decor_tmid, _area.x, _area.y, 58 + (real(_area.type) * 4), VILLAGE_TILES_Y + 14, 4, 3);
      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, 4, 3);
      break;

    case TEMPLATE_OBJ_GID.FURNITURE2:
      draw_tile_block(_area.decor_tmid, _area.x, _area.y, 66 + (real(_area.type) * 2), VILLAGE_TILES_Y + 14, 2, 3);
      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, 2, 3);
      break;

    case TEMPLATE_OBJ_GID.SHELVES:
      draw_tile_block(_area.decor_tmid, _area.x, _area.y, 68, VILLAGE_TILES_Y + 5, 6, 4);
      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y + 8, 6, 3);
      break;

    case TEMPLATE_OBJ_GID.BENCH:
      draw_tile_block(_area.decor_tmid, _area.x, _area.y, 26, VILLAGE_TILES_Y + 6, _area.tile_w, _area.tile_h);
      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      break;

    case TEMPLATE_OBJ_GID.PAINTING:
      draw_tile_block(_area.decor_tmid, _area.x, _area.y, 54, VILLAGE_TILES_Y + 10 + (real(_area.type) * 2), _area.tile_w, _area.tile_h);
      break;

    case TEMPLATE_OBJ_GID.FOOD:
      draw_tile_block(_area.decor_tmid, _area.x, _area.y, 50, VILLAGE_TILES_Y + 14, _area.tile_w, _area.tile_h);
      break;

    case TEMPLATE_OBJ_GID.CRATE:
      draw_tile_block(_area.decor_tmid, _area.x, _area.y, 48, VILLAGE_TILES_Y + 15, _area.tile_w, _area.tile_h);
      wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h);
      break;
  }
}

/// @function forced_mural_draw(_area, _room_index)
/// @desc Draws a wall mural for the direction it faces.
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
/// @param {Real} _room_index Index of the room in global.level.Rooms
function forced_mural_draw(_area, _room_index) {
  switch (_area.gid) {
    case TEMPLATE_OBJ_GID.DECOR_MURAL_T:
      if (_area.type == "Light") {
        var _light_inst = instance_create_layer(_area.x, _area.y + 8, "ObjsDoors_Upper", obj_wall_light, { room_index: _room_index, Location: DIR_TOP, Status: global.challenge_options[CHALLENGE_OPTION.DARKNESS] != CHALLENGE_OPTION_DARKNESS.NO_LIGHTS || get_property_value(_area.properties, "AlwaysLit") != -1 });
        if (CURRENT_ROOM.forced_theme != -1)
          _light_inst.palette_index = CURRENT_ROOM.forced_theme + 1;
      } else {
        draw_tile_block(_area.decor_tmid, _area.x, _area.y, 132, 4 + ((global.level.Index - 1) * 6), 4, 3);
      }
      break;

    case TEMPLATE_OBJ_GID.DECOR_MURAL_B:
      if (_area.type == "Light") {
        var _light_inst = instance_create_layer(_area.x, _area.y, "ObjsDoors_Upper", obj_wall_light, { room_index: _room_index, Location: DIR_BOTTOM, Status: global.challenge_options[CHALLENGE_OPTION.DARKNESS] != CHALLENGE_OPTION_DARKNESS.NO_LIGHTS || get_property_value(_area.properties, "AlwaysLit") != -1 });
        if (CURRENT_ROOM.forced_theme != -1)
          _light_inst.palette_index = CURRENT_ROOM.forced_theme + 1;
      } else {
        draw_tile_block(_area.decor_tmid, _area.x, _area.y, 132, 4 + ((global.level.Index - 1) * 6) + 3, 4, 3);
      }
      break;

    case TEMPLATE_OBJ_GID.DECOR_MURAL_L:
      if (_area.type == "Light") {
        var _light_inst = instance_create_layer(_area.x + 8, _area.y, "ObjsDoors_Upper", obj_wall_light, { room_index: _room_index, Location: DIR_LEFT, Status: global.challenge_options[CHALLENGE_OPTION.DARKNESS] != CHALLENGE_OPTION_DARKNESS.NO_LIGHTS || get_property_value(_area.properties, "AlwaysLit") != -1 });
        if (CURRENT_ROOM.forced_theme != -1)
          _light_inst.palette_index = CURRENT_ROOM.forced_theme + 1;
      } else {
        draw_tile_block(_area.decor_tmid, _area.x, _area.y, 136, 4 + ((global.level.Index - 1) * 6), 3, 4);
      }
      break;

    case TEMPLATE_OBJ_GID.DECOR_MURAL_R:
      if (_area.type == "Light") {
        var _light_inst = instance_create_layer(_area.x, _area.y, "ObjsDoors_Upper", obj_wall_light, { room_index: _room_index, Location: DIR_RIGHT, Status: global.challenge_options[CHALLENGE_OPTION.DARKNESS] != CHALLENGE_OPTION_DARKNESS.NO_LIGHTS || get_property_value(_area.properties, "AlwaysLit") != -1 });
        if (CURRENT_ROOM.forced_theme != -1)
          _light_inst.palette_index = CURRENT_ROOM.forced_theme + 1;
      } else {
        draw_tile_block(_area.decor_tmid, _area.x, _area.y, 139, 4 + ((global.level.Index - 1) * 6), 3, 4);
      }
      break;
  }
}

/// @function forced_tree_large_draw(_obj_x, _obj_y, _obj_tile_w, _obj_gid)
/// @desc Draws one part of a large tree and creates its wall.
/// @self Id.Instance
/// @param {Real} _obj_x X position in room pixels
/// @param {Real} _obj_y Y position in room pixels
/// @param {Real} _obj_tile_w Width in tiles
/// @param {Enum.TEMPLATE_OBJ_GID} _obj_gid Kind of object, from the room template
function forced_tree_large_draw(_obj_x, _obj_y, _obj_tile_w, _obj_gid) {
  switch (_obj_gid) {
    case TEMPLATE_OBJ_GID.TREE_LARGE_T:
      draw_tile_block(global.tmid_tiles_highest, _obj_x, _obj_y, 94, VILLAGE_TILES_Y, 6, 5);
      var _wall_inst = wall_obj_create("Objs_Upper", _obj_x, _obj_y + 8, _obj_tile_w, 8);
      _wall_inst.floor_level = UPPER;
      break;
    case TEMPLATE_OBJ_GID.TREE_LARGE_B:
      draw_tile_block(global.tmid_walls_upper, _obj_x, _obj_y, 94, VILLAGE_TILES_Y + 5, 6, 5);
      break;
    case TEMPLATE_OBJ_GID.TREE_LARGE_L:
      draw_tile_block(global.tmid_tiles_highest, _obj_x, _obj_y, 93, VILLAGE_TILES_Y + 1, 1, 5);
      draw_tile_block(global.tmid_walls_upper, _obj_x, _obj_y + 40, 93, VILLAGE_TILES_Y + 6, 1, 2);
      break;
    case TEMPLATE_OBJ_GID.TREE_LARGE_R:
      draw_tile_block(global.tmid_tiles_highest, _obj_x, _obj_y, 100, VILLAGE_TILES_Y + 1, 1, 5);
      draw_tile_block(global.tmid_walls_upper, _obj_x, _obj_y + 40, 100, VILLAGE_TILES_Y + 6, 1, 2);
      break;
  }
}

/// @function forced_castle_wall_draw(_area)
/// @desc Draws one part of the castle's outer wall.
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
function forced_castle_wall_draw(_area) {
  switch (_area.gid) {
    case TEMPLATE_OBJ_GID.CASTLE_WALL_H:
      for (var i = 0; i < _area.tile_w; i++) {
        var _tile_pos_x = _area.x + (i * 8);
        draw_tile_block(global.tmid_tiles_higher, _tile_pos_x, _area.y, 88, VILLAGE_TILES_Y + 11, 1, 5);
        draw_tile_block(global.tmid_walls_upper, _tile_pos_x, _area.y + 40, 88, VILLAGE_TILES_Y + 16, 1, 2);
      }
      break;

    case TEMPLATE_OBJ_GID.CASTLE_WALL_V:
      draw_tile_block(global.tmid_walls_upper, _area.x, _area.y, 89, VILLAGE_TILES_Y + 5, 4, 13);
      break;

    case TEMPLATE_OBJ_GID.CASTLE_WALL_FLOOR:
      for (var _y = 0; _y < _area.tile_h; _y++) {
        for (var _x = 0; _x < _area.tile_w; _x++) {
          draw_tile_block(global.tmid_walls_upper, _area.x + (_x * 8), _area.y + (_y * 8), 93, VILLAGE_TILES_Y + 11, 1, 1);
        }
      }
      break;

    case TEMPLATE_OBJ_GID.CASTLE_WALL_DOOR:
      instance_create_layer(_area.x, _area.y, "ObjsDoors_Upper", obj_castle_wall_door);
      break;
  }
}

/// @function forced_bush_create(_area)
/// @desc Creates a bush, or its water version, with its wall.
/// @self Id.Instance
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
function forced_bush_create(_area) {
  var _bush_inst = instance_create_layer(_area.x + 8, _area.y + 15, "ObjsDoors_" + _area.floor_level_str, obj_bush);

  var _random_item = true;
  var _bush_item = get_property_value(_area.properties, "Item");
  if (_bush_item != -1) {
    var _asset_index = asset_get_index(asset_name_from_template(_bush_item));
    if (_asset_index != -1) {
      _bush_inst.contents_obj = item_class_from_obj_index(_asset_index);
      _random_item = false;
    }
  }
  if (_random_item)
    _bush_inst.contents_obj = probs_random_item_class_pot(false, true);

  var _bush_style = get_property_value(_area.properties, "Purple");
  if (_bush_style != -1) {
    draw_tile_block(_area.water_tmid, _area.x, _area.y, 7, 2, 2, 2);
    _bush_inst.Index = 1;
  } else {
    draw_tile_block(_area.water_tmid, _area.x, _area.y, 7, 0, 2, 2);
  }
  _bush_inst.image_index = _bush_inst.Index;

  var _wall_inst = wall_obj_create("ObjsFloor_" + _area.floor_level_str, _area.x, _area.y, 2, 2);
  _wall_inst.block_items = false;
  _wall_inst.block_projectiles = false;
  _bush_inst.wall_obj = _wall_inst; // Save wall inst so we can destroy it after bush is grabbed
}

/// @function forced_tmnt_object_create(_area, _room_index)
/// @desc Creates or draws one of the objects found in the hidden sewer lair.
/// @self Id.Instance
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
/// @param {Real} _room_index Index of the room in global.level.Rooms
function forced_tmnt_object_create(_area, _room_index) {
  switch (_area.gid) {
    case TEMPLATE_OBJ_GID.TMNT_COUCH1:
      draw_tile_block(global.tmid_walls_lower, _area.x, _area.y, 10, VILLAGE_TILES_Y + 18, _area.tile_w, _area.tile_h);
      wall_obj_create("Objs_Lower", _area.x, _area.y, _area.tile_w - 1, _area.tile_h);
      break;

    case TEMPLATE_OBJ_GID.TMNT_COUCH2:
      draw_tile_block(global.tmid_walls_lower, _area.x, _area.y, 13, VILLAGE_TILES_Y + 20, _area.tile_w, _area.tile_h);
      wall_obj_create("Objs_Lower", _area.x, _area.y, _area.tile_w, _area.tile_h);
      break;

    case TEMPLATE_OBJ_GID.TMNT_ELECTRICAL_PANEL:
      draw_tile_block(global.tmid_decor_upper, _area.x, _area.y, 17, VILLAGE_TILES_Y + 16, _area.tile_w, 1);
      draw_tile_block(global.tmid_decor_lower, _area.x, _area.y + 8, 17, VILLAGE_TILES_Y + 17, _area.tile_w, _area.tile_h - 1);
      break;

    case TEMPLATE_OBJ_GID.TMNT_FOOT_SOLDIER_FLOOR:
      draw_tile_block(global.tmid_water_lower, _area.x, _area.y, 6, VILLAGE_TILES_Y + 18, _area.tile_w, _area.tile_h);
      wall_obj_create("Objs_Lower", _area.x + 8, _area.y, 2, 1);
      instance_create_layer(_area.x + 15, _area.y, "ObjsHigher_Lower", obj_enemy_foot_soldier, { floor_level: LOWER,
        item_holding: -1,
        section_id: 0,
        room_index: _room_index });
      break;

    case TEMPLATE_OBJ_GID.TMNT_MUTAGEN:
      draw_tile_block(global.tmid_decor_lower, _area.x, _area.y, 13, VILLAGE_TILES_Y + 16, _area.tile_w, _area.tile_h);
      wall_obj_create("Objs_Lower", _area.x, _area.y, _area.tile_w, _area.tile_h);
      break;

    case TEMPLATE_OBJ_GID.TMNT_SEWER:
      draw_tile_block(global.tmid_decor_upper, _area.x, _area.y, 0, VILLAGE_TILES_Y + 17, _area.tile_w, _area.tile_h - 3);
      draw_tile_block(global.tmid_decor_lower, _area.x, _area.y + 24, 0, VILLAGE_TILES_Y + 20, _area.tile_w, _area.tile_h - 3);
      break;

    case TEMPLATE_OBJ_GID.TMNT_SWORD:
      draw_tile_block(global.tmid_decor_upper, _area.x, _area.y, 9, VILLAGE_TILES_Y + 17, _area.tile_w, _area.tile_h);
      break;

    case TEMPLATE_OBJ_GID.TMNT_TV:
      draw_tile_block(global.tmid_walls_upper, _area.x + 8, _area.y, 19, VILLAGE_TILES_Y + 19, 2, 1);
      draw_tile_block(global.tmid_walls_lower, _area.x, _area.y + 8, 18, VILLAGE_TILES_Y + 20, _area.tile_w, _area.tile_h - 2);
      draw_tile_block(global.tmid_water_lower, _area.x, _area.y + 24, 18, VILLAGE_TILES_Y + 22, _area.tile_w, 1);
      wall_obj_create("Objs_Lower", _area.x, _area.y + 8, _area.tile_w, _area.tile_h - 2);
      break;

    case TEMPLATE_OBJ_GID.TMNT_PIZZA:
      var _pizza_inst = instance_create_layer(_area.x + 8, _area.y + 16, "Objs_Lower", obj_item_food, { from: ITEM_FROM.TREASURE });
      with (_pizza_inst) {
        item_set_index(FOOD.PIZZA);
        var _floor_level = LOWER;
        shadow_offset_y -= 2;
      }
      break;
  }
}

/// @function forced_gem_create(_obj_x, _obj_y, _floor_level_str, _room_index)
/// @desc Creates a gem lying on the floor.
/// @param {Real} _obj_x X position in room pixels
/// @param {Real} _obj_y Y position in room pixels
/// @param {String} _floor_level_str Floor name used in layer names ("Upper" or "Lower")
/// @param {Real} _room_index Index of the room in global.level.Rooms
function forced_gem_create(_obj_x, _obj_y, _floor_level_str, _room_index) {
  var _treasure_inst;
  if (global.level.Index == DUNGEON_LEVEL.MINES) {
    _treasure_inst = instance_create_layer(_obj_x + 8, _obj_y + 16, "Objs_" + _floor_level_str, obj_item_gem, { from: ITEM_FROM.TREASURE });
  } else {
    _treasure_inst = instance_create_layer(_obj_x + 8, _obj_y + 16, "Objs_" + _floor_level_str, choose(obj_item_gem, obj_item_gem, obj_item_kinstone), { from: ITEM_FROM.TREASURE });
  }
  // Most of the time, make sure gem or kinstone isn't the same as others in the room

  if (chance_roll(1)) {
    var _inst_index = _treasure_inst.Index;

    with (_treasure_inst.object_index) {
      if (room_index != _room_index)
        continue;

      if (_treasure_inst.id == id)
        continue;

      if (_inst_index == Index) {
        _inst_index = ((_inst_index + 1) mod (_treasure_inst.object_index == obj_item_gem ? GEM_COUNT : 4));
      }
    }

    with (_treasure_inst) {
      item_set_index(_inst_index);
    }
  }
}

/// @function forced_column_side_draw(_area)
/// @desc Draws a column that is attached to a wall.
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
function forced_column_side_draw(_area) {
  switch (_area.gid) {
    case TEMPLATE_OBJ_GID.COLUMN_T:
      draw_tile_block(_area.decor_tmid, _area.x, _area.y, 152, LEVEL_TILES_Y, 2, 3);
      draw_tile_block(_area.water_tmid, _area.x, _area.y + 24, 152, LEVEL_TILES_Y + 3, 2, 1);
      break;
    case TEMPLATE_OBJ_GID.COLUMN_B:
      draw_tile_block(_area.water_tmid, _area.x, _area.y, 154, LEVEL_TILES_Y, 2, 1);
      draw_tile_block(_area.decor_tmid, _area.x, _area.y + 8, 154, LEVEL_TILES_Y + 1, 2, 3);
      break;
    case TEMPLATE_OBJ_GID.COLUMN_L:
      draw_tile_block(_area.decor_tmid, _area.x, _area.y, 152, LEVEL_TILES_Y + 4, 3, 2);
      draw_tile_block(_area.water_tmid, _area.x + 24, _area.y, 155, LEVEL_TILES_Y + 4, 1, 2);
      break;
    case TEMPLATE_OBJ_GID.COLUMN_R:
      draw_tile_block(_area.water_tmid, _area.x, _area.y, 148, LEVEL_TILES_Y + 4, 1, 2);
      draw_tile_block(_area.decor_tmid, _area.x + 8, _area.y, 149, LEVEL_TILES_Y + 4, 3, 2);
      break;
  }
}

/// @function forced_coal_pit_create(_area, _room_index)
/// @desc Draws a coal pit in the mines and creates its walls.
/// @self Id.Instance
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
/// @param {Real} _room_index Index of the room in global.level.Rooms
function forced_coal_pit_create(_area, _room_index) {
  var _tile_x2 = _area.x + ((_area.tile_w - 1) * 8);
  var _tile_y2 = _area.y + ((_area.tile_h - 2) * 8);
  // TL Corner
  draw_tile_block(_area.wall_tmid, _area.x, _area.y, 118, VILLAGE_TILES_Y, 1, 1);
  // Top
  for (var _x = 0; _x < _area.tile_w - 2; _x++) {
    var _tile_pos_x = _area.x + 8 + (_x * 8);
    draw_tile_block(_area.wall_tmid, _tile_pos_x, _area.y, 119, VILLAGE_TILES_Y, 1, 1);
  }
  // TR Corner
  draw_tile_block(_area.wall_tmid, _tile_x2, _area.y, 120, VILLAGE_TILES_Y, 1, 1);

  // Sides
  for (var _y = 0; _y < _area.tile_h - 3; _y++) {
    var _tile_pos_y = _area.y + 8 + (_y * 8);
    draw_tile_block(_area.wall_tmid, _area.x, _tile_pos_y, 118, VILLAGE_TILES_Y + 1, 1, 1);
    draw_tile_block(_area.wall_tmid, _tile_x2, _tile_pos_y, 120, VILLAGE_TILES_Y + 1, 1, 1);
  }

  // BL Corner
  draw_tile_block(_area.wall_tmid, _area.x, _tile_y2, 118, VILLAGE_TILES_Y + 2, 1, 2);

  // BR Corner
  draw_tile_block(_area.wall_tmid, _tile_x2, _tile_y2, 121, VILLAGE_TILES_Y + 2, 1, 2);

  // Bottom
  for (var _x = 0; _x < _area.tile_w - 2; _x++) {
    var _tile_pos_x = _area.x + 8 + (_x * 8);
    draw_tile_block(_area.wall_tmid, _tile_pos_x, _tile_y2, 119 + (_x mod 2), VILLAGE_TILES_Y + 2, 1, 2);
  }
  // middle
  for (var _y = 0; _y < _area.tile_h - 3; _y++) {
    for (var _x = 0; _x < _area.tile_w - 2; _x++) {
      var _tile_pos_x = _area.x + 8 + (_x * 8);
      var _tile_pos_y = _area.y + 8 + (_y * 8);
      draw_tile_block(_area.wall_tmid, _tile_pos_x, _tile_pos_y, 119, VILLAGE_TILES_Y + 1, 1, 1);
    }
  }

  var _coal_inst = instance_create_layer(_area.x + 8, _area.y + 8, "Objs_" + _area.floor_level_str, obj_coal, { room_index: _room_index, W: _area.w - 16, H: _area.h - 24 });

  wall_obj_create("Objs_" + _area.floor_level_str, _area.x, _area.y, _area.tile_w, _area.tile_h - 1);

  CURRENT_ROOM.heat = true;
}

/// @function forced_door_create(_area)
/// @desc Creates the door of an indoor area for the wall it is in.
/// @self Id.Instance
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
function forced_door_create(_area) {
  switch (_area.gid) {
    case TEMPLATE_OBJ_GID.DOOR_T:
      clear_tile_block(_area.wall_tmid, _area.x + 8, _area.y + 8, 2, 2);

      var _wall_obj_inst = collision_point(_area.x, _area.y, obj_wall, false, true);
      if (_wall_obj_inst != noone)
        wall_obj_cutout_h(_wall_obj_inst, _area.x + 8, _area.x + 23);

      var _door_inst = instance_create_layer(_area.x, _area.y, "ObjsDoors_" + _area.floor_level_str, obj_door);
      _door_inst.floor_level = _area.floor_level;
      _door_inst.Location = "Top";
      _door_inst.add_tracks = get_property_value(_area.properties, "AddTrack") != -1;
      door_set_passage_area(_door_inst);
      break;

    case TEMPLATE_OBJ_GID.DOOR_B:
      clear_tile_block(_area.wall_tmid, _area.x + 8, _area.y, 2, 2);

      _wall_obj_inst = collision_point(_area.x, _area.y, obj_wall, false, true);
      if (_wall_obj_inst != noone)
        wall_obj_cutout_h(_wall_obj_inst, _area.x + 8, _area.x + 23);

      _door_inst = instance_create_layer(_area.x, _area.y, "ObjsDoors_" + _area.floor_level_str, obj_door);
      _door_inst.floor_level = _area.floor_level;
      _door_inst.Location = "Bottom";
      _door_inst.add_tracks = get_property_value(_area.properties, "AddTrack") != -1;
      door_set_passage_area(_door_inst);
      break;

    case TEMPLATE_OBJ_GID.DOOR_L:
      clear_tile_block(_area.wall_tmid, _area.x + 16, _area.y + 8, 2, 2);

      _wall_obj_inst = collision_point(_area.x, _area.y, obj_wall, false, true);
      if (_wall_obj_inst != noone)
        wall_obj_cutout_v(_wall_obj_inst, _area.y + 8, _area.y + 23);

      _door_inst = instance_create_layer(_area.x, _area.y, "ObjsDoors_" + _area.floor_level_str, obj_door);
      _door_inst.floor_level = _area.floor_level;
      _door_inst.Location = "Left";
      _door_inst.add_tracks = get_property_value(_area.properties, "AddTrack") != -1;
      door_set_passage_area(_door_inst);
      break;

    case TEMPLATE_OBJ_GID.DOOR_R:
      clear_tile_block(_area.wall_tmid, _area.x + 8, _area.y + 8, 2, 2);

      _wall_obj_inst = collision_point(_area.x, _area.y, obj_wall, false, true);
      if (_wall_obj_inst != noone)
        wall_obj_cutout_v(_wall_obj_inst, _area.y + 8, _area.y + 23);

      _door_inst = instance_create_layer(_area.x, _area.y, "ObjsDoors_" + _area.floor_level_str, obj_door);
      _door_inst.floor_level = _area.floor_level;
      _door_inst.Location = "Right";
      _door_inst.add_tracks = get_property_value(_area.properties, "AddTrack") != -1;
      door_set_passage_area(_door_inst);
      break;
  }
}

/// @function forced_draw_bridge_create(_area)
/// @desc Draws a drawbridge in the mines and creates its area.
/// @self Id.Instance
/// @param {Struct} _area Placement of the object: position, size, far corner, template data and tilemaps
function forced_draw_bridge_create(_area) {
  switch (_area.gid) {
    case TEMPLATE_OBJ_GID.MINE_DRAW_BRIDGE_H:
      for (var _x = 0; _x < _area.tile_w; _x++) {
        var _tile_pos_x = _area.x + (_x * 8);
        draw_tile_block(_area.decor_tmid, _tile_pos_x, _area.y, 134, VILLAGE_TILES_Y + 18, 1, 4);
      }
      var _obj_layer = "Objs_" + _area.floor_level_str;
      wall_obj_create(_obj_layer, _area.x, _area.y - 12, _area.tile_w, 1);
      wall_obj_create(_obj_layer, _area.x, _area.y2, _area.tile_w, 1);

      var _feature_inst = instance_create_layer(_area.x, _area.y, _obj_layer, obj_draw_bridge_area);
      _feature_inst.image_xscale = _area.tile_w;
      _feature_inst.image_yscale = _area.tile_h;
      break;

    case TEMPLATE_OBJ_GID.MINE_DRAW_BRIDGE_V:
      for (var _y = 0; _y < _area.tile_h; _y++) {
        var _tile_pos_y = _area.y + (_y * 8);
        draw_tile_block(_area.decor_tmid, _area.x, _tile_pos_y, 130, VILLAGE_TILES_Y + 22, 4, 1);
      }
      _obj_layer = "Objs_" + _area.floor_level_str;
      wall_obj_create(_obj_layer, _area.x - 5, _area.y, 1, _area.tile_h);
      wall_obj_create(_obj_layer, _area.x2 + 5, _area.y, 1, _area.tile_h);

      _feature_inst = instance_create_layer(_area.x, _area.y, _obj_layer, obj_draw_bridge_area);
      _feature_inst.image_xscale = _area.tile_w;
      _feature_inst.image_yscale = _area.tile_h;

      break;
  }
}
