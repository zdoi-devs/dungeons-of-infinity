/// @description obj_game Begin Step Event

alt_tab_check();

if (input_check_pressed("hud")) {
  global.users[global.user_index].Prefs[PREF.HUD] = !global.users[global.user_index].Prefs[PREF.HUD];
  user_save();
}

var _normal_link_state = !global.arcade_vp_show && (obj_link.state == LINK_STATE.STANDING || obj_link.state == LINK_STATE.WALKING || obj_link.state == LINK_STATE.INVENTORY) && !global.link_dead && obj_link.state != LINK_STATE.DEAD && !global.disable_menus;

if (_normal_link_state) {
  if (input_check_pressed("inventory") && !input_check("action")) {
    if (!instance_exists(obj_dialogue_box) && global.db_inst == noone) {
      if (!instance_exists(obj_map) && !instance_exists(obj_menu_game) && obj_camera.room_transition == DIR_NONE) {
        if (instance_exists(obj_inventory)) {
          if (global.inventory.Bags[INVENTORY_BAG.MAIN].Status == INVENTORY_BAG_STATUS.OPEN) {
            global.inventory.Bags[INVENTORY_BAG.MAIN].Status = INVENTORY_BAG_STATUS.CLOSING;
            if (!audio_is_playing(snd_throw))
              audio_play_sound(snd_throw, 1, false);
          }
        } else {
          global.inventory_inst = instance_create_layer(0, 0, layer, obj_inventory);
          with (obj_link)
            link_update_state(LINK_STATE.INVENTORY);
        }
      }
    }
  }

  if (input_check_pressed("map")) {
    if (!instance_exists(obj_dialogue_box) && global.db_inst == noone) {
      if (!instance_exists(obj_inventory) && !instance_exists(obj_menu_game) && obj_camera.room_transition == DIR_NONE) {
        if (instance_exists(obj_map)) {
          if (!global.map_inst.open) {
            global.map_inst.close = true;
            audio_play_sound(snd_throw, 1, false);
          }
        } else {
          global.map_inst = instance_create_layer(0, 0, layer, obj_map);
          with (obj_link)
            link_update_state(LINK_STATE.INVENTORY);
        }
      }
    }
  }
}

if (_normal_link_state) {
  if (input_check_pressed("menu_access") || global.alt_tab) {
    if (!instance_exists(obj_dialogue_box) && !instance_exists(obj_inventory) && !instance_exists(obj_map) && obj_camera.room_transition == DIR_NONE) {
      if (!instance_exists(obj_menu_game)) {
        global.menu_inst = instance_create_layer(0, 0, layer, obj_menu_game);
        with (obj_link)
          link_update_state(LINK_STATE.INVENTORY);
      }
    }
  }
}

debug_check_keys();
