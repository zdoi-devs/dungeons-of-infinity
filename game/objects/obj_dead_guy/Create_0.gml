/// @description obj_dead_guy Create Event - Dead explorer Link can search for loot

image_index = choose(0, 1, 2, 3);

floor_level = get_floor_level_id(x, y);
floor_level_str = get_floor_level_string(floor_level);

wall_obj = wall_obj_create("Objs_" + floor_level_str, x - 8, y - 16, 2, 1);
wall_obj.is_npc = true;

item_holding = (chance_roll(CHANCE_DEAD_GUY_BONUS_ITEM) ? RANDOM_ITEM : -1);

db_init = false;
db_started = false;

#region DialogueBox

/// @function db_script_function_dead_guy_check_loot()
/// @desc Checks whether there is anything to loot.
/// @return {Bool} True if there is
function db_script_function_dead_guy_check_loot() {
  return item_holding != -1;
}

dialogue_dead_guy_intro = text_get("dead_guy.intro");
dialogue_dead_guy_no_loot = text_get("dead_guy.no_loot");

db_script = ds_grid_create(5, 5);
var i = 0;

var _addr = 0; db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE_YES_NO; db_script[# ++i, _addr] = dialogue_dead_guy_intro; db_script[# ++i, _addr] = 1; db_script[# ++i, _addr] = 3; i = 0;
_addr = 1; db_script[# 0, _addr] = DB_SCRIPT_CODE.IF_GOTO; db_script[# ++i, _addr] = method(self, db_script_function_dead_guy_check_loot); db_script[# ++i, _addr] = 4; db_script[# ++i, _addr] = 2; i = 0;
_addr = 2; db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, _addr] = dialogue_dead_guy_no_loot; db_script[# ++i, _addr] = 3; i = 0;
_addr = 3; db_script[# 0, _addr] = DB_SCRIPT_CODE.END; db_script[# ++i, _addr] = 0; i = 0;
_addr = 4; db_script[# 0, _addr] = DB_SCRIPT_CODE.END; db_script[# ++i, _addr] = 1; i = 0;

#endregion
