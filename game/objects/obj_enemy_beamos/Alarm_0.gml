/// @description obj_enemy_beamos Alarm 0 Event - Increment eye

if (eye_move) {
  if (is_alttp) {
    beamos_turn_eye_alttp((eye_step + 1) mod BEAMOS_EYE_STEPS);
  } else {
    eye_a = (eye_a + 6) mod 360;
    eye_img_index = (eye_a + 15) / 30;
  }
  lighting_update_light_pos(room_index, eye_light, eye_x, eye_y);
  lighting_update_light_visible(room_index, eye_light, eye_a < 48 || eye_a > 142);
}
alarm[0] = eye_move_delay;
