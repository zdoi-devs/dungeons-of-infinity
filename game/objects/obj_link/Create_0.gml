/// @description obj_link Create Event - The player: movement, states, attacks and items

visible = false; // Visible set to false so DepthDrawObjs can sort and draw everything manually

link_load_character_index();

global.current_splits = [];

key_up = false;
key_down = false;
key_left = false;
key_right = false;
action[ACTION_KEY.UP] = false;
action[ACTION_KEY.DOWN] = false;
action[ACTION_KEY.LEFT] = false;
action[ACTION_KEY.RIGHT] = false;
action[ACTION_KEY.SWORD] = false;
action[ACTION_KEY.INTERACT] = false;
action[ACTION_KEY.ITEM] = false;
action[ACTION_KEY.JUMP] = false;
action[ACTION_KEY.STRAFE] = false;

descending_phase = 0;
descending_location = DIR_NONE;

enter_dungeon_splits = [];
move_assist = false;
move_assist_dir = DIR_NONE;
move_assist_wall_inst = noone;

init_new_dungeon = false;

vx = 0;
vy = 0;

facing = DIR_UP;
facing_lock = facing;

walk_speed = 1.5;
run_speed = 2.0;
carrying_speed = 1.25;
move_assist_speed = 1;
stair_speed = 0.5;
stairs_auto_move = false;
stairs_floor_level_dir = DIR_NONE;

room_index = 0;

auto_move_frames = 0; // How many frames to count down. Once at 0, normal control takes over. set at -1 for infinite frames(will count down never reaching 0)
auto_move_speed = 0;
auto_move_dir_x = 0;
auto_move_dir_y = 0;

pushing_wall = false;
pushing_dir_x = 0;
pushing_dir_y = 0;

sword_charge = 0;
sword_charge_speed = 0.02;
sword_charge_play_sound = true;
sword_charge_allowed = true; // Don't allow it if sword hit an enemy first
wall_poke_frame = -1; // How far Link is in poking the wall in front of him, or -1 if he does not

collided_obj_list = ds_list_create();
collided_wall_list = ds_list_create();
collided_shop_item_list = ds_list_create();

floor_level = 1;
floor_level_str = "Upper";

house_entering = false;
house_inside = false;
house_leaving = false;
house_room_index = 0;
house_old_room_index = 0;
house_x = 0;
house_y = 0;
house_old_x = 0;
house_old_y = 0;
house_door_inst = noone;

castle_entering = false;
castle_entrance_wall_inst = noone; // the wall that prevents Link from going back outside. If he collides with it(trying to go back out), the display message
allow_castle_entrance_wall_collide = true;

warp_engage = false;
warp_room_index_from = 0;
warp_room_index_to = 0;

hit_box = instance_create_layer(x, y, "ObjsHigher_Upper", obj_link_hit_box);

invincible = false;
hit_flashing_status = false;
hit_flashing_delay = 3;
hit_flashing_length = 80;
hit_sound_delay = 3;

star_active = false;
uncurse_after_star = false;

shock_enemy_x = 0;
shock_enemy_y = 0;
shock_enemy_attack = 0;

shock_draw_sword = false;

attack_points = 1;
defense_points = 0;

shield_dir = DIR_DOWN;
shield_init_data();

bow_sprite = spr_bow;
bow_arrow = BOW.NORMAL;

Lighting = false;

lamp_light_max_r = 0.6;
lamp_light_max_g = 0.6;
lamp_light_max_b = 0.6;

lamp_light_r = lamp_light_max_r;
lamp_light_g = lamp_light_max_g;
lamp_light_b = lamp_light_max_b;
lamp_strength[0] = 0;
lamp_strength[1] = 1.4;
lamp_strength[2] = 2.2;
lamp_strength[3] = 3.0; // Used for star

frozen_image_speed = undefined; // His image_speed from before the ALttP Lighting option froze him

lamp_flicker_dist = 0;
lamp_flicker_dir = 1;
lamp_flicker_max_len = 0.18;
lamp_max_flicker_len = random_range(0.01, lamp_flicker_max_len);

lamp_dim = 1;
lamp_dim_min = 0;

light_array_index[0] = 0; // Link's index will always be 0 in the LightArray

shop_item_look = noone;
allow_fairy = true;

item_holding = noone;

hold_boss_crystal = false;

cape = false;

aghanim_taking_items = false;

inventory_full_inst = noone;

standing_on_map = false;
standing_on_compass = false;

low_health_sound = noone;

last_door_id = noone;

going_thru_closed_door = false;
going_thru_closed_door_id = noone;

door_passage = array_create(4, 0);
in_door_passage = 0;
passage_orientation = TOP_BOTTOM;

in_door = false; // Touching the door would trigger true
in_door_full = false; // Only true when his full body is in the door
in_door_facing = false;
in_door_block_item = false;
in_door_aligned = true;
in_door_house = false;

in_water = false;

star_colors = [KNOCKBACK_RED, KNOCKBACK_INVERT, KNOCKBACK_GREEN, KNOCKBACK_BRIGHT, KNOCKBACK_BLUE, KNOCKBACK_INVERT, KNOCKBACK_GREYSCALE, KNOCKBACK_BRIGHT];
star_color_index = 0;
star_color_delay = 6;
star_sparkle_dist = 16;
star_light_colors = [[1.25, 0.65, 0.65], [1.25, 1.25, 0.65], [0.65, 1.25, 0.65], [1.25, 1.25, 0.65], [0.65, 0.65, 1.25], [1.25, 1.25, 0.65]];
star_light_index = 0;
star_timer = 500;

fall_spawn_x = 0;
fall_spawn_y = 0;
fall_spawn_floor_level = UPPER;
fall_spawn_facing = DIR_UP;

bounce_back = false;

dash_charge = 0; // Frames until Link starts running, or -1 while he runs
dash_frame = 0; // Frames since he started running
dash_step = 0; // Step of his walking animation
dash_progress = -infinity; // Farthest position that Link reached in this dash, along its direction
dash_stuck_frames = 0; // Frames since then
dash_was_diagonal = false; // Two directions were pressed in the last frame
dash_resume = false; // He goes on running in the next room
dash_item_dialogue = false; // The open dialogue box is about an item he picked up, so he goes on running after it
dash_dust = noone;
dash_bonk_z = 0; // Height above the floor after running into a wall
dash_bonk_z_speed = 0;

blast_frames = 0; // Frames that a bomb still blows Link away for, or 0 if none does. See link_blast
blast_z = 0; // Height above the floor
blast_z_speed = 0;
blast_z_speed_start = 0;
blast_bounces = 0; // Times he hit the floor

global.cursed = false;

link_set_starting_items();

link_update_state(LINK_STATE.STANDING);
