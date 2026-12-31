/// @description obj_dialogue_box_chess Create Event - Dialogue box of the chess game

db_script = ds_grid_create(5, 4);
var i = 0;
var _addr = 0; db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE_CHESS_END; db_script[# ++i, _addr] = msg; db_script[# ++i, _addr] = 1; db_script[# ++i, _addr] = 2; db_script[# ++i, _addr] = 3; i = 0;
_addr = 1; db_script[# 0, _addr] = DB_SCRIPT_CODE.END; db_script[# ++i, _addr] = 0; i = 0;
_addr = 2; db_script[# 0, _addr] = DB_SCRIPT_CODE.END; db_script[# ++i, _addr] = 1; i = 0;
_addr = 3; db_script[# 0, _addr] = DB_SCRIPT_CODE.END; db_script[# ++i, _addr] = 2; i = 0;

global.db_inst = instance_create_layer(0, 0, "System", obj_dialogue_box);

global.db_inst.script = db_script;
