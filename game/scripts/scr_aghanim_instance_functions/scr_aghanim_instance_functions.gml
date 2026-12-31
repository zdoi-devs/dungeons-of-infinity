// Feather disable GM2064

/// @function aghanim_facing_link_dir()
/// @desc Returns the direction Aghanim should face to look at Link, including the two lower diagonals.
/// @self Id.Instance
/// @return {Real} Direction macro
function aghanim_facing_link_dir() {
  var _dir = point_direction(x, y, obj_link.x, obj_link.y);

  if (_dir >= 45 && _dir < 135)
    return DIR_UP;
  else if ((_dir >= 0 && _dir < 45) || (_dir >= 330 && _dir <= 360))
    return DIR_RIGHT;
  else if (_dir >= 135 && _dir < 210)
    return DIR_LEFT;
  else if (_dir >= 210 && _dir < 235)
    return DIR_BOTTOM_LEFT;
  else if (_dir >= 235 && _dir < 305)
    return DIR_DOWN;
  else if (_dir >= 305 && _dir < 330)
    return DIR_BOTTOM_RIGHT;
}

/// @function aghanim_set_sprite()
/// @desc Picks Aghanim's sprite from the direction he is facing.
/// @self Id.Instance
function aghanim_set_sprite() {
  switch (dir) {
    case DIR_UP:
      sprite_index = spr_boss_aghanim_up;
      break;
    case DIR_DOWN:
      sprite_index = spr_boss_aghanim_down;
      break;
    case DIR_LEFT:
      sprite_index = spr_boss_aghanim_left;
      break;
    case DIR_RIGHT:
      sprite_index = spr_boss_aghanim_right;
      break;
    case DIR_BOTTOM_LEFT:
      sprite_index = spr_boss_aghanim_down_left;
      break;
    case DIR_BOTTOM_RIGHT:
      sprite_index = spr_boss_aghanim_down_right;
      break;
  }
}

/// @function aghanim_update_charge()
/// @desc Moves the charge effect along Aghanim's hands and picks its frame as the attack builds up.
/// @self Id.Instance
function aghanim_update_charge() {
  var _lerp = clamp(charge_pos_index - 0.25, 0, charge_lerp);

  if (charge_pos_index < 0.5) {
    charge_image_index = 2;
  } else if (charge_pos_index < 0.75) {
    charge_image_index = 1;
  } else {
    charge_image_index = 0;
  }

  var _hand_pos_lx = global.aghanim_hand_pos[dir][0];
  var _hand_pos_ly = global.aghanim_hand_pos[dir][1];
  var _hand_pos_rx = global.aghanim_hand_pos[dir][2];
  var _hand_pos_ry = global.aghanim_hand_pos[dir][3];

  with (charge_inst_l) {
    switch (other.dir) {
      case DIR_LEFT:
        depth = other.depth - 5;
        break;

      case DIR_UP:
      case DIR_RIGHT:
        depth = other.depth + 5;
        break;

      case DIR_BOTTOM_RIGHT:
        depth = other.depth - 3;
        break;

      default:
        depth = other.depth - 5;
        break;
    }

    x = other.x + lerp(_hand_pos_lx, _hand_pos_rx, _lerp);
    y = other.y + lerp(_hand_pos_ly, _hand_pos_ry, _lerp);

    image_index = other.charge_image_index;
  }

  with (charge_inst_r) {
    switch (other.dir) {
      case DIR_LEFT:
        depth = other.depth + 5;
        break;

      case DIR_UP:
        depth = other.depth + 5;
        break;

      case DIR_BOTTOM_LEFT:
        depth = other.depth - 3;
        break;

      default:
        depth = other.depth - 5;
        break;
    }

    x = other.x + lerp(_hand_pos_rx, _hand_pos_lx, _lerp);
    y = other.y + lerp(_hand_pos_ry, _hand_pos_ly, _lerp);

    image_index = other.charge_image_index;
  }
}

/// @function aghanim_step_intro()
/// @desc Plays the entrance of Aghanim.
/// @self Id.Instance
/// @return {Bool} True if the caller has to stop here
function aghanim_step_intro() {
  if (intro) {
    PAUSE_CHECK;

    if (intro_msg1) {
      if (!instance_exists(obj_dialogue_box)) {
        with (obj_link) {
          link_update_state(LINK_STATE.IDLE);
        }
        take_items = true;
        alarm[7] = 30;
        intro_msg1 = false;
      }
    }

    if (take_items) {
      if (take_items_show_bag && !take_items_show_shield) {
        take_items_bag_pos_y -= take_items_bag_v;
        take_items_bag_v += take_items_bag_a;
        if (take_items_bag_pos_y < y + 12) {
          take_items_bag_pos_y = y + 12;
          take_items_bag_v = 0;
          take_items_bag_a = 0;
          audio_play_sound(snd_aghanim_charge, 1, false);
          alarm[8] = 100;
          take_items_show_shield = true;
          lighting_update_light_pos(room_index, light_index, x, y + 4);
          lighting_update_light_visible(room_index, light_index, true);
        }
      }
    }

    if (intro_msg2) {
      if (!instance_exists(obj_dialogue_box)) {
        intro = false;

        with (obj_link) {
          link_update_state(LINK_STATE.STANDING);
        }
        lighting_update_light_visible(room_index, light_index_body, false);
      }
    }
    return true;
  }

  return false;
}

/// @function aghanim_step_script()
/// @desc Starts the next action of Aghanim's attack script.
/// @self Id.Instance
function aghanim_step_script() {
  if (script_next) {
    script_next = false;

    var _s = script[script_index];

    script_index = (script_index + 1) mod script_len;

    alarm[0] = -1; // Safety measure

    switch (_s[0]) {
      case AGHANIM_SCRIPT.PAUSE:
        state = ENEMY_STATE.STANDING;
        image_index = 0;

        alarm[0] = _s[1];

        break;

      case AGHANIM_SCRIPT.CHARGE_LR:
        state = ENEMY_STATE.CHARGING;
        image_index = 1;

        charge_image_index = 0;
        charge_pos_index = 0;
        charge_speed = 1 / _s[1];
        charge_lerp = 0.5;

        charge_inst_l = instance_create_layer(x, y, "ObjsHigher_Upper", obj_aghanim_energy_ball);
        charge_inst_r = instance_create_layer(x, y, "ObjsHigher_Upper", obj_aghanim_energy_ball);

        charge_inst_l.destroy_animation = false;
        charge_inst_r.destroy_animation = false;

        audio_play_sound(snd_aghanim_charge_fast, 1, false);

        break;

      case AGHANIM_SCRIPT.CHARGE_L:
        state = ENEMY_STATE.CHARGING;
        image_index = 2;

        charge_image_index = 0;
        charge_pos_index = 0;
        charge_speed = 1 / _s[1];
        charge_lerp = 0;

        charge_inst_l = instance_create_layer(x, y, "ObjsHigher_Upper", obj_aghanim_energy_ball);
        charge_inst_l.destroy_animation = false;

        break;

      case AGHANIM_SCRIPT.CHARGE_R:
        state = ENEMY_STATE.CHARGING;
        image_index = 3;

        charge_image_index = 0;
        charge_pos_index = 0;
        charge_speed = 1 / _s[1];
        charge_lerp = 0;

        charge_inst_r = instance_create_layer(x, y, "ObjsHigher_Upper", obj_aghanim_energy_ball);
        charge_inst_r.destroy_animation = false;

        break;

      case AGHANIM_SCRIPT.SHOOT:
        aghanim_script_shoot(_s);

        break;

      case AGHANIM_SCRIPT.MOVE:
        state = ENEMY_STATE.SLEEP;

        _s[1] = array_shuffle(_s[1]);
        move_pos = (array_length(_s[1]) > 1 && current_pos == _s[1][0] ? _s[1][1] : _s[1][0]);

        break;

      case AGHANIM_SCRIPT.BOMBS:
        state = ENEMY_STATE.SHOOTING;
        dir = DIR_DOWN;
        aghanim_set_sprite();
        image_index = 2;
        bomb_index = 0;
        bomb_pos_index = array_shuffle(bomb_pos_index);
        alarm[2] = 1;
        script_index_bomb_move = script_index + 1; // Store next move script index after getting hit by bomb
        break;

      case AGHANIM_SCRIPT.GRAVITY_BALL:
        state = ENEMY_STATE.SHOOTING;
        gravity_ball = true;
        dir = DIR_UP;
        aghanim_set_sprite();
        image_index = 1;
        gravity_ball_inst = instance_create_layer(x, y - 54, "ObjsHighest", obj_aghanim_gravity_ball);
        alarm[6] = gravity_ball_time;
        instance_destroy(charge_inst_l);
        instance_destroy(charge_inst_r);
        break;
    }
  }
}

/// @function aghanim_script_shoot(_s)
/// @desc Starts the shot chosen by the attack script.
/// @self Id.Instance
/// @param {Array} _s Script step: the action and its settings
function aghanim_script_shoot(_s) {
  state = ENEMY_STATE.SHOOTING;
  image_index = 0;

  var _x, _y;
  if (instance_exists(charge_inst_l)) {
    _x = charge_inst_l.x;
    _y = charge_inst_l.y;
  } else if (instance_exists(charge_inst_r)) {
    _x = charge_inst_r.x;
    _y = charge_inst_r.y;
  } else {
    // Fail safe in case the charge insts don't exist, just shoot from centre of hands

    var _hand_pos_lx = global.aghanim_hand_pos[dir][0];
    var _hand_pos_ly = global.aghanim_hand_pos[dir][1];
    var _hand_pos_rx = global.aghanim_hand_pos[dir][2];
    var _hand_pos_ry = global.aghanim_hand_pos[dir][3];

    _x = x + lerp(_hand_pos_lx, _hand_pos_rx, 0.5);
    _y = y + lerp(_hand_pos_ly, _hand_pos_ry, 0.5);
  }

  instance_destroy(charge_inst_l);
  instance_destroy(charge_inst_r);

  switch (_s[1]) {
    case AGHANIM_WEAPON.ENERGY_BALL:
      shot_inst = instance_create_layer(_x, _y, "ObjsHigher_Upper", obj_aghanim_energy_ball, { floor_level: UPPER });
      shot_inst.image_speed = 0;

      var _angle = point_direction(_x, _y, obj_link.x, obj_link.y - 6);

      shot_inst.vx = lengthdir_x(shoot_speed, _angle);
      shot_inst.vy = lengthdir_y(shoot_speed, _angle);
      shot_inst.alarm[0] = shot_inst.trail_delay;

      audio_play_sound(snd_aghanim_energy_beam, 1, false);

      break;

    case AGHANIM_WEAPON.BLUE_BALLS:
      shot_inst = instance_create_layer(_x, _y, "ObjsHigher_Upper", obj_aghanim_new_blue_ball, { floor_level: UPPER });

      _angle = point_direction(_x, _y, obj_link.x, obj_link.y - 6);

      shot_inst.vx = lengthdir_x(shoot_speed, _angle);
      shot_inst.vy = lengthdir_y(shoot_speed, _angle);

      audio_play_sound(snd_sword_beam, 1, false);

      break;
  }

  script_next = true;
}

/// @function aghanim_step_state()
/// @desc Runs the current state of Aghanim.
/// @self Id.Instance
function aghanim_step_state() {
  switch (state) {
    case ENEMY_STATE.STANDING:
      dir = aghanim_facing_link_dir();
      aghanim_set_sprite();

      break;

    case ENEMY_STATE.CHARGING:
      dir = aghanim_facing_link_dir();
      aghanim_set_sprite();

      aghanim_update_charge();

      charge_pos_index += charge_speed;

      if (charge_pos_index >= 1) {
        script_next = true;
      }

      break;

    case ENEMY_STATE.SHOOTING:
      if (gravity_ball && obj_link.state == LINK_STATE.FALLING) {
        alarm[6] = 1;
      }
      break;

    case ENEMY_STATE.SLEEP:
      blackball_morph -= morph_to_speed;
      if (blackball_morph <= 0) {
        blackball_morph = 0;
        state = ENEMY_STATE.IDLE;

        instance_create_layer(x, y - 16, "ObjsHigher_Upper", obj_aghanim_morph_ball, { move_x: move_pos_x[move_pos mod 3], move_y: move_pos_y[move_pos div 3] });
      }

      break;

    case ENEMY_STATE.WAKE:
      blackball_morph += morph_to_speed;

      dir = aghanim_facing_link_dir();
      aghanim_set_sprite();

      if (blackball_morph >= 255) {
        blackball_morph = 255;
        state = ENEMY_STATE.STANDING;
        current_pos = move_pos;
        script_next = true;
      }

      break;

    case ENEMY_STATE.KILLED:
      if (!instance_exists(obj_dialogue_box) && final_explosions_init) {
        alarm[3] = 1;
        with (obj_link) {
          link_update_state(LINK_STATE.IDLE);
        }
        music_stop();

        final_explosions_init = false;
      }
      knock_back_color_frame = (knock_back_color_frame + 1) mod global.knock_back_color_frames;
      break;

    case ENEMY_STATE.IDLE:
      break;
  }
}
