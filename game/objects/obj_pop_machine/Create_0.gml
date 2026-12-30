/// @description obj_pop_machine Create Event - Vending machine that sells pop

floor_level_str = get_floor_level_string(x, y);
floor_level = get_floor_level_id(floor_level_str);

var _wall_inst = wall_obj_create("ObjsHigher_" + floor_level_str, x - 4, y, 5, 4);
_wall_inst.floor_level = floor_level;

light_index = lighting_create_light(room_index, x + 12, y + 20, 0.4, [0.8, 0.8, 0.8]);

cans = 5;

db_init = false;
db_started = false;

#region DialogueBox

/// @function db_script_function_pop_machine_item_info()
/// @desc Returns the description of a can of pop.
/// @return {String} The text
function db_script_function_pop_machine_item_info() {
  return item_info(ITEM_CLASS.POP, 0);
}

/// @function db_script_function_pop_machine_check_cans()
/// @desc Checks whether there are cans left.
/// @return {Bool} True if there are
function db_script_function_pop_machine_check_cans() {
  return cans > 0;
}

/// @function db_script_function_pop_machine_check_cost()
/// @desc Checks whether Link can afford a can.
/// @return {Bool} True if he can
function db_script_function_pop_machine_check_cost() {
  return global.inventory.ItemData[ITEM_CLASS.RUPEE].Amount >= POP_MACHINE_COST;
}

db_script = ds_grid_create(5, 8);
var i = 0;

db_script[# 0, 0] = DB_SCRIPT_CODE.DIALOGUE_BUY; db_script[# ++i, 0] = text_get("pop_machine.price", [POP_MACHINE_COST]); db_script[# ++i, 0] = 1; db_script[# ++i, 0] = 6; db_script[# ++i, 0] = 5; i = 0;
db_script[# 0, 1] = DB_SCRIPT_CODE.IF_GOTO; db_script[# ++i, 1] = method(self, db_script_function_pop_machine_check_cans); db_script[# ++i, 1] = 3; db_script[# ++i, 1] = 2; i = 0;
db_script[# 0, 2] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, 2] = text_get("pop_machine.no_cans"); db_script[# ++i, 2] = 6; i = 0;
db_script[# 0, 3] = DB_SCRIPT_CODE.IF_GOTO; db_script[# ++i, 3] = method(self, db_script_function_pop_machine_check_cost); db_script[# ++i, 3] = 7; db_script[# ++i, 3] = 4; i = 0;
db_script[# 0, 4] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, 4] = text_get("machine.not_enough_rupees"); db_script[# ++i, 4] = 6; i = 0;
db_script[# 0, 5] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, 5] = method(self, db_script_function_pop_machine_item_info); db_script[# ++i, 5] = 0; i = 0;
db_script[# 0, 6] = DB_SCRIPT_CODE.END; db_script[# ++i, 6] = 0; i = 0;
db_script[# 0, 7] = DB_SCRIPT_CODE.END; db_script[# ++i, 7] = 1;

#endregion
