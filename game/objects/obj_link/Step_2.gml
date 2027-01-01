/// @description obj_link End Step Event

// Only load new dungeon here since the activate_all needs to wait until the Step event is done to process

link_end_step_new_dungeon();

link_end_step_dash_dust();

if (state == LINK_STATE.WARPING && !global.mosaic_do) {
  warp_engage = false;
  link_update_state(LINK_STATE.STANDING);
}

aghanim_taking_items = aghanim_take_items();
if (aghanim_taking_items && cape) {
  instance_destroy(obj_cape);
}

// Lighting

var _door_fade_factor = link_end_step_light_pos();
var _light_room = global.level.Rooms[link_get_light_room_index()];
var _has_lamp = (global.inventory.ItemData[ITEM_CLASS.LAMP].Index != -1);

Lighting = (_light_room.template_name == "Arcade" || (global.level.Index == DUNGEON_LEVEL.START && global.challenge_options[CHALLENGE_OPTION.DARKNESS] < CHALLENGE_OPTION_DARKNESS.ALL_DARK) || _light_room.heat || !_has_lamp);

lamp_on = (_has_lamp && (!Lighting || _light_room.heat) && !house_leaving && !castle_entering);

if ((Lighting && !_light_room.heat) || !_has_lamp) {
  lighting_update_link_light(, 0.0, [0.0, 0.0, 0.0]);
  exit;
}

lamp_flicker_dist += (lamp_flicker_dir * 0.005);

if (lamp_flicker_dir == 1 && lamp_flicker_dist >= lamp_max_flicker_len) {
  lamp_flicker_dist = lamp_max_flicker_len;
  lamp_flicker_dir *= -1;
  lamp_max_flicker_len = random_range(0.01, lamp_flicker_max_len);
} else if (lamp_flicker_dir == -1 && lamp_flicker_dist <= 0) {
  lamp_flicker_dist = 0;
  lamp_flicker_dir *= -1;
}

var _link_lamp_strength = lamp_strength[global.inventory.ItemData[ITEM_CLASS.LAMP].Index + 1] + lamp_flicker_dist;

if (in_door_passage != 0) {
  _link_lamp_strength *= _door_fade_factor;

  if (bounce_back) {
    vx = 0;
    vy = 0;
  }
}

var _min_fade = (in_door_passage != 0 ? 0.0 : 0.4 - (global.inventory.ItemData[ITEM_CLASS.LAMP].Index * 0.075));

_link_lamp_strength = link_end_step_star_light(_link_lamp_strength, _door_fade_factor, _min_fade, _light_room.heat);

if (house_leaving || castle_entering)
  _link_lamp_strength = 0;

lighting_update_link_light(, _link_lamp_strength, [lamp_light_r, lamp_light_g, lamp_light_b]);
