/// @description obj_enemy_zol Create Event - Zol, a slime

event_inherited();

size = ENEMY_SIZE.SMALL;

gravity_amount = -0.125;

dir_x = 0;
dir_y = 0;
move_count = 0;
look_dir = 1;
wall_collide_bounce = true;

check_for_water = true;
in_water_spr_w = sprite_width + 4;
in_water_spr_y_offset = -2;

// Areas that Zol can spawn in. These will be the same as the enemy areas in the templates. This is to prevent him from spawning near stairs where he can get stuck
var _room = global.level.Rooms[room_index];
var _enemy_area_array = global.templates_room[_room.template_class][_room.template_sub_class][_room.template_index][$ "Sections"][section_id][$ "Enemies"];
enemy_areas_in_template = array_length(_enemy_area_array);
spawn_areas = ds_grid_create(4, enemy_areas_in_template); // x1, y1, x2, y2
for (var i = 0; i < enemy_areas_in_template; i++) {
  var _x1 = _room.x + _enemy_area_array[i].x;
  var _y1 = _room.y + _enemy_area_array[i].y;
  var _x2 = _x1 + _enemy_area_array[i].width - 1;
  var _y2 = _y1 + _enemy_area_array[i].height - 1;
  ds_grid_add(spawn_areas, 0, i, _x1);
  ds_grid_add(spawn_areas, 1, i, _y1);
  ds_grid_add(spawn_areas, 2, i, _x2);
  ds_grid_add(spawn_areas, 3, i, _y2);
}

enemy_update_state(ENEMY_STATE.IDLE);
