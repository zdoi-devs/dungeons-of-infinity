/// @description obj_map Step Event

link_pause_hit_flashing_timer();

if (open) {
  alpha += alpha_speed;
  if (alpha >= 1) {
    alpha = 1;
    open = false;
  }
  exit;
}

link_alpha = (link_alpha + 3) mod 360;
