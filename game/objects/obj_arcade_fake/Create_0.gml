/// @description obj_arcade_fake Create Event - Arcade machine that another player is already using

event_inherited();

wall_inst.image_yscale = 3.5;

front = irandom(4);

// List of players. Shuffle list and pick first entry, then delete it. This is so we don't pick the same player twice
var _players = 14;
if (ds_list_size(global.arcade_used_players) == 0) {
  for (var i = 0; i < _players; i++) {
    ds_list_add(global.arcade_used_players, i);
  }
  ds_list_shuffle(global.arcade_used_players);
}

if (global.level.Index == DUNGEON_LEVEL.SEWERS) {
  player_sprite = asset_get_index("spr_arcade_player_tmnt");
} else {
  player_sprite = asset_get_index("spr_arcade_player" + string(global.arcade_used_players[| 0]));
  ds_list_delete(global.arcade_used_players, 0);
}

player_y = y + 4;
player_image_index = choose(0, 1, 2);
alarm[1] = 8;
