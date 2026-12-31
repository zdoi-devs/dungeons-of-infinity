/// @description obj_dialogue_box Clean Up Event

global.db_inst = noone;

if (!ds_queue_empty(global.db_msg_box_queue)) {
  var _msg = ds_queue_dequeue(global.db_msg_box_queue);
  msg_box(_msg[0], _msg[1], _msg[2], _msg[3]);
}
