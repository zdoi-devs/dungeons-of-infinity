/// @description obj_item_kinstone_main Create Event - Kinstone monument that opens when the matching piece is fused

vx = 0;
vy = 0;
vx_other = 0;
vy_other = 0;
t = 0;
base_x = x;
base_y = y;
base_x_other = x;
base_y_other = y;
sprite_y = y;
sprite_y_other = y;
waypoint_x = 0;
waypoint_y = 0;
waypoint_x_other = 0;
waypoint_y_other = 0;
merge = false;
merge_connected = false;
connect_sound = false;
poof_inst = noone;
treasure_light_dim = false;
treasure_light_color = 0.6;

light_str = 2.0;
light_y = y;
light_y_treasure = y + 24;
light_index = lighting_create_light(room_index, x, y, light_str, [1, 1, 1], true, 1.0);

kinstone_main_set_index(Index);

state = KINSTONE_STATE.IDLE;

db_init = false;
fuse_init = false;

#region DialogueBox

/// @function db_script_function_kinstone_match()
/// @desc Checks whether Link has the matching kinstone piece.
/// @return {Bool} True if he does
function db_script_function_kinstone_match() {
  return inventory_item_exists(ITEM_CLASS.KINSTONE, Index);
}

dialogue_match = text_get("kinstone.match");
dialogue_no_match = text_get("kinstone.no_match");

db_script = ds_grid_create(4, 5);
var i = 0;
var _addr = 0;

db_script[# 0, _addr] = DB_SCRIPT_CODE.IF_GOTO; db_script[# ++i, _addr] = method(self, db_script_function_kinstone_match); db_script[# ++i, _addr] = 1; db_script[# ++i, _addr] = 2; i = 0;
_addr = 1; db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE_YES_NO; db_script[# ++i, _addr] = dialogue_match; db_script[# ++i, _addr] = 4; db_script[# ++i, _addr] = 3; i = 0;
_addr = 2; db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, _addr] = dialogue_no_match; db_script[# ++i, _addr] = 3; i = 0;
_addr = 3; db_script[# 0, _addr] = DB_SCRIPT_CODE.END; db_script[# ++i, _addr] = 0; i = 0;
_addr = 4; db_script[# 0, _addr] = DB_SCRIPT_CODE.END; db_script[# ++i, _addr] = 1; i = 0;

#endregion
