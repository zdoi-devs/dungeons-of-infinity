/// @description obj_dialogue_box_msg Create Event - Dialogue box that shows a single message

// Feather disable GM2064

if (yes_no) {
  db_script = ds_grid_create(4, 3);
  var i = 0;
  var _addr = 0; db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE_YES_NO; db_script[# ++i, _addr] = msg; db_script[# ++i, _addr] = 2; db_script[# ++i, _addr] = 1; i = 0;
  _addr = 1; db_script[# 0, _addr] = DB_SCRIPT_CODE.END; db_script[# ++i, _addr] = 0; i = 0;
  _addr = 2; db_script[# 0, _addr] = DB_SCRIPT_CODE.END; db_script[# ++i, _addr] = 1; i = 0;

  global.db_inst = instance_create_layer(0, 0, "System", obj_dialogue_box, { text_method: text_method, Y: Y, center_text: center_text });

  global.db_inst.script = db_script;
} else {
  db_script = ds_grid_create(3, 2);
  var i = 0;
  var _addr = 0; db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, _addr] = msg; db_script[# ++i, _addr] = 1; i = 0;
  _addr = 1; db_script[# 0, _addr] = DB_SCRIPT_CODE.END; db_script[# ++i, _addr] = 0;

  global.db_inst = instance_create_layer(0, 0, "System", obj_dialogue_box, { text_method: text_method, Y: Y, center_text: center_text });

  global.db_inst.script = db_script;
}
