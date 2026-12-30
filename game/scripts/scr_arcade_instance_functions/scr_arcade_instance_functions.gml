/// @function arcade_slot_key_check_start()
/// @desc Handles the buttons of an idle slot machine: changes the bet, or takes the rupees and starts a
/// game.
/// @self Id.Instance
function arcade_slot_key_check_start() {
  if (input_check_pressed("item")) {
    bet = (bet + 1) mod 5;
    audio_play_sound(snd_poker_blip, 1, false);
  }

  if (input_check_pressed("sword")) {
    if (global.inventory.ItemData[ITEM_CLASS.RUPEE].Amount >= bet + 1) {
      state = ARCADE_STATE.GAME_START_INIT;
    } else {
      audio_play_sound_stopall(snd_error);
    }
  }
}

/// @function arcade_hiscore_check(_game_index)
/// @desc Saves the current score if it beats the high score.
/// @self Id.Instance
/// @param {Enum.ARCADE_GAME} _game_index Arcade game the score belongs to
/// @return {Bool} True if a new high score was saved
function arcade_hiscore_check(_game_index) {
  if (score_points > hiscore) {
    hiscore = score_points;

    var _highscores = arcade_hiscores_load();
    if (_highscores == -1)
      return false;

    _highscores[_game_index] = hiscore;

    var _buffer = encode_data_to_buffer(_highscores);
    xzip_write(USERS_FILE, _buffer, XZIP_FILE_ARCADES);
    buffer_delete(_buffer);
    return true;
  }

  return false;
}

/// @function claw_machine_move()
/// @desc Moves the claw with the controls, and drops it.
/// @self Id.Instance
function claw_machine_move() {
  if (input_check("left")) {
    claw_dir_x = -1;
  } else if (input_check("right")) {
    claw_dir_x = 1;
  } else {
    claw_dir_x = 0;
    audio_stop_sound(snd_claw_machine_motor);
  }

  claw_x += (claw_speed_x * claw_dir_x);

  if (claw_dir_x != 0 && !audio_is_playing(snd_claw_machine_motor)) {
    audio_play_sound(snd_claw_machine_motor, 1, true);
  }

  if (claw_x > 6 && input_check_pressed("sword")) {
    state = CLAW_MACHINE_STATE.DROP;
    claw_img = 1;
    audio_stop_sound(snd_claw_machine_motor);
    audio_play_sound(snd_claw_machine_drop, 1, false);
  }
}

/// @function claw_machine_give_prize()
/// @desc Gives the caught prize to Link and closes the claw machine.
/// @self Id.Instance
function claw_machine_give_prize() {
  audio_stop_sound(mus_claw_machine);
  music_fade(1, 12);

  if (win) {
    var _prize_list = ds_list_create();

    if (item_allowed(ITEM_CLASS.FOOD)) {
      repeat (75) {
        ds_list_add(_prize_list, ITEM_CLASS.FOOD);
      }
    } else {
      repeat (15) {
        ds_list_add(_prize_list, ITEM_CLASS.COUPON);
      }
      repeat (15) {
        ds_list_add(_prize_list, ITEM_CLASS.GEM);
      }
      repeat (15) {
        ds_list_add(_prize_list, ITEM_CLASS.KINSTONE);
      }
      repeat (15) {
        ds_list_add(_prize_list, ITEM_CLASS.MAGIC_LARGE);
      }
      repeat (15) {
        ds_list_add(_prize_list, ITEM_CLASS.ORB);
      }
    }
    repeat (4) {
      ds_list_add(_prize_list, ITEM_CLASS.COUPON);
    }
    repeat (4) {
      ds_list_add(_prize_list, ITEM_CLASS.GEM);
    }
    repeat (4) {
      ds_list_add(_prize_list, ITEM_CLASS.KINSTONE);
    }
    repeat (4) {
      ds_list_add(_prize_list, ITEM_CLASS.MAGIC_LARGE);
    }
    repeat (4) {
      ds_list_add(_prize_list, ITEM_CLASS.ORB);
    }

    if (wish_stone_available)
      ds_list_add(_prize_list, ITEM_CLASS.WISH_STONE);
    if (item_allowed(ITEM_CLASS.HEART_PIECE) && heart_container_available) {
      ds_list_add(_prize_list, ITEM_CLASS.HEART_PIECE);
    }

    ds_list_shuffle(_prize_list);

    var _prize_class = _prize_list[| 0];
    var _prize_index = 0;

    switch (_prize_class) {
      case ITEM_CLASS.FOOD:
        _prize_index = choose(FOOD.CANDY, FOOD.LOLLYPOP);
        break;
      case ITEM_CLASS.COUPON:
        _prize_index = choose(COUPON.BLUE, COUPON.BLUE, COUPON.BLUE, COUPON.BLUE, COUPON.BLUE, COUPON.BLUE, COUPON.BLUE, COUPON.BLUE,
          COUPON.SILVER, COUPON.SILVER, COUPON.SILVER, COUPON.SILVER,
          COUPON.GREEN,
          COUPON.RED,
          COUPON.PINK,
          COUPON.GOLD);
        break;
      case ITEM_CLASS.KINSTONE:
        _prize_index = kinstone_pick_index();
        break;

      case ITEM_CLASS.GEM:
        _prize_index = gem_pick_index();
        break;

      case ITEM_CLASS.ORB:
        _prize_index = ORB.FAIRY;
        break;
    }

    ds_list_destroy(_prize_list);

    if (_prize_class == heart_container_available)
      heart_container_available = false;
    if (_prize_class == wish_stone_available)
      wish_stone_available = false;

    var _prize_inst = instance_create_layer(x, y, "ObjsHigher_Upper", obj_index_from_item_class(_prize_class), { from: ITEM_FROM.TREASURE });
    with (_prize_inst) {
      setup = false;
      Amount = 1;
      item_set_index(_prize_index);
    }

    link_hold_up_item(_prize_inst);
  } else {
    with (obj_link)
      link_update_state(LINK_STATE.STANDING);
    global.paused = false;
  }

  state = CLAW_MACHINE_STATE.RESET;
}
