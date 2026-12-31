/// @function sign_create(_x, _y, _text, [_hidden])
/// @desc Creates a sign.
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @param {String} _text Text on the sign
/// @param {Bool} [_hidden] True to hide the sign, leaving only its text
function sign_create(_x, _y, _text, _hidden = false) {
  var _sign_inst = instance_create_layer(_x, _y, "Objs_" + get_floor_level_string(_x, _y), obj_sign);
  _sign_inst.dialogue = _text;
  _sign_inst.db_script[# 1, 0] = _sign_inst.dialogue;
  _sign_inst.hidden = _hidden;
  if (_hidden) {
    instance_destroy(_sign_inst.wall_obj);
    _sign_inst.wall_obj = noone;
  }
}
