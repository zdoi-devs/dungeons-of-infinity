/// @description obj_boss_moldorm Create Event - Head of the Moldorm boss, which controls the whole fight

event_inherited();

visible = true;

room_x = global.level.Rooms[room_index].x;
room_y = global.level.Rooms[room_index].y;

dir = 270;
dir_v = 0;
eye_a = 270;

travel_speed[0] = 1.6;
travel_speed[1] = 2.2;
speed_index = 0;
low_energy = 7; // When to start moving faster

knock_back_enabled = false;
wall_collide_bounce = true;

can_hurt_link = false;
hunt_link = false;

var _var_struct = { floor_level: UPPER, item_holding: -1, section_id: 0, room_index: room_index };

body_inst[MOLDORM_SECTION.BODY_L1] = instance_create_layer(x, y, "ObjsHigher_Upper", obj_boss_moldorm_body_l, _var_struct);
body_inst[MOLDORM_SECTION.BODY_L2] = instance_create_layer(x, y, "ObjsHigher_Upper", obj_boss_moldorm_body_l, _var_struct);
body_inst[MOLDORM_SECTION.BODY_S] = instance_create_layer(x, y, "ObjsHigher_Upper", obj_boss_moldorm_body_s, _var_struct);
body_inst[MOLDORM_SECTION.TAIL] = instance_create_layer(x, y, "ObjsHigher_Upper", obj_boss_moldorm_tail, _var_struct);

body_inst[MOLDORM_SECTION.BODY_L1].depth = depth + 1;
body_inst[MOLDORM_SECTION.BODY_L2].depth = depth + 2;
body_inst[MOLDORM_SECTION.BODY_S].depth = depth + 3;
body_inst[MOLDORM_SECTION.TAIL].depth = depth + 4;

ppx = array_create(49, x);
ppy = array_create(49, y);

pp[MOLDORM_SECTION.BODY_L1][0] = 16;
pp[MOLDORM_SECTION.BODY_L1][1] = 10;
pp[MOLDORM_SECTION.BODY_L2][0] = 29;
pp[MOLDORM_SECTION.BODY_L2][1] = 19;
pp[MOLDORM_SECTION.BODY_S][0] = 40;
pp[MOLDORM_SECTION.BODY_S][1] = 26;
pp[MOLDORM_SECTION.TAIL][0] = 48;
pp[MOLDORM_SECTION.TAIL][1] = 31;

final_explosions = 8;
show_head = true;
boss_destroyed = false;
heart_collected = false;

sound = noone;
sound_paused = false;

obj_set_image_speed(image_speed);

enemy_update_state(ENEMY_STATE.SLEEP);

// What is like in A Link to the Past. Changing the logic option only affects the next fight, while
// alttp_enemies_update_visuals() keeps the other one up to date
alttp_visuals = global.alttp_enemies[ALTTP_ENEMY.MOLDORM].visuals;
alttp_logic = global.alttp_enemies[ALTTP_ENEMY.MOLDORM].logic;
if (alttp_logic)
  moldorm_init_alttp();
else
  alarm[0] = 200;
moldorm_init_looks();

init = true;
