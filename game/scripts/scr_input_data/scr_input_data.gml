enum INPUT_VERB {
  SWORD,
  ACTION,
  ITEM,
  MAP,
  STRAFE,
  INVENTORY,
  MENU_ACCESS,
  HUD,
  UP,
  DOWN,
  LEFT,
  RIGHT,
  MENU_UP,
  MENU_DOWN,
  MENU_LEFT,
  MENU_RIGHT
}
enum INPUT_INDEX {
  GAMEPAD,
  KEYBOARD
}

// The verb indexes and order they appear on the menu for the different inputs
global.binding_verbs[INPUT_INDEX.GAMEPAD] = [INPUT_VERB.SWORD, INPUT_VERB.ACTION, INPUT_VERB.ITEM, INPUT_VERB.MAP, INPUT_VERB.STRAFE, INPUT_VERB.INVENTORY, INPUT_VERB.MENU_ACCESS, INPUT_VERB.HUD];
global.binding_verbs[INPUT_INDEX.KEYBOARD] = [INPUT_VERB.UP, INPUT_VERB.DOWN, INPUT_VERB.LEFT, INPUT_VERB.RIGHT, INPUT_VERB.SWORD, INPUT_VERB.ACTION, INPUT_VERB.ITEM, INPUT_VERB.MAP, INPUT_VERB.STRAFE, INPUT_VERB.INVENTORY, INPUT_VERB.MENU_ACCESS, INPUT_VERB.HUD];

global.binding_icon_count[INPUT_INDEX.GAMEPAD] = array_length(global.binding_verbs[INPUT_INDEX.GAMEPAD]);
global.binding_icon_count[INPUT_INDEX.KEYBOARD] = array_length(global.binding_verbs[INPUT_INDEX.KEYBOARD]);
global.binding_icons[INPUT_INDEX.GAMEPAD] = array_create(global.binding_icon_count[INPUT_INDEX.GAMEPAD]);
global.binding_icons[INPUT_INDEX.KEYBOARD] = array_create(global.binding_icon_count[INPUT_INDEX.KEYBOARD]);

global.binding_remap_input_index = INPUT_INDEX.GAMEPAD;
global.binding_remap_verb_index = 0;
global.binding_remap_next = false;

// macOS can list one controller twice: under its own name, and under a general one that starts like this
#macro CONTROLLER_DUPLICATE_NAME "Apple Extended"
global.controller_axes = [gp_axislh, gp_axislv, gp_axisrh, gp_axisrv];
global.controller_ignores_duplicate = false; // True while the game chooses the input device instead of the Input library
global.controller_time_source = undefined;
