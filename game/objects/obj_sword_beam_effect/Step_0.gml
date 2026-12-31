/// @description obj_sword_beam_effect Step Event

if (global.paused) {
  obj_inc_alarms();
  audio_pause_sound(beam_sound);
  exit;
} else {
  if (beam_sound != noone) {
    audio_resume_sound(beam_sound);
  }
}

x += vx;
y += vy;

rot_angle = rot_angle + (rot_dir * rot_speed);
if (rot_angle < 0)
  rot_angle += 360;
if (rot_angle >= 360)
  rot_angle -= 360;

for (var i = 0; i < 4; i++) {
  beam_pos_x[i] = x + lengthdir_x(rot_dist, rot_angle + (i * 15));
  beam_pos_y[i] = y + lengthdir_y(rot_dist, rot_angle + (i * 15));
}

lighting_update_light_pos(room_index, light_index, beam_pos_x[0], beam_pos_y[0]);

switch (beam_color) {
  case 0:
    lighting_update_light_rgb(room_index, light_index, [0.7, 0.4, 0.2]);
    break;
  case 1:
    lighting_update_light_rgb(room_index, light_index, [0.2, 0.4, 0.7]);
    break;
}
