/// @description obj_enemy_pikit_tongue Alarm 0 Event - increase/decrease tongue length

if (!hit) {
  dist += (inc * dir);

  if (dir == 1) {
    if (dist >= max_dist) {
      dist = max_dist;
      dir *= -1;
    }
  } else {
    if (dist <= 0) {
      dist = 0;
      alarm[1] = inc_delay * 2;
      exit;
    }
  }
}

alarm[0] = inc_delay;
