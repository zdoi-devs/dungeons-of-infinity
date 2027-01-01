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
    case INPUT_VERB.MENU_INPUT:
      return "menu_input";
    case INPUT_VERB.MENU_BACK:
      return "menu_back";
  }
}

/// @function binding_read(_input_index, _verb_index, _slot)
/// @desc Returns what a slot of a verb is set to.
/// @param {Enum.INPUT_INDEX} _input_index Input device (keyboard or gamepad)
/// @param {Enum.INPUT_VERB} _verb_index Verb to look up
/// @param {Real} _slot Index of the slot
/// @return {Struct} Binding of the Input library, which can be an empty one
function binding_read(_input_index, _verb_index, _slot) {
  return input_binding_get(get_input_verb_str(_verb_index),, _slot, get_input_index_str(_input_index));
}

/// @function binding_write(_input_index, _verb_index, _slot, _binding)
/// @desc Sets a slot of a verb, without looking at the other ones.
/// @param {Enum.INPUT_INDEX} _input_index Input device (keyboard or gamepad)
/// @param {Enum.INPUT_VERB} _verb_index Verb to change
/// @param {Real} _slot Index of the slot
/// @param {Struct} _binding Binding of the Input library
function binding_write(_input_index, _verb_index, _slot, _binding) {
  input_binding_set(get_input_verb_str(_verb_index), _binding,, _slot, get_input_index_str(_input_index));
}

/// @function binding_to_text(_binding)
/// @desc Turns a binding into a text, which can be compared with others and turned back.
/// @param {Struct} _binding Binding of the Input library
/// @return {String} The text, which is empty for an empty binding
function binding_to_text(_binding) {
  if (_binding.__type == undefined)
    return "";
  return _binding.__type + "," + string(_binding.__value) + "," + (_binding.__axis_negative == true ? "1" : "0");
}

/// @function binding_from_text(_text)
/// @desc Creates a binding from a text made by binding_to_text().
/// @param {String} _text The text
/// @return {Struct} Binding of the Input library
function binding_from_text(_text) {
  var _binding = input_binding_empty();
  if (_text != "") {
    var _parts = string_split(_text, ",");
    _binding.__import({ type: _parts[0], value: real(_parts[1]), axis_negative: _parts[2] == "1" });
  }
  return _binding;
}

/// @function binding_get_name(_input_index, _binding)
/// @desc Returns the name of a button or key. Buttons are named after the connected gamepad, even while the player
/// uses the keyboard.
/// @param {Enum.INPUT_INDEX} _input_index Input device (keyboard or gamepad)
/// @param {Struct} _binding Binding of the Input library
/// @return {String} The name, or "-" for an empty binding
function binding_get_name(_input_index, _binding) {
  if (_binding.__type == undefined)
    return "-";

  if (_input_index == INPUT_INDEX.GAMEPAD) {
    var _type = input_gamepad_get_type(controller_find_shown());
    if (_type != INPUT_GAMEPAD_TYPE_UNKNOWN)
      input_player_gamepad_type_override_set(_type);
  }
  var _name = input_binding_get_icon(_binding);
  input_player_gamepad_type_override_set(undefined);

  _name = string_replace(_name, "arrow ", "");
  _name = string_replace(_name, "thumbstick l", "LTS");
  _name = string_replace(_name, "thumbstick r", "RTS");
  _name = string_replace(_name, "thumbstick", "TS");
  return text_get_or("binding." + _name, _name);
}

/// @function binding_count(_input_index, _verb_index)
/// @desc Counts the slots of a verb that are not empty.
/// @param {Enum.INPUT_INDEX} _input_index Input device (keyboard or gamepad)
/// @param {Enum.INPUT_VERB} _verb_index Verb to look up
/// @return {Real} Number of slots
function binding_count(_input_index, _verb_index) {
  var _count = 0;
  for (var i = 0; i < INPUT_MAX_ALTERNATE_BINDINGS; i++) {
    if (binding_to_text(binding_read(_input_index, _verb_index, i)) != "")
      _count++;
  }
  return _count;
}

/// @function binding_clear(_input_index, _verb_index, _slot)
/// @desc Empties a slot of a verb. The last button of a menu verb stays, because the menus need it.
/// @param {Enum.INPUT_INDEX} _input_index Input device (keyboard or gamepad)
/// @param {Enum.INPUT_VERB} _verb_index Verb to change
/// @param {Real} _slot Index of the slot
/// @return {Bool} True if the slot is empty now
function binding_clear(_input_index, _verb_index, _slot) {
  if (binding_to_text(binding_read(_input_index, _verb_index, _slot)) == "")
    return true;
  if (array_contains(global.binding_menu_verbs, _verb_index) && binding_count(_input_index, _verb_index) == 1)
    return false;

  binding_write(_input_index, _verb_index, _slot, input_binding_empty());
  return true;
}

/// @function binding_assign(_input_index, _verb_index, _slot, _binding)
/// @desc Sets a slot of a verb. If another slot already has the button, the two slots swap. Menu verbs and the other
/// ones can have the same button. Only the pause menu checks both, and there Menu Confirm goes first.
/// @param {Enum.INPUT_INDEX} _input_index Input device (keyboard or gamepad)
/// @param {Enum.INPUT_VERB} _verb_index Verb to change
/// @param {Real} _slot Index of the slot
/// @param {Struct} _binding Binding of the Input library
/// @return {Bool} False if nothing changed, because a menu verb would lose its last button
function binding_assign(_input_index, _verb_index, _slot, _binding) {
  var _verbs = global.binding_verbs[_input_index];
  var _is_menu_verb = array_contains(global.binding_menu_verbs, _verb_index);
  var _text = binding_to_text(_binding);
  var _old_text = binding_to_text(binding_read(_input_index, _verb_index, _slot));

  for (var i = 0; i < array_length(_verbs); i++) {
    var _other = _verbs[i];
    if (array_contains(global.binding_menu_verbs, _other) != _is_menu_verb)
      continue;

    for (var j = 0; j < INPUT_MAX_ALTERNATE_BINDINGS; j++) {
      if (_other == _verb_index && j == _slot)
        continue;
      if (binding_to_text(binding_read(_input_index, _other, j)) != _text)
        continue;

      if (_old_text == "" && _other != _verb_index && !binding_clear(_input_index, _other, j))
        return false;
      binding_write(_input_index, _other, j, binding_from_text(_old_text));
    }
  }

  binding_write(_input_index, _verb_index, _slot, _binding);
  return true;
}

/// @function binding_text_swap_letters(_text)
/// @desc Swaps the bottom and the right face button in a text made by binding_to_text() or menu_get_bindings().
/// @param {String} _text The text
/// @return {String} The new text
function binding_text_swap_letters(_text) {
  var _bottom = binding_to_text(input_binding_gamepad_button(gp_face1));
  var _right = binding_to_text(input_binding_gamepad_button(gp_face2));
  var _parts = string_split(_text, "|");
  for (var i = 0; i < array_length(_parts); i++) {
    if (_parts[i] == _bottom)
      _parts[i] = _right;
    else if (_parts[i] == _right)
      _parts[i] = _bottom;
  }
  return string_join_ext("|", _parts);
}

/// @function bindings_swap_letters()
/// @desc Swaps A and B for Menu Confirm and Menu Cancel on the gamepad.
function bindings_swap_letters() {
  var _verbs = [INPUT_VERB.MENU_INPUT, INPUT_VERB.MENU_BACK];
  for (var i = 0; i < array_length(_verbs); i++) {
    for (var j = 0; j < INPUT_MAX_ALTERNATE_BINDINGS; j++) {
      var _text = binding_to_text(binding_read(INPUT_INDEX.GAMEPAD, _verbs[i], j));
      binding_write(INPUT_INDEX.GAMEPAD, _verbs[i], j, binding_from_text(binding_text_swap_letters(_text)));
    }
  }
  global.binding_letters_swapped = !global.binding_letters_swapped;
}

/// @function bindings_update_letters()
/// @desc Keeps Menu Confirm and Menu Cancel on the same letters when the player changes the gamepad. Nintendo has A on
/// the right and B at the bottom, and the others have them the other way around. The verbs of the game stay in place.
function bindings_update_letters() {
  var _index = controller_find_shown();
  if (_index == -1)
    exit;

  var _is_nintendo = input_gamepad_get_type(_index) == INPUT_GAMEPAD_TYPE_SWITCH;
  if (_is_nintendo == global.binding_letters_swapped)
    exit;
  bindings_swap_letters();

  // The controls page can be open, and has to compare with the same buttons as before
  with (obj_menu) {
    var _snapshot = menu_snapshot[MENU_INDEX.CONTROLS_GAMEPAD];
    if (_snapshot == undefined)
      continue;
    for (var i = 0; i < array_length(_snapshot); i++) {
      var _row = menu[MENU_INDEX.CONTROLS_GAMEPAD][i];
      if (menu_row_is_binding(_row) && array_contains(global.binding_menu_verbs, _row.verb_index))
        _snapshot[@ i] = binding_text_swap_letters(_snapshot[i]);
    }
  }
}

/// @function bindings_restore_letters()
/// @desc Call this after the bindings of the gamepad were loaded or reset. They never have A and B swapped then.
function bindings_restore_letters() {
  if (!global.binding_letters_swapped)
    exit;
  global.binding_letters_swapped = false;
  bindings_swap_letters();
}

/// @function bindings_export_gamepad()
/// @desc Returns the bindings of the gamepad for the user data, where A and B are never swapped.
/// @return {Struct} Profile of the Input library
function bindings_export_gamepad() {
  var _is_swapped = global.binding_letters_swapped;
  if (_is_swapped)
    bindings_swap_letters();
  var _profile = input_profile_export("gamepad",, false);
  if (_is_swapped)
    bindings_swap_letters();
  return _profile;
}

/// @function bindings_restore_menu_keys()
/// @desc Gives the menu verbs of the keyboard their default keys, whatever the user data says. They are the way out if
/// the gamepad can't be used.
function bindings_restore_menu_keys() {
  var _profile = get_input_index_str(INPUT_INDEX.KEYBOARD);
  for (var i = 0; i < array_length(global.binding_menu_verbs); i++) {
    var _verb_str = get_input_verb_str(global.binding_menu_verbs[i]);
    for (var j = 0; j < INPUT_MAX_ALTERNATE_BINDINGS; j++) {
      input_binding_set(_verb_str, input_binding_get(_verb_str, "default", j, _profile),, j, _profile);
    }
  }
}

/// @function controller_apply_thresholds()
/// @desc Sets how far the sticks and triggers have to move until they count as pressed.
function controller_apply_thresholds() {
  var _stick_min = min(global.gamepad_analogue_threshold, CONTROLLER_STICK_MAX - 0.05);
  for (var i = 0; i < array_length(global.controller_axes); i++) {
    input_axis_threshold_set(global.controller_axes[i], _stick_min, CONTROLLER_STICK_MAX);
  }
  input_axis_threshold_set(gp_shoulderlb, CONTROLLER_TRIGGER_MIN, 1);
  input_axis_threshold_set(gp_shoulderrb, CONTROLLER_TRIGGER_MIN, 1);
}

/// @function controller_find_shown()
/// @desc Returns the gamepad that the controls page shows the button names of.
/// @return {Real} Index of the player's gamepad. While the player uses the keyboard, the last one or any connected one.
/// -1 if there is none
function controller_find_shown() {
  var _duplicate = controller_find_duplicate();
  var _index = input_player_get_gamepad();
  if (_index == _duplicate || !input_gamepad_is_connected(_index))
    _index = global.controller_shown;

  if (_index == _duplicate || !input_gamepad_is_connected(_index)) {
    _index = -1;
    for (var i = 0; i < array_length(INPUT_GAMEPAD); i++) {
      if (i != _duplicate && input_gamepad_is_connected(i)) {
        _index = i;
        break;
      }
    }
  }

  global.controller_shown = _index;
  return _index;
}

/// @function controller_start_updates()
/// @desc Keeps checking the connected controllers from now on, in every room.
function controller_start_updates() {
  // The old one is gone if the game was restarted
  if (!is_undefined(global.controller_time_source) && time_source_exists(global.controller_time_source))
    exit;

  global.controller_time_source = time_source_create(
    time_source_global, 1, time_source_units_frames, controller_update, [], -1
  );
  time_source_start(global.controller_time_source);
}

/// @function controller_update()
/// @desc Ignores controllers that the system lists twice, which only macOS does, and adapts A and B to the controller.
function controller_update() {
  if (os_type == os_macosx)
    controller_update_source();
  bindings_update_letters();
}

/// @function controller_update_source()
/// @desc Chooses between the controllers and the keyboard instead of the Input library while a controller is listed
/// twice. The library would use both copies in turn, and every button press would count again for the other one.
function controller_update_source() {
  var _duplicate = controller_find_duplicate();
  if (_duplicate == -1) {
    if (global.controller_ignores_duplicate) {
      global.controller_ignores_duplicate = false;
      input_source_mode_set(INPUT_SOURCE_MODE.HOTSWAP);
    }
    exit;
  }

  if (!global.controller_ignores_duplicate) {
    global.controller_ignores_duplicate = true;
    input_source_mode_set(INPUT_SOURCE_MODE.FIXED);
  }

  if (input_binding_scan_in_progress())
    exit;

  // Another controller that is being used, or any other one if the current one is the copy
  var _is_using_duplicate = input_source_using(INPUT_GAMEPAD[_duplicate]);
  for (var i = 0; i < array_length(INPUT_GAMEPAD); i++) {
    if (i == _duplicate || !input_gamepad_is_connected(i) || input_source_using(INPUT_GAMEPAD[i]))
      continue;

    if (_is_using_duplicate || controller_has_input(i)) {
      input_source_set(INPUT_GAMEPAD[i], 0, INPUT_HOTSWAP_AUTO_PROFILE);
      exit;
    }
  }

  if (!input_source_using(INPUT_KEYBOARD) && input_source_detect_input(INPUT_KEYBOARD))
    input_source_set(INPUT_KEYBOARD, 0, INPUT_HOTSWAP_AUTO_PROFILE);
}

/// @function controller_find_duplicate()
/// @desc Looks for a controller that macOS lists under a general name of Apple, next to the entry with its own name.
/// @return {Real} Index of the entry to ignore, or -1 if there is none
function controller_find_duplicate() {
  var _duplicate = -1;
  var _has_other = false;
  for (var i = 0; i < array_length(INPUT_GAMEPAD); i++) {
    if (!input_gamepad_is_connected(i))
      continue;

    if (string_starts_with(input_gamepad_get_description(i), CONTROLLER_DUPLICATE_NAME))
      _duplicate = i;
    else
      _has_other = true;
  }

  return _has_other ? _duplicate : -1;
}

/// @function controller_has_input(_gamepad_index)
/// @desc Checks whether a button of a controller was just pressed, or one of its sticks moved.
/// @param {Real} _gamepad_index Index of the controller
/// @return {Bool} True if so
function controller_has_input(_gamepad_index) {
  if (input_source_detect_input(INPUT_GAMEPAD[_gamepad_index]))
    return true;

  for (var i = 0; i < array_length(global.controller_axes); i++) {
    var _axis = global.controller_axes[i];
    if (abs(input_gamepad_value(_gamepad_index, _axis)) > INPUT_DEFAULT_AXIS_MIN_THRESHOLD && input_gamepad_delta(_gamepad_index, _axis) != 0)
      return true;
  }

  return false;
}
