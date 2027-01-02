/// @description obj_enemy_beamos Alarm 0 Event - Increment eye

if (eye_move) {
  eye_a = (eye_a + (alttp_logic ? 360 / BEAMOS_EYE_STEPS : 6)) mod 360;
  beamos_update_eye_image();
  lighting_update_light_pos(room_index, eye_light, eye_x, eye_y);
  lighting_update_light_visible(room_index, eye_light, eye_a < 48 || eye_a > 142);
}
alarm[0] = eye_move_delay;
