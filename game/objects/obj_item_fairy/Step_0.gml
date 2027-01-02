/// @description obj_item_fairy Step Event

PAUSE_OBJ;

x += vx;
z = clamp(z + vz, z_min, z_max);

obj_set_y(y_base + vy);

if ((vx < 0 && x < contain_x1) || vx > 0 && x > contain_x2) {
  x = clamp(x, contain_x1, contain_x2);
  vx *= -1;
}
if ((vy < 0 && y_base < contain_y1) || (vy > 0 && y_base > contain_y2)) {
  obj_set_y(clamp(y_base, contain_y1, contain_y2));
  vy *= -1;
}

dir = vx >= 0 ? 1 : -1;
