/// @description obj_hungry_guy Create Event - Hungry explorer who pays for food

image_index = choose(0, 1, 2, 3);

floor_level = get_floor_level_id(x, y);
floor_level_str = get_floor_level_string(floor_level);

wall_obj = wall_obj_create("Objs_" + floor_level_str, x - 8, y - 16, 2, 1);
wall_obj.is_npc = true;

received_food = false;

db_init = false;
db_started = false;

#region DialogueBox

/// @function db_script_function_hungry_guy_received_food()
/// @desc Checks whether he already got food.
/// @return {Bool} True if he did
function db_script_function_hungry_guy_received_food() {
  return received_food;
}

/// @function db_script_function_hungry_guy()
/// @desc Checks whether Link has something to eat or drink for him.
/// @return {Bool} True if he does
function db_script_function_hungry_guy() {
  return inventory_item_exists(ITEM_CLASS.FOOD) || inventory_item_exists(ITEM_CLASS.POP) || inventory_item_exists(ITEM_CLASS.POTION, POTION.MILK);
}

dialogue_hungry_guy = text_get("hungry_guy.ask_food");

dialogue_hungry_guy_not_enough = text_get("hungry_guy.no_food");

dialogue_thanks = text_get("hungry_guy.thanks");
dialogue_beat_it = text_get("hungry_guy.refused");
dialogue_received_food = text_get("hungry_guy.received_food");

db_script = ds_grid_create(5, 9);
var i = 0;
var _addr = 0;

db_script[# 0, _addr] = DB_SCRIPT_CODE.IF_GOTO; db_script[# ++i, _addr] = method(self, db_script_function_hungry_guy_received_food); db_script[# ++i, _addr] = 3; db_script[# ++i, _addr] = 1; i = 0;
_addr = 1; db_script[# 0, _addr] = DB_SCRIPT_CODE.IF_GOTO; db_script[# ++i, _addr] = method(self, db_script_function_hungry_guy); db_script[# ++i, _addr] = 2; db_script[# ++i, _addr] = 5; i = 0;
_addr = 2; db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE_YES_NO; db_script[# ++i, _addr] = dialogue_hungry_guy; db_script[# ++i, _addr] = 4; db_script[# ++i, _addr] = 6; i = 0;
_addr = 3; db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, _addr] = dialogue_received_food; db_script[# ++i, _addr] = 7; i = 0;
_addr = 4; db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, _addr] = dialogue_thanks; db_script[# ++i, _addr] = 8; i = 0;
_addr = 5; db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, _addr] = dialogue_hungry_guy_not_enough; db_script[# ++i, _addr] = 7; i = 0;
_addr = 6; db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, _addr] = dialogue_beat_it; db_script[# ++i, _addr] = 7; i = 0;
_addr = 7; db_script[# 0, _addr] = DB_SCRIPT_CODE.END; db_script[# ++i, _addr] = 0; i = 0;
_addr = 8; db_script[# 0, _addr] = DB_SCRIPT_CODE.END; db_script[# ++i, _addr] = 1; i = 0;

#endregion
