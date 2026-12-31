/// @description obj_zerberk_mini_arcade_ship Alarm 0 Event - Shoot timer

if (game_over)
  exit;
alarm[0] = 12;
instance_create_depth(x, y - 8, depth + 5, obj_zerberk_mini_arcade_laser);
