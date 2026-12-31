/// @description obj_map Create Event - Map of the level

depth = -1000;

alpha = 0;
alpha_speed = 0.18;

open = true;
close = false;

frame_x = obj_camera.X + 26;
frame_y = obj_camera.Y + 10;
map_x = frame_x + 6;
map_y = frame_y + 6;

link_alpha = 0;

global.paused = true;

audio_play_sound(snd_map, 1, false);

if (!surface_exists(global.map_surface))
  global.map_surface = surface_create(256, 256);

surface_set_target(global.map_surface);
draw_clear_alpha(c_black, 0.0);

var _direction_pendant = map_direction_pendant_active();
var _map_owned = global.inventory.ItemData[ITEM_CLASS.MAP].Owns[0] || _direction_pendant || obj_link.standing_on_map;
var _compass_owned = global.inventory.ItemData[ITEM_CLASS.COMPASS].Owns[0] || _direction_pendant || obj_link.standing_on_compass;

if (_map_owned)
  draw_sprite(global.level.map_sprite_all, 0, 0, 0);
draw_sprite(global.level.map_sprite_explored, 0, 0, 0);

if (_compass_owned) {
  draw_sprite(global.level.map_sprite_doors_explored, 0, 0, 0);

  if (_map_owned)
    draw_sprite(global.level.map_sprite_doors_all, 0, 0, 0);
}

// icons
var _pos_x, _pos_y;
if (_compass_owned) {
  if (global.level.is_boss_level) {
    var _x = (global.level.dungeon_template.Rooms[global.level.room_index_boss].x / 8) + 9;
    var _y = (global.level.dungeon_template.Rooms[global.level.room_index_boss].y / 8) + 8;
    draw_sprite(spr_large_map_boss, 0, _x, _y);
  }

  for (var i = 0; i < ds_list_size(global.large_map_items); i++) {
    var _inst = global.large_map_items[| i];

    if (global.level.Rooms[_inst.room_index].secret != -1 && !global.level.Rooms[_inst.room_index].visited)
      continue;

    var _x = round(_inst.x / 8);
    var _y = round(_inst.y / 8);

    switch (_inst.object_index) {
      case obj_crystal_switch:
        draw_sprite(spr_large_map_crystal, global.level.switch_block_active_color, _x, _y + 4);
        break;

      case obj_door:
        switch (_inst.Location) {
          case "Top":
          case "Bottom":
            _x += 2;
            break;
          case "Left":
          case "Right":
            _x += 1;
            _y += 1;
            break;
        }

        switch (_inst.Status) {
          case DOOR_STATUS.LOCKED:
            draw_sprite(spr_large_map_locked_door, 0, _x, _y + 1);
            break;

          case DOOR_STATUS.EXIT:
            draw_sprite(spr_large_map_down, 0, _x, _y + 1);
            break;
        }
        break;

      case obj_key_block:
        draw_sprite(spr_large_map_locked_door, 0, _x + 1, _y);
        break;

      case obj_shop:
        draw_sprite(spr_large_map_shop, 0, _x + (_inst.tile_w / 2) - 1, _y + (_inst.tile_h / 2) - 1);
        break;

      case obj_item_kinstone_main:
        draw_sprite(spr_large_map_kinstone, _inst.Index, _x, _y + 4);
        break;

      case obj_rod_charger:
        if (global.level.Index == DUNGEON_LEVEL.VILLAGE) {
          // If village, draw rod charger where it would be in the world, not in the room which is off view
          var _room_index = global.level.map_room_index[2][3];
          _pos_x = global.level.Rooms[_room_index].map_x + 33;
          _pos_y = global.level.Rooms[_room_index].map_y + 37;
          draw_sprite(spr_large_map_rod_charger, 0, _pos_x, _pos_y + 4);
        } else {
          draw_sprite(spr_large_map_rod_charger, 0, _x, _y);
        }
        break;

      case obj_fairy_health:
      case obj_item_fairy:
        _pos_x = global.level.Rooms[_inst.room_index].map_x + 7;
        _pos_y = global.level.Rooms[_inst.room_index].map_y + 7;
        draw_sprite(spr_large_map_fairy, 0, _pos_x, _pos_y);
        break;

      case obj_gem_pond_water:
        _pos_x = global.level.Rooms[_inst.room_index].map_x + 8;
        _pos_y = global.level.Rooms[_inst.room_index].map_y + 8;
        draw_sprite(spr_large_map_gem_pond, 0, _pos_x, _pos_y);
        break;

      case obj_warp:
        draw_sprite(spr_large_map_warp, 0, _x - 3, _y - 3);
        break;
    }
  }
}

map_sprite = sprite_create_from_surface(global.map_surface, 0, 0, 256, 256, false, false, 0, 0);

draw_clear_alpha(c_black, 0.0);
draw_sprite(global.link_spr_map_icon, 0, (obj_link.house_inside ? obj_link.house_old_x : obj_link.x) / 8, ((obj_link.house_inside ? obj_link.house_old_y : obj_link.y) / 8) + 12);
link_sprite = sprite_create_from_surface(global.map_surface, 0, 0, 256, 256, false, false, 0, 0);

surface_reset_target();
