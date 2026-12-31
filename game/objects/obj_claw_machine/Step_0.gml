/// @description obj_claw_machine Step Event

switch (state) {
  case CLAW_MACHINE_STATE.RESET:
    claw_img = 0;
    drop_item = false;
    drop_item_y = 0;
    drop_item_speed = 0.25;

    win = chance_roll(win_rate);

    break;

  case CLAW_MACHINE_STATE.MOVE_CLAW:
    claw_machine_move();
    break;

  case CLAW_MACHINE_STATE.DROP:
    claw_y += claw_speed_y;

    if (claw_y > 4) {
      state = CLAW_MACHINE_STATE.GRAB;
      alarm[0] = 45;
      audio_play_sound(snd_claw_machine_land, 1, false);
    }

    break;

  case CLAW_MACHINE_STATE.RAISE_CLAW:
    claw_x -= claw_speed_x;
    claw_y -= claw_speed_y;
    if (claw_x <= 0 && claw_y <= 0) {
      audio_stop_sound(snd_claw_machine_raise);
      state = CLAW_MACHINE_STATE.DROP_PRIZE;

      if (win) {
        audio_play_sound(snd_claw_machine_got_item, 1, false);
        alarm[2] = 60;
      } else {
        audio_play_sound(snd_claw_machine_lose, 1, false);
        alarm[3] = 100;
      }
    }
    break;

  case CLAW_MACHINE_STATE.DROP_PRIZE:
    if (drop_item) {
      drop_item_y += drop_item_speed;
      drop_item_speed += 0.02;
      if (drop_item_y >= 12) {
        state = CLAW_MACHINE_STATE.CLAIM_PRIZE;
        alarm[3] = 45;
      }
    }
    break;

  case CLAW_MACHINE_STATE.GAME_OVER:
    claw_machine_give_prize();
    break;
}

claw_x = clamp(claw_x, 0, 11);
claw_y = clamp(claw_y, 0, 4);

if (db_init) {
  global.db_inst = instance_create_layer(0, 0, "System", obj_dialogue_box);

  global.db_inst.script = db_script;

  db_init = false;
  db_started = true;
}

if (db_started) {
  if (!instance_exists(global.db_inst)) {
    if (global.db_exit_code == 1) {
      music_fade(0.25, 12);
      with (obj_link)
        link_update_state(LINK_STATE.IDLE);
      global.paused = true;

      audio_play_sound(mus_claw_machine, 1, true);

      state = CLAW_MACHINE_STATE.MOVE_CLAW;

      rupees_add(-CLAW_MACHINE_COST);
    }
    db_started = false;
  }
}
