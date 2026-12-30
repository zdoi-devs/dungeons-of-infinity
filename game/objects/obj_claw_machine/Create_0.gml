/// @description obj_claw_machine Create Event - Claw machine Link can play for prizes

floor_level_str = get_floor_level_string(x, y);
floor_level = get_floor_level_id(floor_level_str);

var _wall_inst = wall_obj_create("ObjsHigher_" + floor_level_str, x - 4, y + 3, 5, 4);
_wall_inst.floor_level = floor_level;

light_index = lighting_create_light(room_index, x + 12, y + 20, 0.4, [0.8, 0.8, 0.8]);

claw_x = 0;
claw_y = 0;
claw_dir_x = 1;
claw_speed_x = 0.1;
claw_speed_y = 0.08;
claw_img = 0;

drop_item = false;
drop_item_y = 0;
drop_item_speed = 0.25;

win = false;
win_rate = 0.65;

heart_container_available = true;
wish_stone_available = true;
prizes = 5;

state = CLAW_MACHINE_STATE.RESET;

db_init = false;
db_started = false;

#region DialogueBox

/// @function db_script_function_claw_machine_item_info()
/// @desc Returns the instructions of the game.
/// @return {String} The instructions
function db_script_function_claw_machine_item_info() {
  return "Control the claw using Left and Right, press Sword button to drop claw.";
}

/// @function db_script_function_claw_machine_check_cost()
/// @desc Checks whether Link can afford a game.
/// @return {Bool} True if he can
function db_script_function_claw_machine_check_cost() {
  return global.inventory.ItemData[ITEM_CLASS.RUPEE].Amount >= CLAW_MACHINE_COST;
}

/// @function db_script_function_claw_machine_check_prizes()
/// @desc Checks whether there are prizes left.
/// @return {Bool} True if there are
function db_script_function_claw_machine_check_prizes() {
  return prizes > 0;
}

db_script = ds_grid_create(5, 8);
var i = 0;

db_script[# 0, 0] = DB_SCRIPT_CODE.DIALOGUE_BUY; db_script[# ++i, 0] = "1 Play: " + string(CLAW_MACHINE_COST) + " rupees"; db_script[# ++i, 0] = 1; db_script[# ++i, 0] = 6; db_script[# ++i, 0] = 5; i = 0;
db_script[# 0, 1] = DB_SCRIPT_CODE.IF_GOTO; db_script[# ++i, 1] = method(self, db_script_function_claw_machine_check_prizes); db_script[# ++i, 1] = 3; db_script[# ++i, 1] = 2; i = 0;
db_script[# 0, 2] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, 2] = "No more prizes left."; db_script[# ++i, 2] = 6; i = 0;
db_script[# 0, 3] = DB_SCRIPT_CODE.IF_GOTO; db_script[# ++i, 3] = method(self, db_script_function_claw_machine_check_cost); db_script[# ++i, 3] = 7; db_script[# ++i, 3] = 4; i = 0;
db_script[# 0, 4] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, 4] = "You don't have enough rupees."; db_script[# ++i, 4] = 6; i = 0;
db_script[# 0, 5] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, 5] = method(self, db_script_function_claw_machine_item_info); db_script[# ++i, 5] = 0; i = 0;
db_script[# 0, 6] = DB_SCRIPT_CODE.END; db_script[# ++i, 6] = 0; i = 0;
db_script[# 0, 7] = DB_SCRIPT_CODE.END; db_script[# ++i, 7] = 1;

#endregion
