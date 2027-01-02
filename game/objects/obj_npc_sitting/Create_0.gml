/// @description obj_npc_sitting Create Event - Parent of the NPCs that stay in place and look at Link

event_inherited();

if (add_wall) {
  wall_inst = wall_obj_create("Objs_" + get_floor_level_string(x, y), bbox_left, bbox_top + 8, 2, 1);
  wall_inst.is_npc = true;
}

main_dir = DIR_DOWN;

look_dist = 16;

look_at_link = false;
