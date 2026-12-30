/// @description obj_link_revive Step Event

rot_angle = rot_angle + (rot_dir * rot_speed);
if (rot_angle < 0)
  rot_angle += 360;
if (rot_angle >= 360)
  rot_angle -= 360;

for (var i = 0; i < 4; i++) {
  beam_pos_x[i] = x + lengthdir_x(rot_dist, rot_angle + (i * 15));
  beam_pos_y[i] = y + lengthdir_y(rot_dist, rot_angle + (i * 15));
}
