/// @description obj_hud End Step Event

health_check_sound();

if (health_low_pulse_dir != 0) {
  health_low_pulse += (health_low_pulse_dir * 0.075);

  if (health_low_pulse >= 1) {
    health_low_pulse = 1;
    health_low_pulse_dir = -1;
  }

  if (health_low_pulse <= 0) {
    health_low_pulse = 0;
    health_low_pulse_dir = 0;
  }

  var _gb = (1 - health_low_pulse) * 255;
  health_low_pulse_color = make_color_rgb(255, _gb, _gb);
}

// If pendant of secrets, alert if a secret door is in the Room
// This variable gets set at the end of camera room transition and after adding item to inventory
if (check_pendent_secret) {
  if (!instance_exists(obj_dialogue_box)) {
    if (pendant_check(PENDANT.SECRETS)) {
      if (global.level.Rooms[global.current_room_index].secret == -1) { // Make sure we're not in a secret Room
        with (obj_door) {
          if (room_index == global.current_room_index && (Status == DOOR_STATUS.SECRET_CLOSED || secret_type == SECRET_DOOR.ILLUSION)) {
            var _inst = instance_create_layer(obj_camera.X + 100, obj_camera.Y + 64, "System", obj_pendant_alert);
            _inst.image_index = PENDANT.SECRETS;
            break;
          }
        }
      }
    }

    check_pendent_secret = false;
  }
}

if (add_health > 0) {
  if (alarm[1] <= 0) {
    if (add_health_sound_counter == 0)
      audio_play_sound(snd_health_refill, 1, false);
    add_health_sound_counter = (add_health_sound_counter + 1) mod 4;

    add_health -= 0.25;

    if (add_health <= 0) {
      add_health = 0;
      add_health_sound_counter = 0;
    } else {
      alarm[1] = 2;
    }
  }
}

if (add_magic > 0) {
  if (global.inventory.ItemData[ITEM_CLASS.MAGIC].Amount - add_magic == MAGIC_AMOUNT_MAX) {
    add_magic = 0;
    add_magic_sound_counter = 0;
  } else {
    if (alarm[2] <= 0) {
      if (add_magic_sound_counter == 0) {
        audio_stop_sound(snd_magic_meter);
        audio_play_sound(snd_magic_meter, 1, false);
      }
      add_magic_sound_counter = (add_magic_sound_counter + 1) mod 4;

      add_magic -= 1;

      if (add_magic == 0)
        add_magic_sound_counter = 0;
      else
        alarm[2] = 2;
    }
  }
}

if (add_rupees != 0) {
  var _sign = sign(add_rupees);
  var _abs_value = abs(add_rupees);
  var _increment = _sign * (_abs_value >= 500 ? 20 : (_abs_value >= 100 ? 5 : 1));

  add_rupees -= _increment;

  if (!audio_is_playing(snd_rupee_get_register)) {
    audio_play_sound(snd_rupee_get_register, 1, false);
  } else {
    add_rupees_count++;
    if (add_rupees_count >= 10) {
      audio_play_sound(snd_rupee_get_register, 1, false);
      add_rupees_count = 0;
    }
  }

  var _inv_rupees = global.inventory.ItemData[ITEM_CLASS.RUPEE];

  _inv_rupees.Amount = max(_inv_rupees.Amount + _increment, 0);

  if (_inv_rupees.Amount == 0) {
    obj_hud.add_rupees = 0;
    obj_hud.add_rupees_count = 0;
  }

  if (CHALLENGE_MAX_RUPEES != -1 && _inv_rupees.Amount >= CHALLENGE_MAX_RUPEES) {
    _inv_rupees.Amount = CHALLENGE_MAX_RUPEES;
    obj_hud.add_rupees = 0;
    obj_hud.add_rupees_count = 0;
  }
}

if (show_level_name) {
  show_level_name_alpha += (0.05 * show_level_name_fade_dir);
  if (show_level_name_fade_dir == 1 && show_level_name_alpha >= 1) {
    show_level_name_alpha = 1;
    if (!show_level_name_pause) {
      alarm[0] = 120;
      show_level_name_pause = true;
    }
  }
  if (show_level_name_fade_dir == -1 && show_level_name_alpha <= 0) {
    show_level_name_alpha = -3;
    show_level_name_fade_dir = 1;
    show_level_name = false;
  }
}

magic_w = global.inventory.ItemData[ITEM_CLASS.MAGIC].Amount - add_magic;

rupees_str = score_text(global.inventory.ItemData[ITEM_CLASS.RUPEE].Amount, 4);

attack_color = obj_link.attack_points == 8 ? #F8C800 : c_white;
defense_color = obj_link.defense_points == 8 ? #F8C800 : c_white;
arrows_color = global.inventory.ItemData[ITEM_CLASS.ARROWS].Amount[0] == inventory_max_amount(ITEM_CLASS.ARROWS) ? #C00000 : c_white;
bombs_color = global.inventory.ItemData[ITEM_CLASS.BOMBS].Amount[0] == inventory_max_amount(ITEM_CLASS.BOMBS) ? #C00000 : c_white;

global.map_hidden = curse_check(CURSE_EFFECTS.MAP_NOT_VISIBLE) || global.challenges[CHALLENGES.NO_MAP];

map_owned = global.inventory.ItemData[ITEM_CLASS.MAP].Owns[0] || obj_link.standing_on_map;
compass_owned = global.inventory.ItemData[ITEM_CLASS.COMPASS].Owns[0] || obj_link.standing_on_compass;
direction_pendant = map_direction_pendant_active();

draw_map = map_owned || direction_pendant;
draw_compass = compass_owned || direction_pendant;

var _add = variable_instance_exists(id, "add_health") ? add_health : 0;
if (global.speedrun) {
  var _h = hash_with_values(global.file_hash, [max(LINK_HEALTH - _add, 0), global.inventory.ItemData[ITEM_CLASS.HEART_PIECE].Amount]);
  fill_pixel_buffer(pix_buf, _h, pixel_count);

  if (!surface_exists(pix_surf))
    pix_surf = surface_create(1, pixel_count); // Surfaces can be lost
  buffer_set_surface(pix_buf, pix_surf, 0);
}
