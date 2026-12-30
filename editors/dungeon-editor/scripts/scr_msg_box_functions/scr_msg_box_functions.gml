/// @function msg_box_check(_msg_box_inst)
/// @desc Gets the answer to a message box.
/// @param {Id.Instance} _msg_box_inst Message box, or noone
/// @return {Real} A MSG_BOX value, or 0 while there is no answer
function msg_box_check(_msg_box_inst) {
  if (instance_exists(_msg_box_inst)) {
    if (_msg_box_inst.prompt_yes_no && _msg_box_inst.choice != 0) {
      return _msg_box_inst.choice;
    }
  }

  return 0;
}

/// @function msg_box_create(_msg, _prompt_yes_no)
/// @desc Opens a message box in the middle of the screen.
/// @param {String} _msg Text to show
/// @param {Bool} _prompt_yes_no True to ask for yes or no
/// @return {Id.Instance} The message box
function msg_box_create(_msg, _prompt_yes_no) {
  var _msg_box_inst = instance_create_layer(0, 0, "MsgBox", obj_msg_box);
  if (_prompt_yes_no) {
    _msg += " (Y/N)";
    _msg_box_inst.prompt_yes_no = _prompt_yes_no;
  }
  _msg_box_inst.msg = _msg;

  draw_set_font(fnt_header);
  _msg_box_inst.msg_width = string_width(_msg);
  _msg_box_inst.box_w = _msg_box_inst.msg_width + 80;
  _msg_box_inst.box_h = 80;
  _msg_box_inst.box_x = (1920 - _msg_box_inst.box_w) / 2;
  _msg_box_inst.box_y = (1080 - _msg_box_inst.box_h) / 2;

  global.msg_box_flag = true;

  return _msg_box_inst;
}
