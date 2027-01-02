/// @description obj_sword End Step Event

// Link's dash stops while a menu is open, and so does his sword
if (global.paused && obj_link.state == LINK_STATE.DASH)
  exit;

// Feather disable GM2064
floor_level = obj_link.floor_level;
layer = (floor_level == LOWER ? global.layer_id_objs_lower : global.layer_id_objs_upper);
depth_behind_link = obj_link.depth + 5;
depth_in_front_of_link = obj_link.depth - 5;

var _img_index = floor(obj_link.image_index);
var _lx = obj_link.x;
var _ly = obj_link.y - 1;
image_xscale = 1;
image_yscale = 1;
image_angle = 0;
var _check_collision = false;

switch (obj_link.state) {
  case LINK_STATE.SWORD:

    switch (obj_link.facing) {
      case DIR_LEFT:
        sword_swing_left(_img_index, _lx, _ly);
        break;

      case DIR_RIGHT:
        sword_swing_right(_img_index, _lx, _ly);
        break;

      case DIR_UP:
        sword_swing_up(_img_index, _lx, _ly);
        break;

      case DIR_DOWN:
        sword_swing_down(_img_index, _lx, _ly);
        break;
    }

    // Only check collisions if sword is past 0 or before 180 deg
    _check_collision = _img_index >= 2 && _img_index <= 9;
    break;

  case LINK_STATE.SWORD_POKE:

    _check_collision = false;

    sword_poke_place(_img_index, _lx, _ly);

    break;

  case LINK_STATE.STAR:

    _check_collision = sword_star_place(_img_index, _lx, _ly);

    break;

  case LINK_STATE.SWORD_SPIN:

    image_index = 1;
    _check_collision = true;
    depth = depth_in_front_of_link;

    sword_spin_sparkle_dir -= sword_spin_sparkle_speed;
    if (sword_spin_sparkle_dir < 0)
      sword_spin_sparkle_dir += 360;

    switch (obj_link.facing) {
      case DIR_DOWN:
        _check_collision = sword_spin_left(_img_index, _lx, _ly, _check_collision);
        break;

      case DIR_UP:
        _check_collision = sword_spin_right(_img_index, _lx, _ly, _check_collision);
        break;

      case DIR_RIGHT:

        _check_collision = sword_spin_up(_img_index, _lx, _ly, _check_collision);
        break;

      case DIR_LEFT:

        _check_collision = sword_spin_down(_img_index, _lx, _ly, _check_collision);
        break;
    }

    switch (_img_index) { // Events that happen at certain frames
      case 1:
        if (!instance_exists(obj_sword_spin_spark))
          instance_create_depth(obj_link.x + 22, obj_link.y - 14, depth_in_front_of_link, obj_sword_spin_spark);
        break;
      case 4:
        alarm[1] = 1;
        if (!sound_is_playing(SND_SWORD_SPIN))
          sound_play(SND_SWORD_SPIN);
        break;
    }
    break;

  default:

    if (obj_link.sword_charge == 0)
      break;

    if (obj_link.wall_poke_frame != -1) {
      create_sparkle = false; // It is not charging
      depth = depth_in_front_of_link;
      sword_poke_place(_img_index, _lx, _ly);
      _check_collision = true;
      break;
    }

    _check_collision = sword_charge_place(_img_index, _lx, _ly);

    // A hit would make Link poke, which ends his walk into the room: the door stays open and the game paused
    if (obj_link.state == LINK_STATE.AUTO_MOVE || obj_link.state == LINK_STATE.IDLE)
      _check_collision = false;

    break;
}

sword_check_collision(_check_collision);
