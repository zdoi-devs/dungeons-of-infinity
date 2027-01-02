/// @description obj_enemy_soldier_slasher Step Event

event_inherited();

if (knock_back_done || pushback_done || stun_done) {
  enemy_update_state(ENEMY_STATE.RUNNING);
  soldier_update_dir(dir_face_link());
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.RUNNING:

    if (!strafe) {
      if (dir == DIR_UP || dir == DIR_DOWN) {
        if (wall_collide_y) {
          if (x <= obj_link.x) {
            strafe_dir = DIR_RIGHT;
            vx = run_speed;
          } else {
            strafe_dir = DIR_LEFT;
            vx = -run_speed;
          }
          strafe = true;
        }
      } else if (dir == DIR_LEFT || dir == DIR_RIGHT) {
        if (wall_collide_x) {
          if (y <= obj_link.y) {
            strafe_dir = DIR_DOWN;
            vy = run_speed;
          } else {
            strafe_dir = DIR_UP;
            vy = -run_speed;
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
            soldier_advanced_update_running_dir();
            strafe = false;
          } else {
            if (wall_collide_x) {
              strafe_dir = DIR_RIGHT;
              vx = run_speed;
            }
            vy = dir == DIR_DOWN ? run_speed : -run_speed;
          }
          break;

        case DIR_RIGHT:
          // If strafing left or right, and Link is now to the right or left, cancel strafing and update running dir
          if (!wall_collide_y) {
            soldier_advanced_update_running_dir();
            strafe = false;
          } else {
            if (wall_collide_x) {
              strafe_dir = DIR_LEFT;
              vx = -run_speed;
            }
            vy = dir == DIR_DOWN ? run_speed : -run_speed;
          }
          break;

        case DIR_UP:
          if (!wall_collide_x) {
            soldier_advanced_update_running_dir();
            strafe = false;
          } else {
            if (wall_collide_y) {
              strafe_dir = DIR_DOWN;
              vy = run_speed;
            }
            vx = dir == DIR_RIGHT ? run_speed : -run_speed;
          }
          break;

        case DIR_DOWN:
          // If strafing left or right, and Link is now to the right or left, cancel strafing and update running dir
          if (!wall_collide_x) {
            soldier_advanced_update_running_dir();
            strafe = false;
          } else {
            if (wall_collide_y) {
              strafe_dir = DIR_UP;
              vy = -run_speed;
            }
            vx = dir == DIR_RIGHT ? run_speed : -run_speed;
          }
          break;
      }
    }
    break;
}
