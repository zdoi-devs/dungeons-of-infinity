/// @description obj_fairy_health Create Event - Fairy that heals Link

room_index = dungeon_get_room_index(x, y);

floor_level = get_floor_level_id(x, y);

light_index = lighting_create_light(room_index, x, y, 1.0, [0.8, 0.8, 0.8]);

sparkle_x = x;
sparkle_y = y;
sparkle_vx = 0;
sparkle_vy = 0;
sparkle_v = 0.5;

sparkle_delay = 4;
alarm[0] = sparkle_delay;

add_start = false;
add = false;

end_reached = false;
destroy_delay = 85;
flash_delay = 1;

wait_for_sound_end = false;

db_init = false;
db_started = false;

#region DialogueBox

dialogues = "I will sooth your wounds and comfort your weariness...Close your eyes and relax...";

db_script = ds_grid_create(3, 2);
var i = 0;

var _addr = 0; db_script[# 0, _addr] = DB_SCRIPT_CODE.DIALOGUE; db_script[# ++i, _addr] = dialogues; db_script[# ++i, _addr] = 1; i = 0;
_addr = 1; db_script[# 0, _addr] = DB_SCRIPT_CODE.END; db_script[# ++i, _addr] = 0; i = 0;

#endregion
