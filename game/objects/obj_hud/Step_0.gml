/// @description obj_hud Step Event

link_map_x = map_x + (round(obj_link.x / 16) * 2);
link_map_y = round((obj_link.y - 4) / 16) * 2;

dungeon_link_y = dungeon_y + 11 + (global.dungeon_depth * 9);

if (obj_link.item1_index != -1 && keyboard_check_pressed(vk_pageup)) {
  obj_link.item1_index = (obj_link.item1_index + 1) mod obj_link.inventory_size;
}
if (obj_link.item2_index != -1 && keyboard_check_pressed(vk_pagedown)) {
  obj_link.item2_index = (obj_link.item2_index + 1) mod obj_link.inventory_size;
}

if (add_health > 0 && !instance_exists(o_hud_heart_animation)) {
  if (obj_link.health_points == obj_link.health_max) {
    add_health = 0;
  } else {
    var _full_hearts = floor(obj_link.health_points);

    var _heart_ani_x = hearts_x[0] + ((_full_hearts mod 8) * 8);
    var _heart_ani_y = hearts_y[0] + ((_full_hearts div 8) * 8);
    instance_create_depth(_heart_ani_x, _heart_ani_y, depth - 1, o_hud_heart_animation);
    add_health--;
  }
}

if (add_rupees != 0) {
  var _sign = sign(add_rupees);
  var _abs_value = abs(add_rupees);
  var _increment = _sign * (_abs_value >= 500 ? 20 : (_abs_value >= 100 ? 5 : 1));
  rupees_add(_increment);

  if (obj_link.rupees >= obj_link.rupees_max) {
    obj_link.rupees = obj_link.rupees_max;
    add_rupees = 0;
    add_rupees_count = 0;
    exit;
  }

  if (obj_link.rupees <= 0) {
    obj_link.rupees = 0;
    add_rupees = 0;
    add_rupees_count = 0;
    exit;
  }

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
}

if (add_magic > 0) {
  magic_add(0.5);
  if (obj_link.magic == obj_link.magic_max) {
    add_magic = 0;
    exit;
  }

  add_magic -= 0.5;

  if (add_magic mod 4 == 0) {
    audio_stop_sound(snd_magic_meter);
    audio_play_sound(snd_magic_meter, 1, false);
  }
}

magic_h = ceil((obj_link.magic / obj_link.magic_max) * 38);
magic_y = mmy + 5 + (38 - magic_h);
