/// @description obj_boss_armos_explosion Step Event

if (global.paused) {
  obj_pause();
  exit;
}

if (alttp_visuals) {
  frame++;
  if (frame >= ARMOS_EXPLOSION_TIME)
    instance_destroy(id);
  exit;
} else {
  image_speed = 1;
}

x_tl += vx_tl;
y_tl += vy_tl;

x_tr += vx_tr;
y_tr += vy_tr;

x_bl += vx_bl;
y_bl += vy_bl;

x_br += vx_br;
y_br += vy_br;

color_frame = (color_frame + 1) mod array_length(colors);
