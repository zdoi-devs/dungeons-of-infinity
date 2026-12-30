/// @description obj_prisoner Create Event - Prisoner in a jail cell

floor_level = get_floor_level_id(x, y);
travel_speed = 0.25;
dir = choose(-1, 1);
change_dir_alarm_min = 60;
change_dir_alarm_max = 160;
gave_letter = false;
gave_rupees = false;
got_fortune = false;

sprite_index = asset_get_index("spr_prisoner" + string(Index));

state = prisoner_get_main_state_for_index();

alarm[0] = irandom_range(change_dir_alarm_min, change_dir_alarm_max);

db_init = false;
db_started = false;

#region DialogueBox

dialogue = global.dialogue_prisoner[Index];
dialogue_sentence = 0;

/// @function script_function_letter()
/// @desc Checks whether this prisoner still has a letter to give.
/// @return {Bool} True if so
function script_function_letter() {
  return Index == PRISONER.LETTER && !gave_letter;
}

/// @function script_function_gave_rupees()
/// @desc Checks whether this prisoner gave rupees.
/// @return {Bool} True if so
function script_function_gave_rupees() {
  return Index == PRISONER.JUSTIN && gave_rupees;
}

/// @function script_function_dialogue_prisoner()
/// @desc Returns the next line of the prisoner.
/// @return {String} The dialogue
function script_function_dialogue_prisoner() {
  if (gave_letter) {
    return text_get(global.dialogue_prisoner_gave_letter);
  } else if (got_fortune) {
    return text_get(global.dialogue_prisoner_got_fortune);
  } else {
    switch (Index) {
      case PRISONER.FORTUNE_TELLER:

        var _fortune_index = dialogue_cycle(global.dialogue_prisoner[PRISONER.FORTUNE_TELLER], global.users[global.user_index].UsedFortuneTellerReadings);

        got_fortune = true;
        return text_get("prisoner.fortune_teller.intro", [text_get(global.dialogue_prisoner[PRISONER.FORTUNE_TELLER][_fortune_index])]);

      default:
        if (dialogue_sentence >= (array_length(dialogue) - (script_function_gave_rupees() ? 1 : 0)))
          dialogue_sentence = 0;
        return text_get(dialogue[dialogue_sentence++]);
    }
  }
}

if (global.speedrun) {
  db_script = ds_grid_create(5, 4);
  var i = 0;
  var _addr = 0;

  db_script[# 0, _addr] = DB_SCRIPT_CODE.IF_GOTO; db_script[# ++i, _addr] = method(self, script_function_letter); db_script[# ++i, _addr] = 3; db_script[# ++i, _addr] = 1; i = 0;
  _addr = 1; db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, _addr] = method(self, script_function_dialogue_prisoner); db_script[# ++i, _addr] = 2; i = 0;
  _addr = 2; db_script[# 0, _addr] = DB_SCRIPT_CODE.END; db_script[# ++i, _addr] = 0; i = 0;
  _addr = 3; db_script[# 0, _addr] = DB_SCRIPT_CODE.END; db_script[# ++i, _addr] = 1; i = 0;
} else {
  db_script = ds_grid_create(5, 8);
  var i = 0;
  var _addr = 0;

  db_script[# 0, _addr] = DB_SCRIPT_CODE.IF_GOTO; db_script[# ++i, _addr] = method(self, script_function_letter); db_script[# ++i, _addr] = 2; db_script[# ++i, _addr] = 1; i = 0;
  _addr = 1; db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, _addr] = method(self, script_function_dialogue_prisoner); db_script[# ++i, _addr] = 6; i = 0;
  _addr = 2; db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE_YES_NO; db_script[# ++i, _addr] = text_get(global.dialogue_prisoner_letter_intro); db_script[# ++i, _addr] = 3; db_script[# ++i, _addr] = 5; i = 0;
  _addr = 3; db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE_YES_NO; db_script[# ++i, _addr] = text_get(global.dialogue_prisoner_letter_yes1); db_script[# ++i, _addr] = 4; db_script[# ++i, _addr] = 5; i = 0;
  _addr = 4; db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, _addr] = text_get(global.dialogue_prisoner_letter_yes2); db_script[# ++i, _addr] = 7; i = 0;
  _addr = 5; db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, _addr] = text_get(global.dialogue_prisoner_letter_no); db_script[# ++i, _addr] = 6; i = 0;
  _addr = 6; db_script[# 0, _addr] = DB_SCRIPT_CODE.END; db_script[# ++i, _addr] = 0; i = 0;
  _addr = 7; db_script[# 0, _addr] = DB_SCRIPT_CODE.END; db_script[# ++i, _addr] = 1; i = 0;
}

#endregion
