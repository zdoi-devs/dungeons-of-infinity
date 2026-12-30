/// @description obj_aghanim_morph_ball Step Event

PAUSE_OBJ;

if (!move)
  exit;

x += vx;
y += vy;

if ((vx == 0 || (vx < 0 && x <= move_x) || (vx > 0 && x >= move_x)) && (vy == 0 || (vy < 0 && y <= move_y) || (vy > 0 && y >= move_y))) {
  x = move_x;
  y = move_y;
  move = false;
  morph_from = true;
  alarm[0] = morph_ani_delay;
}

with (obj_boss_aghanim) {
  x = other.x;
  obj_set_y(other.y + 16);
}
