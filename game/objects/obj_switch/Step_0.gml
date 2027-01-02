/// @description obj_switch Step Event

if (activated && !activated_done) {
  switch_activate(action, hidden_obj_inst);
  activated_done = true;
}
