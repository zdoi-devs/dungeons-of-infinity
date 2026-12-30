/// @description obj_npc_old_lady Create Event - Old lady waiting for a letter

enum NPC_STATE_OLD_LADY {
  SLEEPING,
  WAKING,
  AWAKE,
  LETTER,
  REWARD,
  FAREWELL
}
state = NPC_STATE_OLD_LADY.SLEEPING;

wake_init = false;
wake_head_frame = 0;
wake_head_frames = [1, 0, 1, 0, 1, 1, 1, 2, 2];

dying_init = false;
dying_head_frame = 0;
dying_head_frames = [1, 1, 1, 0, 0];

ani_delay = 16;

delivered_letter = false;

turning_grey = false;
turning_grey_alpha = 0;

floor_level = get_floor_level_id(x, y);

db_init = false;
db_started = false;

#region DialogueBox

dialogue_intro = text_get("old_lady.intro");
dialogue_letter = text_get("old_lady.letter");
dialogue_no_letter = text_get("old_lady.no_letter");

dialogue_read_letter = text_get("old_lady.read_letter");

dialogue_thank_you = text_get("old_lady.thank_you");
dialogue_farewell = text_get("old_lady.farewell");

/// @function script_function_old_lady_letter()
/// @desc Checks whether Link has the letter or already delivered it.
/// @return {Bool} True if he does or did
function script_function_old_lady_letter() {
  return global.inventory.ItemData[ITEM_CLASS.LETTER].Owns[0] || delivered_letter;
}

/// @function script_function_old_lady_dialogue_awake()
/// @desc Returns what she says after waking up.
/// @return {String} The dialogue
function script_function_old_lady_dialogue_awake() {
  return dialogue_intro + " " + (script_function_old_lady_letter() ? dialogue_letter : dialogue_no_letter);
}

/// @function script_function_old_lady_dialogue_farewell()
/// @desc Returns her last words.
/// @return {String} The dialogue
function script_function_old_lady_dialogue_farewell() {
  return (script_function_old_lady_letter() ? dialogue_thank_you + dialogue_farewell : dialogue_farewell);
}

db_script_awake = ds_grid_create(5, 4);
var i = 0;
var _addr = 0;

db_script_awake[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE; db_script_awake[# ++i, _addr] = method(self, script_function_old_lady_dialogue_awake); db_script_awake[# ++i, _addr] = 1; i = 0;
_addr = 1; db_script_awake[# 0, _addr] = DB_SCRIPT_CODE.IF_GOTO; db_script_awake[# ++i, _addr] = method(self, script_function_old_lady_letter); db_script_awake[# ++i, _addr] = 3; db_script_awake[# ++i, _addr] = 2; i = 0;
_addr = 2; db_script_awake[# 0, _addr] = DB_SCRIPT_CODE.END; db_script_awake[# ++i, _addr] = 0; i = 0;
_addr = 3; db_script_awake[# 0, _addr] = DB_SCRIPT_CODE.END; db_script_awake[# ++i, _addr] = 1; i = 0;

db_script_letter = ds_grid_create(5, 2);
i = 0;
_addr = 0;

db_script_letter[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE; db_script_letter[# ++i, _addr] = dialogue_read_letter; db_script_letter[# ++i, _addr] = 1; i = 0;
_addr = 1; db_script_letter[# 0, _addr] = DB_SCRIPT_CODE.END; db_script_letter[# ++i, _addr] = 0; i = 0;

db_script_farewell = ds_grid_create(5, 4);
i = 0;
_addr = 0;

db_script_farewell[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE; db_script_farewell[# ++i, _addr] = method(self, script_function_old_lady_dialogue_farewell); db_script_farewell[# ++i, _addr] = 1; i = 0;
_addr = 1; db_script_farewell[# 0, _addr] = DB_SCRIPT_CODE.IF_GOTO; db_script_farewell[# ++i, _addr] = method(self, script_function_old_lady_letter); db_script_farewell[# ++i, _addr] = 3; db_script_farewell[# ++i, _addr] = 2; i = 0;
_addr = 2; db_script_farewell[# 0, _addr] = DB_SCRIPT_CODE.END; db_script_farewell[# ++i, _addr] = 0; i = 0;
_addr = 3; db_script_farewell[# 0, _addr] = DB_SCRIPT_CODE.END; db_script_farewell[# ++i, _addr] = 1; i = 0;

#endregion
