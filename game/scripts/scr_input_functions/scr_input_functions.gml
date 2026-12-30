/// @function get_input_index_str(_input_index)
/// @desc Returns the Input library's profile name of a device.
/// @param {Enum.INPUT_INDEX} _input_index Input device (keyboard or gamepad)
/// @return {String} "gamepad" or "keyboard"
function get_input_index_str(_input_index) {
  switch (_input_index) {
    case INPUT_INDEX.GAMEPAD:
      return "gamepad";
    case INPUT_INDEX.KEYBOARD:
      return "keyboard";
  }
}

/// @function get_input_id(_input_index)
/// @desc Returns the Input library's source of a device.
/// @param {Enum.INPUT_INDEX} _input_index Input device (keyboard or gamepad)
/// @return {Struct} INPUT_GAMEPAD or INPUT_KEYBOARD
function get_input_id(_input_index) {
  switch (_input_index) {
    case INPUT_INDEX.GAMEPAD:
      return INPUT_GAMEPAD;
    case INPUT_INDEX.KEYBOARD:
      return INPUT_KEYBOARD;
  }
}

/// @function get_input_verb_str(_verb_index)
/// @desc Returns the Input library's name of a verb.
/// @param {Enum.INPUT_VERB} _verb_index Verb to look up
/// @return {String} Name of the verb
function get_input_verb_str(_verb_index) {
  switch (_verb_index) {
    case INPUT_VERB.SWORD:
      return "sword";
    case INPUT_VERB.ACTION:
      return "action";
    case INPUT_VERB.ITEM:
      return "item";
    case INPUT_VERB.STRAFE:
      return "strafe";
    case INPUT_VERB.MAP:
      return "map";
    case INPUT_VERB.INVENTORY:
      return "inventory";
    case INPUT_VERB.MENU_ACCESS:
      return "menu_access";
    case INPUT_VERB.HUD:
      return "hud";
    case INPUT_VERB.UP:
      return "up";
    case INPUT_VERB.DOWN:
      return "down";
    case INPUT_VERB.LEFT:
      return "left";
    case INPUT_VERB.RIGHT:
      return "right";
    case INPUT_VERB.MENU_UP:
      return "menu_up";
    case INPUT_VERB.MENU_DOWN:
      return "menu_down";
    case INPUT_VERB.MENU_LEFT:
      return "menu_left";
    case INPUT_VERB.MENU_RIGHT:
      return "menu_right";
  }
}

/// @function bindings_get_icons(_input_index)
/// @desc Refreshes the button icons shown on the controls page.
/// @param {Enum.INPUT_INDEX} _input_index Input device (keyboard or gamepad)
function bindings_get_icons(_input_index) {
  var _input_index_str = get_input_index_str(_input_index);
  for (var i = 0; i < global.binding_icon_count[_input_index]; i++) {
    var _verb_str = get_input_verb_str(global.binding_verbs[_input_index][i]);
    var _icon = input_binding_get_icon(input_binding_get(_verb_str,,, _input_index_str));
    global.binding_icons[_input_index][i] = (_icon == "unknown" ? "" : _icon);
    global.binding_icons[_input_index][i] = string_replace(global.binding_icons[_input_index][i], "empty", "");
    global.binding_icons[_input_index][i] = string_replace(global.binding_icons[_input_index][i], "Empty", "");
    global.binding_icons[_input_index][i] = string_replace(global.binding_icons[_input_index][i], "arrow ", "");
    global.binding_icons[_input_index][i] = string_replace(global.binding_icons[_input_index][i], "thumbstick l", "LTS");
    global.binding_icons[_input_index][i] = string_replace(global.binding_icons[_input_index][i], "thumbstick r", "RTS");
    global.binding_icons[_input_index][i] = string_replace(global.binding_icons[_input_index][i], "thumbstick", "TS");
    global.binding_icons[_input_index][i] = text_get_or("binding." + global.binding_icons[_input_index][i], global.binding_icons[_input_index][i]);
  }
}

/// @function bindings_clear(_input_index)
/// @desc Removes every binding of a device.
/// @param {Enum.INPUT_INDEX} _input_index Input device (keyboard or gamepad)
function bindings_clear(_input_index) {
  var _input_index_str = get_input_index_str(_input_index);
  for (var i = 0; i < global.binding_icon_count[_input_index]; i++) {
    input_binding_set(get_input_verb_str(global.binding_verbs[_input_index][i]), input_binding_empty(),,, _input_index_str);
  }
}

/// @function input_binding_scan_set_success(_binding)
/// @desc Stores the button the player just pressed for the verb being remapped, then moves on.
/// @param {Struct} _binding Binding found by the Input library
function input_binding_scan_set_success(_binding) {
  switch (_binding.__value) {
    default:
      var _verb_str = get_input_verb_str(global.binding_verbs[global.binding_remap_input_index][global.binding_remap_verb_index]);
      var _input_index_str = get_input_index_str(global.binding_remap_input_index);
      input_binding_set(_verb_str, _binding,,, _input_index_str);
      bindings_remap_check_next();
      break;
  }
}

/// @function input_binding_scan_set_failure(_error_code)
/// @desc Handles a failed button scan: tries again, or stops remapping.
/// @param {Enum.INPUT_BINDING_SCAN_EVENT} _error_code Reason of the failure
function input_binding_scan_set_failure(_error_code) {
  switch (_error_code) {
    case INPUT_BINDING_SCAN_EVENT.SOURCE_INVALID:
    case INPUT_BINDING_SCAN_EVENT.SOURCE_CHANGED:
    case INPUT_BINDING_SCAN_EVENT.LOST_FOCUS:
      global.binding_remap_next = true;
      break;

    case INPUT_BINDING_SCAN_EVENT.SCAN_TIMEOUT:
    case INPUT_BINDING_SCAN_EVENT.PLAYER_DISCONNECTED:
    case INPUT_BINDING_SCAN_EVENT.PLAYER_IS_GHOST:
      bindings_remap_exit();
      break;

    default:
      var _verb_str = get_input_verb_str(global.binding_verbs[global.binding_remap_input_index][global.binding_remap_verb_index]);
      var _input_index_str = get_input_index_str(global.binding_remap_input_index);
      input_binding_set(_verb_str, input_binding_empty(),,, _input_index_str);
      bindings_remap_check_next();
      break;
  }
}

/// @function bindings_remap_check_next()
/// @desc Moves on to the next verb to remap, or saves the controls after the last one.
function bindings_remap_check_next() {
  if (global.binding_remap_verb_index < global.binding_icon_count[global.binding_remap_input_index] - 1) {
    global.binding_remap_verb_index++;
    global.binding_remap_next = true;
  } else {
    user_save_controls();

    bindings_remap_exit();
  }
  bindings_get_icons(global.binding_remap_input_index);
}

/// @function bindings_remap_exit()
/// @desc Leaves remapping mode and gives control back to the menu.
function bindings_remap_exit() {
  obj_menu.bindings_remap = false;
  obj_menu.menu_active = true;
  input_binding_scan_abort();
  input_binding_scan_params_clear();
  io_clear();
  input_clear_momentary(true);
  instance_destroy(obj_input_remap);
}
