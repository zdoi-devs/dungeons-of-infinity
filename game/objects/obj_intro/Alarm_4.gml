/// @description obj_intro Alarm 4 Event - Next message

state = INTRO_STATE.INTRO;
msg_box(dialogue[dialogue_index]);
dialogue_active = true;
dialogue_index++;
global.db_inst.center_text = true;
global.db_inst.show_box = false;
