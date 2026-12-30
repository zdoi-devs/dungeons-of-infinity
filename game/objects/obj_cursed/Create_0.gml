/// @description obj_cursed Create Event - Shows that Link has been cursed

generate_curse();

music_mute(true);

audio_play_sound(snd_cursed, 1, false);

with (obj_link) {
  link_update_state(LINK_STATE.IDLE);
}

global.paused = true;

db_script = 0;
db_init = false;
db_started = false;

#region DialogueBox

/// @function db_script_function_cursed_info()
/// @desc Returns the message about the new curse.
/// @return {String} The message
function db_script_function_cursed_info() {
  if (pendant_check(PENDANT.IMMUNITY)) {
    return "Curse blocked by the Pendant of Immunity!";
  } else {
    return "Oh No! You have been cursed!\\Effect: " + global.curse_effect_str + "\\Task: " + string_replace(global.curse_task_str, ".", "") + " to\\remove the curse.";
  }
}

db_script = ds_grid_create(3, 2);
var i = 0;

var _addr = 0; db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, _addr] = method(self, db_script_function_cursed_info); db_script[# ++i, _addr] = 1; i = 0;
_addr = 1; db_script[# 0, _addr] = DB_SCRIPT_CODE.END; db_script[# ++i, _addr] = 0;

#endregion
