/// @description obj_villager_king Step Event

if (sleep_done)
  exit;

if (db_init_child) {
  db_init_child = false;

  db_init_done = true;

  exit;
}

// Disable the tombstone sign while king is visible.
// Has to be done each frame since if Link exits and comes back, the sign will reactivate after room transition
if (revealed) {
  sign_inst = collision_rectangle(bbox_left, bbox_top, bbox_right, bbox_bottom + 32, obj_sign, false, true);
  if (sign_inst != noone)
    sign_inst.active = false;
}

if (sleep) {
  alpha -= 0.005;
  if (alpha <= 0) {
    sign_inst = collision_rectangle(bbox_left, bbox_top, bbox_right, bbox_bottom + 32, obj_sign, false, true);
    if (sign_inst != noone)
      sign_inst.active = true;
    sleep_done = true;
    lighting_update_light_visible(room_index, light_index, false);
    exit;
  }

  var _light_rgb = alpha * 0.8;
  lighting_update_light_rgb(room_index, light_index, [_light_rgb, _light_rgb, _light_rgb]);

  exit;
}
if (!awake_init && !revealed) {
  if (instance_exists(obj_medallion)) {
    awake_init = true;
  }
}

if (awake_init) {
  if (!instance_exists(obj_medallion)) {
    if (collide_tile_block(global.tmid_water_lower, obj_link.x, obj_link.y, 44, VILLAGE_TILES_Y + 13, 2, 2) ||
      collide_tile_block(global.tmid_water_lower, obj_link.x - 8, obj_link.y, 44, VILLAGE_TILES_Y + 13, 2, 2) ||
      collide_tile_block(global.tmid_water_lower, obj_link.x - 8, obj_link.y + 8, 44, VILLAGE_TILES_Y + 13, 2, 2) ||
      collide_tile_block(global.tmid_water_lower, obj_link.x, obj_link.y + 8, 44, VILLAGE_TILES_Y + 13, 2, 2) ||
      collide_tile_block(global.tmid_water_lower, obj_link.x + 8, obj_link.y + 8, 44, VILLAGE_TILES_Y + 13, 2, 2) ||
      collide_tile_block(global.tmid_water_lower, obj_link.x + 8, obj_link.y, 44, VILLAGE_TILES_Y + 13, 2, 2) ||
      collide_tile_block(global.tmid_water_lower, obj_link.x + 8, obj_link.y - 8, 44, VILLAGE_TILES_Y + 13, 2, 2) ||
      collide_tile_block(global.tmid_water_lower, obj_link.x, obj_link.y - 8, 44, VILLAGE_TILES_Y + 13, 2, 2) ||
      collide_tile_block(global.tmid_water_lower, obj_link.x - 8, obj_link.y - 8, 44, VILLAGE_TILES_Y + 13, 2, 2)) {
      reveal = true;
      audio_play_sound(snd_warp, 1, false);
      global.paused = true;
      with (obj_link) {
        link_update_state(LINK_STATE.IDLE);
        facing = DIR_UP;
        sprite_index = global.link_spr_stand_up;
      }
    }
    awake_init = false;
  }
}

if (reveal) {
  alpha += 0.0075;
  if (alpha >= 0.55) {
    alpha = 0.55;
    reveal = false;
    revealed = true;
    alarm[2] = 45;
  }
  var _light_rgb = alpha * 0.8;
  lighting_update_light_rgb(room_index, light_index, [_light_rgb, _light_rgb, _light_rgb]);
}

if (!revealed)
  exit;

hover_frame = (hover_frame + 4) mod 360;
hover_y = dsin(hover_frame) * 3;

if (db_init_grand_child) {
  db_init_grand_child = false;

  db_started_grand_child = true;

  if (response_index == 0 && inventory_item_exists(ITEM_CLASS.MEDALLION) == -1) {
    response_index = 4;
  }

  exit;
}

if (db_started_grand_child) {
  if (!instance_exists(global.db_inst)) {
    db_started_grand_child = false;

    switch (response_index) {
      case -1:
        npc_set_response(0);
        break;

      case 0:
        if (global.db_exit_code == 1) {
          npc_set_response(2);
        } else {
          npc_set_response(3);
        }
        break;

      case 2:
        global.paused = true;
        with (obj_link) {
          var _inst = instance_create_layer(x, y, "ObjsHigher_Upper", obj_index_from_item_class(other.item_holding));
          link_hold_up_item(_inst);
        }
        inventory_delete_item_class(ITEM_CLASS.MEDALLION);
        sleep = true;
        dialogue_ignore = true;
        break;

      case 3:
        response_index = 0;
        break;

      case 4:
        response_index = 0;
        break;
    }
  }
}
