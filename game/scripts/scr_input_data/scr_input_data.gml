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
  MENU_RIGHT,
  MENU_INPUT,
  MENU_BACK
}
enum INPUT_INDEX {
  GAMEPAD,
  KEYBOARD
}

// Verbs that can be remapped, in the order of the controls pages. The menu keys of the keyboard are not in here, so that
// the menus can always be used, whatever the gamepad is set to. Neither are the D-pad and the left stick.
global.binding_verbs[INPUT_INDEX.GAMEPAD] = [INPUT_VERB.SWORD, INPUT_VERB.ACTION, INPUT_VERB.ITEM, INPUT_VERB.MAP, INPUT_VERB.STRAFE, INPUT_VERB.INVENTORY, INPUT_VERB.MENU_ACCESS, INPUT_VERB.HUD, INPUT_VERB.MENU_INPUT, INPUT_VERB.MENU_BACK];
global.binding_verbs[INPUT_INDEX.KEYBOARD] = [INPUT_VERB.UP, INPUT_VERB.DOWN, INPUT_VERB.LEFT, INPUT_VERB.RIGHT, INPUT_VERB.SWORD, INPUT_VERB.ACTION, INPUT_VERB.ITEM, INPUT_VERB.MAP, INPUT_VERB.STRAFE, INPUT_VERB.INVENTORY, INPUT_VERB.MENU_ACCESS, INPUT_VERB.HUD];

// Verbs that only work in menus. They can share a button with the other ones
global.binding_menu_verbs = [INPUT_VERB.MENU_INPUT, INPUT_VERB.MENU_BACK, INPUT_VERB.MENU_UP, INPUT_VERB.MENU_DOWN, INPUT_VERB.MENU_LEFT, INPUT_VERB.MENU_RIGHT];

// True while A and B are swapped for the menu verbs of the gamepad, see bindings_update_letters
global.binding_letters_swapped = false;

#macro BINDING_PROMPT_FRAMES 600 // How long the controls page waits for a button
#macro BINDING_RELEASE_FRAMES 8 // How long all buttons have to be up before the next press counts
#macro BINDING_RELEASE_FRAMES_MAX 120 // Goes on after this time, in case a button is stuck

#macro CONTROLLER_STICK_MAX 0.95 // A stick counts as fully tilted from here on
#macro CONTROLLER_TRIGGER_MIN 0.2 // Triggers that are let go do not always return to exactly 0

// macOS can list one controller twice: under its own name, and under a general one that starts like this
#macro CONTROLLER_DUPLICATE_NAME "Apple Extended"
global.controller_axes = [gp_axislh, gp_axislv, gp_axisrh, gp_axisrv];
global.controller_ignores_duplicate = false; // True while the game chooses the input device instead of the Input library
global.controller_time_source = undefined;
global.controller_shown = -1; // Gamepad that was used last, see controller_find_shown
