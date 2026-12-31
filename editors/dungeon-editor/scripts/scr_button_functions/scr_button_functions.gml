/// @function button_create(_x, _y, _checkbox, [_content], [_font_or_height])
/// @desc Creates a button. Pass a sprite, a text and its font, or a width and a height.
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @param {Bool} _checkbox True to add a check box
/// @param {Asset.GMSprite,String,Real} [_content] Sprite, text or width
/// @param {Asset.GMFont,Real} [_font_or_height] Font of the text, or the height
/// @return {Id.Instance} The new button
function button_create(_x, _y, _checkbox, _content = undefined, _font_or_height = undefined) {
  var _obj_inst = instance_create_layer(_x, _y, "UI", obj_button);
  _obj_inst.checkbox = _checkbox;

  var _button_w = 16;
  var _button_h = 16;
  if (is_string(_content)) {
    // text
    _obj_inst.text = _content;
    _obj_inst.font = _font_or_height;
    draw_set_font(_obj_inst.font);
    _button_w = string_width(_obj_inst.text) + 4;
    _button_h = string_height(_obj_inst.text) + 3;
  } else if (_font_or_height != undefined) {
    // width and height
    _button_w = _content;
    _button_h = _font_or_height;
  } else if (_content != undefined && sprite_exists(_content)) {
    // sprite. Don't use argument_count to detect it, optional parameters are counted even if they are left out
    _obj_inst.button_sprite = _content;
    _button_w = sprite_get_width(_obj_inst.button_sprite) + 6;
    _button_h = sprite_get_height(_obj_inst.button_sprite) + 4;
  }

  _obj_inst.W = _button_w;
  _obj_inst.H = _button_h;

  return _obj_inst;
}
