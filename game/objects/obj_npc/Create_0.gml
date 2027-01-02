/// @description obj_npc Create Event - Parent of all NPCs: dialogue and states

visible = false;

x += sprite_get_xoffset(sprite_index);
y += sprite_get_yoffset(sprite_index);

floor_level = get_floor_level_id(x, y);
room_index = dungeon_get_room_index(x, y);

state = NPC_STATE.IDLE;

spr_up = asset_get_index("spr_" + string_to_snake_case(Name) + "_up");
spr_down = asset_get_index("spr_" + string_to_snake_case(Name) + "_down");
spr_left = asset_get_index("spr_" + string_to_snake_case(Name) + "_left");
spr_right = asset_get_index("spr_" + string_to_snake_case(Name) + "_right");

wall_inst = noone;

dir = DIR_DOWN;
vx = 0;
vy = 0;

can_pause_obj = true;
last_image_speed = image_speed;

db_init = false;
db_init_child = false; // For obj_npc_sitting and obj_npc_walking
db_init_grand_child = false; // For any obj that is a obj_npc_sitting and obj_npc_walking

db_init_done = false;

db_started = false;
db_started_child = false;
db_started_grand_child = false;

db_delay = false;
db_delay_len = 8;

dialogue_index = 0;
response_index = -1;

dialogue_ignore = false;

item_holding = noone;
give_item = false;

#region DialogueBox

/// @function dialogue_get_current_sentence()
/// @desc Returns the current sentence: the response to an answer, or the next line of dialogue.
/// @return {String} The sentence
function dialogue_get_current_sentence() {
  return response_index > -1 ? response[response_index] : dialogue[dialogue_index];
}

/// @function script_function_dialogue_npc_is_question()
/// @desc Checks whether the current sentence is a question. Questions start with "?".
/// @return {Bool} True if it is
function script_function_dialogue_npc_is_question() {
  var _sentence = dialogue_get_current_sentence();
  return string_char_at(_sentence, 1) == "?"; // If first character is ?, then treat as a question, returns true
}

/// @function script_function_dialogue_npc()
/// @desc Returns the current sentence without its question mark and moves on to the next one.
/// @return {String} The sentence
function script_function_dialogue_npc() {
  var _sentence = dialogue_get_current_sentence();

  if (string_char_at(_sentence, 1) == "?")
    _sentence = string_copy(_sentence, 2, string_length(_sentence) - 1);

  if (response_index == -1) {
    dialogue_index = (dialogue_index + 1) mod array_length(dialogue);
  }

  return _sentence;
}

db_script = ds_grid_create(4, 5);
var i = 0;
var _addr = 0;

db_script[# 0, _addr] = DB_SCRIPT_CODE.IF_GOTO; db_script[# ++i, _addr] = method(self, script_function_dialogue_npc_is_question); db_script[# ++i, _addr] = 1; db_script[# ++i, _addr] = 2; i = 0; _addr++;
db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE_YES_NO; db_script[# ++i, _addr] = method(self, script_function_dialogue_npc); db_script[# ++i, _addr] = 4; db_script[# ++i, _addr] = 3; i = 0; _addr++;
db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, _addr] = method(self, script_function_dialogue_npc); db_script[# ++i, _addr] = 3; i = 0; _addr++;
db_script[# 0, _addr] = DB_SCRIPT_CODE.END; db_script[# ++i, _addr] = 0; i = 0; _addr++;
db_script[# 0, _addr] = DB_SCRIPT_CODE.END; db_script[# ++i, _addr] = 1; i = 0; _addr++;

#endregion
