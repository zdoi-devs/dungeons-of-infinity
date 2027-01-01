/// @description obj_hookshot Step Event

sound_paused = obj_pause_sound(sound_inst, sound_paused);

PAUSE_OBJ;

sound_update_pan(sound_inst);

x += vx;
obj_set_y(y_base + vy);

var _set_returning = false;

dist_from_link = distance_to_object(obj_link);

// While it pulls Link, the chain gets shorter like when it returns
fly_frames += (returning || is_pulling ? -1 : 1);

var _link_arrived = false;

if (is_pulling) {
  _link_arrived = hookshot_pull_link();
} else if (!returning && can_pull && hookshot_find_target() && (hookshot_start_pull() || !wall_collided)) {
  _set_returning = !is_pulling; // Link is too close to be pulled
} else if (!returning) {
  event_inherited();
  if (wall_collided) {
    // Once obj is done colliding with wall after delay. See alarm0 in obj_projectile
    // Feather disable once GM2064
    instance_create_layer(x, y_base, "ObjsHigher_" + get_floor_level_string(obj_link.floor_level), obj_wall_hit, { play_sound: true });
    _set_returning = true;
  } else if (is_alttp ? fly_frames >= HOOKSHOT_FLY_TIME : dist_from_link >= dist_max) {
    _set_returning = true;
  }

  var _inst = check_projectile_collision(floor_level);

  if (_inst != noone) {
    if (_inst.object_index == obj_bush) {
      going_through_bushes = true;
    }
  }

  if (_inst != noone && !going_through_bushes) {
    _set_returning = true;
  } else {
    captured_item = instance_place(x, y_base, obj_item);

    var _ignore_capture = false;

    if (captured_item != noone) {
      with (captured_item) {
        // If Link is touching item because inv full, ignore it so hookshot can go past it to grab other items, otherwise hookshot keeps trying to get the item
        if (instance_place(x, y, obj_link)) {
          _ignore_capture = true;
        }
      }

      if (captured_item.shop_item || captured_item.object_index == obj_item_treasure || going_through_bushes)
        _ignore_capture = true;

      if (_ignore_capture) {
        captured_item = noone;
      } else {
        captured_item_center_x = captured_item.sprite_width / 2;
        captured_item_center_y = captured_item.sprite_height / 2;
        captured_item.layer = layer_get_id("ObjsHigher_" + get_floor_level_string(obj_link.floor_level));
        captured_item.spawning = false;
        captured_item.show_shadow = false;
        captured_item.spawn_animation = false;
        _set_returning = true;
      }
    }
  }
}

if (!returning && _set_returning) {
  vx *= -1;
  vy *= -1;
  returning = true;
}

if (captured_item != noone && instance_exists(captured_item)) {
  switch (obj_link.facing) {
    case DIR_UP:
      captured_item.x = x;
      captured_item.y = y_base - 6 + captured_item_center_y;
      break;
    case DIR_DOWN:
      captured_item.x = x;
      captured_item.y = y_base + 6 + captured_item_center_y;
      break;
    case DIR_LEFT:
      captured_item.x = x - 2 - captured_item_center_x;
      captured_item.y = y_base - 2 + captured_item_center_y;
      break;
    case DIR_RIGHT:
      captured_item.x = x + 2 + captured_item_center_x;
      captured_item.y = y_base - 2 + captured_item_center_y;
      break;
  }
}

if (_link_arrived || (returning && (is_alttp ? fly_frames < 0 : dist_from_link <= 0))) {
  with (obj_link)
    link_update_state(LINK_STATE.STANDING);
  instance_destroy(id);
  exit;
}

if (!ds_exists(chain_x_list, ds_type_list) || !ds_exists(chain_y_list, ds_type_list))
  exit;

if (is_alttp) {
  hookshot_update_chain_alttp();
  exit;
}

chain_ani_counter--;
if (chain_ani_counter <= 0) {
  chain_ani_frame = chain_ani_frame ^^ 1;
  chain_ani_counter = 3;
}
// Precalculate chain segments
chains = min(round(dist_from_link / 7), 8);
ds_list_clear(chain_x_list);
ds_list_clear(chain_y_list);
for (var _chain_index = 1; _chain_index <= chains; _chain_index++) {
  switch (obj_link.facing) {
    case DIR_LEFT:
    case DIR_RIGHT:
      ds_list_add(chain_x_list, start_point_x + ((x - b_box_edge) * (_chain_index / (chains + 1))));
      ds_list_add(chain_y_list, start_point_y);
      break;
    case DIR_UP:
    case DIR_DOWN:
      ds_list_add(chain_x_list, start_point_x);
      ds_list_add(chain_y_list, start_point_y + ((y_base - b_box_edge) * (_chain_index / (chains + 1))));
      break;
  }
}
