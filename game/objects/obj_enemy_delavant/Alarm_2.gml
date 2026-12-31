/// @description obj_enemy_delavant Alarm 2 Event - Shoot

if (stop_watch)
  exit;

enemy_shoot_red_ball(x, y);

shoot_counter++;

if (shoot_counter >= 3)
  enemy_update_state(ENEMY_STATE.SLEEP);
else
  alarm[2] = shoot_delay;
