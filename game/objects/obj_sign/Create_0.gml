/// @description obj_sign Create Event - Sign Link can read

db_init = false;
db_started = false;

dialogue = "";

active = true;

hidden = false;

floor_level = get_floor_level_id(x, y);
floor_level_str = get_floor_level_string(floor_level);

wall_obj = wall_obj_create("Objs_" + floor_level_str, x - 8, y - 16, 2, 2);

#region DialogueBox

db_script = ds_grid_create(3, 2);
var i = 0;
var _addr = 0;

db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, _addr] = dialogue; db_script[# ++i, _addr] = 1; i = 0;
_addr = 1; db_script[# 0, _addr] = DB_SCRIPT_CODE.END; db_script[# ++i, _addr] = 0; i = 0;

#endregion
