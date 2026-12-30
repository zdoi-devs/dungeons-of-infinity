/// @description obj_zora_splash Step Event

switch (state) {
  case 0:
    x += vx;
    obj_set_y(y_base + vy);
    vz += g;
    z += vz;

    if (z <= 0) {
      z = 0;
      state = 1;
      sprite_index = spr_zora_splash2;
    }
    break;

  case 1:
    if (image_index >= image_number - 1)
      instance_destroy(self);
    break;
}
