/// @description obj_heart_guy Create Event - Man who buys health or magic

visible = false; // Visible set to false so DepthDrawObjs can sort and draw everything manually

flying_frame = 0;

floor_level = get_floor_level_id(x, y);
floor_level_str = get_floor_level_string(floor_level);

z = 5;

// Type 1 = Hearts, magic = 2
sprite_index = asset_get_index("spr_heart_guy" + string(Type));
if (Type == 2)
  image_speed /= 2;

disappear = false;
disappeared = false;

db_init = false;
db_started = false;

#region DialogueBox

/// @function db_script_function_heart_guy()
/// @desc Checks whether Link has enough health to sell.
/// @return {Bool} True if he does
function db_script_function_heart_guy() {
  return LINK_HEALTH >= 3;
}

/// @function db_script_function_magic_guy()
/// @desc Checks whether Link has enough magic to sell.
/// @return {Bool} True if he does
function db_script_function_magic_guy() {
  return global.inventory.ItemData[ITEM_CLASS.MAGIC].Amount > 33;
}

dialogue_heart_guy = "Hi, I'm fealing weak, can you\\spare me 3/4 of your health?\\I'll give you all of my rupees\\in exchange.";

dialogue_heart_guy_not_enough = "Hi, I'm looking to buy health from someone. Looks like you don't have enough to spare. Come back when you have more.";

dialogue_magic_guy = "Hi, I'm fealing weak, can you\\spare me all of your magic?\\I'll give you all of my rupees\\in exchange.";

dialogue_magic_guy_not_enough = "Hi, I'm looking to buy magic from someone. Looks like you don't have enough to spare. Come back when you have more.";

dialogue_thanks_sucker = "Haha, thanks sucker!";
dialogue_beat_it = "Fine, beat it kid";

db_script = ds_grid_create(5, 7);
var i = 0;
var _addr = 0;

var _script_function = (Type == 1 ? db_script_function_heart_guy : db_script_function_magic_guy);
var _dialogue = (Type == 1 ? dialogue_heart_guy : dialogue_magic_guy);
var _not_enough = (Type == 1 ? dialogue_heart_guy_not_enough : dialogue_magic_guy_not_enough);

db_script[# 0, _addr] = DB_SCRIPT_CODE.IF_GOTO; db_script[# ++i, _addr] = method(self, _script_function); db_script[# ++i, _addr] = 1; db_script[# ++i, _addr] = 3; i = 0;
_addr = 1; db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE_YES_NO; db_script[# ++i, _addr] = _dialogue; db_script[# ++i, _addr] = 2; db_script[# ++i, _addr] = 4; i = 0;
_addr = 2; db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, _addr] = dialogue_thanks_sucker; db_script[# ++i, _addr] = 6; i = 0;
_addr = 3; db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, _addr] = _not_enough; db_script[# ++i, _addr] = 5; i = 0;
_addr = 4; db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, _addr] = dialogue_beat_it; db_script[# ++i, _addr] = 5; i = 0;
_addr = 5; db_script[# 0, _addr] = DB_SCRIPT_CODE.END; db_script[# ++i, _addr] = 0; i = 0;
_addr = 6; db_script[# 0, _addr] = DB_SCRIPT_CODE.END; db_script[# ++i, _addr] = 1; i = 0;

#endregion
