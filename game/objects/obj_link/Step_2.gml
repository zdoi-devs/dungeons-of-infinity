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

Lighting = (global.level.Rooms[global.current_room_index].template_name == "Arcade" || (global.level.Index == DUNGEON_LEVEL.START && global.challenge_options[CHALLENGE_OPTION.DARKNESS] < CHALLENGE_OPTION_DARKNESS.ALL_DARK) || global.level.Rooms[global.current_room_index].heat || global.inventory.ItemData[ITEM_CLASS.LAMP].Index == -1);

if ((Lighting && !global.level.Rooms[global.current_room_index].heat) || global.inventory.ItemData[ITEM_CLASS.LAMP].Index == -1) {
  lighting_update_link_light(, 0.0, [0.0, 0.0, 0.0]);
  exit;
}

lighting_update_link_light([x, y - 6]);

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

var _door_fade_factor = 1;

var _fade_factor1, _fade_factor2;
if (in_door_passage != 0) {
  var _fade_speed = 28; // Higher = slower

  switch (passage_orientation) {
    case TOP_BOTTOM:
      _fade_factor1 = clamp(1 - ((door_passage[3] - y + 15) / _fade_speed), 0, 1);
      _fade_factor2 = clamp(1 - ((y - door_passage[1] - 5) / _fade_speed), 0, 1);
      break;

    case LEFT_RIGHT:
      _fade_factor1 = clamp(1 - ((door_passage[2] + 7 - x) / _fade_speed), 0, 1);
      _fade_factor2 = clamp(1 - ((x - door_passage[0] + 7) / _fade_speed), 0, 1);

      break;
  }

  _door_fade_factor = (_fade_factor1 + _fade_factor2);

  // Keep Link's light at the edges of the Door Mask so it shrinks and expands at the entrances without moving with Link as he moves through the passage

  link_end_step_door_light();

  _link_lamp_strength *= _door_fade_factor;

  if (bounce_back) {
    vx = 0;
    vy = 0;
  }
}

var _min_fade = (in_door_passage != 0 || global.inventory.ItemData[ITEM_CLASS.LAMP].Index == -1 ? 0.0 : 0.4 - (global.inventory.ItemData[ITEM_CLASS.LAMP].Index * 0.075));

_link_lamp_strength = link_end_step_star_light(_link_lamp_strength, _door_fade_factor, _min_fade);

if (house_leaving || castle_entering)
  _link_lamp_strength = 0;

lighting_update_link_light(, _link_lamp_strength, [lamp_light_r, lamp_light_g, lamp_light_b]);
