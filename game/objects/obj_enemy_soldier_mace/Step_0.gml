/// @description obj_enemy_soldier_mace Step Event

event_inherited();

if (knock_back_done) {
  enemy_update_state(ENEMY_STATE.SHOOTING);

  // This is the delay that extends the mace when activated, so if he's pushed in a corner an repeadly hit, this counter will go down very slowly since its paused during knockback.
  // So reduce the alarm manually if he's spinning and alarm is current counting down
  if (weapon_inst.spin) {
    alarm[2] -= 20;
    if (alarm[2] <= 1) {
      if (!weapon_inst.spin_extend && !weapon_inst.spin_contract)
        weapon_inst.spin_extend = true;
      alarm[2] = -1;
    }
  }
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.STANDING:
    if (!obj_link.cape && distance_to_object(obj_link) <= link_not_visible_dist) {
      enemy_update_state(ENEMY_STATE.WALKING);
      soldier_update_dir(dir_face_link());
    }
    break;

  case ENEMY_STATE.SHOOTING:
    if (!obj_link.cape)
      soldier_update_dir(dir_face_link());
    break;

  case ENEMY_STATE.WALKING:
    if (obj_link.cape) {
      enemy_update_state(ENEMY_STATE.STANDING);
      break;
    }

    if (spin_allowed && distance_to_object(obj_link) <= spin_start_dist) {
      enemy_update_state(ENEMY_STATE.SHOOTING);
      break;
    }

    if (!strafe) {
      if (dir == DIR_UP || dir == DIR_DOWN) {
        if (wall_collide_y) {
          if (x <= obj_link.x) {
            strafe_dir = DIR_RIGHT;
            vx = walk_speed;
          } else {
            strafe_dir = DIR_LEFT;
            vx = -walk_speed;
          }
          strafe = true;
        }
      } else if (dir == DIR_LEFT || dir == DIR_RIGHT) {
        if (wall_collide_x) {
          if (y <= obj_link.y) {
            strafe_dir = DIR_DOWN;
            vy = walk_speed;
          } else {
            strafe_dir = DIR_UP;
            vy = -walk_speed;
          }
          strafe = true;
        }
      }

      if (strafe) {
        alarm[1] = strafe_time;
        // Cancel dir alarm
        alarm[0] = -1;
      }
    }

    if (strafe) {
      switch (strafe_dir) {
        case DIR_LEFT:
          // If strafing left or right, and Link is now to the right or left, cancel strafing and update running dir
          if (!wall_collide_y) {
            soldier_advanced_update_running_dir(false);
            strafe = false;
          } else {
            if (wall_collide_x) {
              strafe_dir = DIR_RIGHT;
              vx = walk_speed;
            }
            vy = dir == DIR_DOWN ? walk_speed : -walk_speed;
          }
          break;

        case DIR_RIGHT:
          // If strafing left or right, and Link is now to the right or left, cancel strafing and update running dir
          if (!wall_collide_y) {
            soldier_advanced_update_running_dir(false);
            strafe = false;
          } else {
            if (wall_collide_x) {
              strafe_dir = DIR_LEFT;
              vx = -walk_speed;
            }
            vy = dir == DIR_DOWN ? walk_speed : -walk_speed;
          }
          break;

        case DIR_UP:
          if (!wall_collide_x) {
            soldier_advanced_update_running_dir(false);
            strafe = false;
          } else {
            if (wall_collide_y) {
              strafe_dir = DIR_DOWN;
              vy = walk_speed;
            }
            vx = dir == DIR_RIGHT ? walk_speed : -walk_speed;
          }
          break;

        case DIR_DOWN:
          // If strafing left or right, and Link is now to the right or left, cancel strafing and update running dir
          if (!wall_collide_x) {
            soldier_advanced_update_running_dir(false);
            strafe = false;
          } else {
            if (wall_collide_y) {
              strafe_dir = DIR_UP;
              vy = -walk_speed;
            }
            vx = dir == DIR_RIGHT ? walk_speed : -walk_speed;
          }
          break;
      }
    }
    break;
}

switch (dir) {
  case DIR_LEFT:
  case DIR_RIGHT:
    in_water_spr_w = 20;
    break;

  case DIR_UP:
  case DIR_DOWN:
    in_water_spr_w = 22;
    break;
}
