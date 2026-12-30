/// @description obj_link_death Step Event

if (start_fade) {
  fade_to_black_alpha += 0.035;

  if (fade_to_black_alpha >= 1) {
    fade_to_black_alpha = 0;
    start_fade = false;
    show_red = true;
    alarm[1] = 1;
    audio_play_sound(snd_link_dying, 1, false);
  }
}

if (falling) {
  if (obj_link.image_index >= 1.75) {
    obj_link.image_index = 2;
    obj_link.image_speed = 0;
    falling = false;
    alarm[2] = 60;
  }
}

if (fade_to_game_over) {
  fade_to_black_alpha += 0.035;

  if (fade_to_black_alpha >= 1) {
    fade_to_black_alpha = 1;
    fade_to_game_over = false;
    show_red = false;

    if (inventory_item_exists(ITEM_CLASS.PENDANT, PENDANT.REVIVAL) && !curse_check(CURSE_EFFECTS.PENDANTS_NO_WORK)) {
      alarm[5] = 40;
    } else {
      game_over = true;
      game_over_seq = layer_sequence_create("System", obj_camera.X, obj_camera.Y, seq_game_over);
      layer_sequence_play(game_over_seq);
      alarm[11] = 98;
      global.stats_to_add[STAT.DEATHS]++;
    }
  }
}

if (game_over) {
  if (layer_sequence_is_finished(game_over_seq)) {
    layer_sequence_pause(game_over_seq);
    game_over = false;
    show_menu = true;
    alarm[3] = 8;
    audio_play_sound(mus_fairy_main, 1, true, 0.5);
  }
}

if (show_menu && !quit) {
  if (input_check_pressed("down")) {
    selector_index = (selector_index + 1) mod 3;
    audio_play_sound(snd_text, 1, false);
  }
  if (input_check_pressed("up")) {
    selector_index--;
    if (selector_index < 0)
      selector_index = 2;
    audio_play_sound(snd_text, 1, false);
  }

  if (input_check_pressed("menu_input") && alarm[4] == -1) {
    audio_stop_all();
    audio_play_sound(snd_text_done, 1, false);
    alarm[3] = -1;
    alarm[4] = 45;
    quit = true;
  }
}

if (pendant_ani && pendant_ani_v != 0) {
  pendant_ani_y += pendant_ani_v;
  if (pendant_ani_y <= pendant_ani_y_end) {
    pendant_ani_y = pendant_ani_y_end;
    pendant_ani_v = 0;
    alarm[6] = 60;
  }
}

if (revive_link) {
  obj_link.star_color_index = (obj_link.star_color_index + 1) mod array_length(obj_link.star_colors);
  obj_link.star_light_index = (obj_link.star_light_index + 0.5) mod array_length(obj_link.star_light_colors);
}

if (fade_to_white) {
  fade_to_white_alpha += 0.008;

  if (fade_to_white_alpha >= 1) {
    fade_to_white_alpha = 1;
    fade_to_white = false;
    with (obj_link) {
      link_update_state(LINK_STATE.IDLE);
      invincible = true;
      LINK_HEALTH = global.inventory.ItemData[ITEM_CLASS.HEART_PIECE].Amount;
    }
    fade_to_game = true;
  }
}

if (fade_to_game) {
  fade_to_white_alpha -= 0.008;

  if (fade_to_white_alpha <= 0) {
    fade_to_white_alpha = 0;
    with (obj_link) {
      link_update_state(LINK_STATE.STANDING);
      link_enable_flashing();
      obj_link.image_speed = 1;
    }
    music_play(last_song_index, 10);
    if (instance_exists(obj_intro)) {
      global.rain_sound = audio_play_sound(snd_rain, 1, true, 0.3);
    }
    global.paused = false;
    instance_destroy(self);
  }
}
