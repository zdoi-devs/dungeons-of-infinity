/// @description obj_enemy_medusa Alarm 0 Event - Shoot

if (stop_watch || state == ENEMY_STATE.STONE || state == ENEMY_STATE.FROZEN)
  exit;

if (!obj_link.cape)
  enemy_shoot_red_ball(shoot_x, shoot_y);

alarm[0] = shoot_delay;
