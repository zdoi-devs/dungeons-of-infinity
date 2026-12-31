/// @description obj_enemy Create Event - Parent of all enemies: energy, states, hits and drops

visible = false; // All children object should have visible set to false so DepthDrawObjs can sort and draw everything manually
// If objects doesn't get sorted by DepthDrawObjs, manually set visible back to true

layer = ((floor_level == UPPER || floor_level == UPPER_LOWER) ? global.layer_id_objs_upper : global.layer_id_objs_lower);

y_base = y; // Where shadow centre is. If z > 0, shift y by z so mask follows, but draw shadow at y_base

vx = 0;
vy = 0;
vz = 0;
z = 0;
vx_extra = 0;
vy_extra = 0;

old_pos_x = 0;
old_pos_y = 0;

gravity_amount = 0;
gravity_status = false;

energy_index = 0;
energy_max = 1;
energy = 1;
attack = 0;

if (is_struct(global.enemy_data[object_index])) {
  enemy_set_energy(global.enemy_data[object_index].energy_index);
  attack = global.enemy_data[object_index].attack;
}

travel_speed = 0;

Type = 0;
color_index = 0;

dir = DIR_DOWN;

size = ENEMY_SIZE.MEDIUM;

hit = false;
hit_allowed = true;
hit_allowed_timer = 0;
hit_link_weapon_class = -1;
hit_link_weapon_index = 0;
hit_link_weapon_effect = 0;
hit_dir_x = 0;
hit_dir_y = 0;
hit_pos_x = 0;
hit_pos_y = 0;
hit_stun = false;
hit_hit_box = false;
hit_sound = SND_ENEMY_HIT;
hit_play_sound = true;
hit_started = false;

knock_back_enabled = true;
knock_back_time = 0;
knock_back_time_len = 20;
knock_back_v = 4.5;
knock_back_ignore_z_rule = false; // Ignores the if z is greater than 0 case: if(knock_back_time == 10){..	if(z > 0).. Some enemies like Zirro should still stop after being hit regardless of their height since they're always flying
knock_back_ignore_destroy = false; // Ignore the destroy phase, enemy handles it on its own (Lanmola)
knock_back_done = false;
knock_back_color_frame = 0;

pushback = false;
pushback_time = 0;
pushback_time_len = 12;
pushback_v = 3;
pushback_done = false;

stunned_start = false;
stunned_shake = false;
stunned_shake_ini_x = 0;
stunned_shake_dir = 1;
un_stun_when_hit = false;
stun_time = 240;
stun_counter = 0;
stun_done = false;

frozen_sparkle_time = 40;
frozen_sparkle_counter = 0;

on_fire_time = 80;
on_fire_counter = 0;
on_fire_inst = noone;

check_for_water = false;
in_water_spr_w = sprite_width;
in_water_spr_x_offset = 0;
in_water_spr_y_offset = -3;
in_water = false;

stop_watch = false;
stoned = false;

can_hurt_link = true;

can_shock = false;
shock_counter = 0;
shock_done = false;

pre_destroyed = false;
destroyed = false;
destroy_obj = obj_enemy_destroy;
destroy_sound = SND_ENEMY_KILL;
destroy_ignore = false;

ignore_walls = false;
contain_in_room = false;
contain_in_room_bounce = true;
collided_wall_list = ds_list_create();
wall_collide_x = false;
wall_collide_y = false;
wall_collide_bounce = false;
wall_collide_bounce_new_v_factor = 1; // What percentage of the old speed will the new speed be after colliding (0-1)

sight = true;
sight_dist = 100;
sight_offset = 10;

jump_landed = false;

light_index = -1;

reset_start_x = x;
reset_start_y = y;

last_image_speed = image_speed;

state = ENEMY_STATE.IDLE;

save_variables = []; // Variable names that should be saved / reset after reloading (color, type, etc)
