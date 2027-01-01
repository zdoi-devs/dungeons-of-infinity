/// @description obj_link Step Event

if (link_step_lighting_freeze())
  exit;

// States that exit right away

var _exit = false;

_exit = link_step_locked_states(_exit);

if (_exit || state == LINK_STATE.AUTO_MOVE || obj_camera.room_transition != DIR_NONE) {
  if (alarm[3] >= 0)
    alarm[3]++; // Pause the curse health drain timer for any exit state
}

if (_exit) {
  exit;
}

if (state != LINK_STATE.HIT && !bounce_back) {
  vx = 0;
  vy = 0;
}

// Check for keys and update v's only if in these states
link_step_input();

if (state == LINK_STATE.STANDING) {
  if (action[ACTION_KEY.UP] || action[ACTION_KEY.DOWN] || action[ACTION_KEY.LEFT] || action[ACTION_KEY.RIGHT])
    link_update_state(LINK_STATE.WALKING);
} else if (state == LINK_STATE.WALKING) {
  if (!action[ACTION_KEY.UP] && !action[ACTION_KEY.DOWN] && !action[ACTION_KEY.LEFT] && !action[ACTION_KEY.RIGHT])
    link_update_state(LINK_STATE.STANDING);
}

if (castle_entering && obj_link.state != LINK_STATE.AUTO_MOVE && global.db_inst == noone) {
  link_set_auto_move(0, -1, 0.4);
  music_fade(0, SONG_FADE_LEN_HOUSE, SONG_INDEX.CASTLE);
  obj_render.fade_out();
  obj_intro.alarm[1] = -1; // Turn off lightning, it looks glitchy as screen is fading
  obj_intro.alarm[2] = -1;
  global.global_lighting = true;
}

if (link_step_sword_charge())
  exit;

// Update states
var _img_index;
switch (state) {
  case LINK_STATE.WALKING:
    link_check_facing();

    link_update_sprites();

    if (link_check_doors() == 1)
      exit; // Descending if returns 1, so exit;

    link_check_room_transition();

    if (in_water && !sound_is_playing(SND_WATER_WALK))
      sound_play(SND_WATER_WALK);

    break;

  case LINK_STATE.STAR:
    if (link_check_doors() == 1)
      exit; // Descending if returns 1, so exit;
    link_check_room_transition();
    if (in_water && !sound_is_playing(SND_WATER_WALK))
      sound_play(SND_WATER_WALK);
    break;

  case LINK_STATE.DASH:
    link_step_dash();
    if (state != LINK_STATE.DASH)
      break;

    if (link_check_doors() == 1)
      exit; // Descending if returns 1, so exit;

    link_check_room_transition();
    if (obj_camera.room_transition != DIR_NONE) {
      dash_resume = true;
      dash_dust = noone;
    }

    if (in_water && dash_charge < 0 && !sound_is_playing(SND_WATER_WALK))
      sound_play(SND_WATER_WALK);
    break;

  case LINK_STATE.DASH_BONK:
    link_step_dash_bonk();
    break;

  case LINK_STATE.HIT:
    if (blast_frames > 0 && link_step_blast())
      exit; // Falling into a hole
    break;

  case LINK_STATE.AUTO_MOVE:
    // While the screen fades, he walks in place
    if (lighting_is_fading()) {
      vx = 0;
      vy = 0;
    } else {
      link_step_auto_move();
    }
    break;

  case LINK_STATE.PUSHING:
    if (!pushing_wall)
      link_update_state(LINK_STATE.STANDING);
    break;

  case LINK_STATE.PICK_UP:
    if (item_holding == noone || !instance_exists(item_holding)) {
      link_update_state(LINK_STATE.STANDING);
      item_holding = noone;
      break;
    }

    _img_index = floor(image_index);

    link_pickup_obj_pos(_img_index);

    if (_img_index >= image_number - 1) {
      link_update_state(LINK_STATE.STANDING);
      item_holding.mask_index = spr_empty_mask;
    }
    break;

  case LINK_STATE.PUT_DOWN:
    link_step_put_down();
    break;

  case LINK_STATE.THROWING:
    if (image_index >= image_number - 1)
      link_update_state(LINK_STATE.STANDING);
    break;
}

var _door_inst = instance_place(x, y, obj_door);
in_door = _door_inst != noone;
in_door_full = false;
in_door_facing = false;
in_door_block_item = false;
in_door_aligned = true;
in_door_house = (instance_place(x, y, obj_house_door) != noone || instance_place(x, y, obj_castle_wall_door) != noone);

if (in_door) {
  in_door_full = (rectangle_in_rectangle(bbox_left, bbox_top, bbox_right, bbox_bottom, _door_inst.bbox_left, _door_inst.bbox_top, _door_inst.bbox_right, _door_inst.bbox_bottom) == 1 || in_door_passage);
  in_door_facing = (facing == door_location_to_dir(_door_inst.Location));
  _door_inst.wall_inst.block_items = in_door_facing;
  in_door_block_item = _door_inst.wall_inst.block_link_carry || in_door_house;
  if (in_door_full) {
    in_door_aligned = (in_door_facing || facing == door_location_to_opposite_dir(_door_inst.Location));
  }
}

layer = (floor_level == UPPER ? global.layer_id_objs_upper : global.layer_id_objs_lower);

in_water = on_water_tile(floor_level == UPPER ? global.tmid_water_upper : global.tmid_water_lower, x, y);

standing_on_map = false;
standing_on_compass = false;

var _gravity_ball = false;

if (state != LINK_STATE.HIT && state != LINK_STATE.DASH_BONK && global.level.Index != DUNGEON_LEVEL.START) {
  if (link_check_holes())
    exit;

  if (global.level.Index == DUNGEON_LEVEL.AGHANIM2) {
    _gravity_ball = link_check_gravity_ball();
  }

  link_check_enemies();

  link_check_moving_floor();

  link_check_spikes();
}

if (bounce_back && in_door) {
  vx = 0;
  vy = 0;
}

// Walls

pushing_wall = false;
pushing_dir_x = 0;
pushing_dir_y = 0;

var _checkwalls = (vx != 0);
if (DEBUG) {
  if (global.clip)
    _checkwalls = false;
}
link_step_walls_x(_checkwalls);
x += vx;

_checkwalls = (vy != 0);
if (DEBUG) {
  if (global.clip)
    _checkwalls = false;
}
link_step_walls_y(_checkwalls);
y += vy;

if (state == LINK_STATE.DASH)
  link_step_dash_walls();
link_step_wall_poke();

x = clamp(x, 0, DUNGEON_W - 1);
y = clamp(y, 0, DUNGEON_W - 1);

room_index = dungeon_get_room_index(x, y);

link_step_moon_pearl();

if (state == LINK_STATE.HIT || state == LINK_STATE.DASH_BONK || bounce_back)
  exit;

if (pushing_wall && wall_poke_frame == -1) {
  if (state != LINK_STATE.PUSHING && alarm[1] == -1 && move_assist_dir == DIR_NONE && !_gravity_ball)
    alarm[1] = 24;
} else {
  alarm[1] = -1;
}

link_check_move_assist();

link_check_stairs();

link_check_items();

link_check_special_items();

link_update_carry_item();
