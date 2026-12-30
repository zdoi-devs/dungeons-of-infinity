/// @description obj_aghanim_morph_ball Alarm 0 Event - Next frame of the transformation

if (morph_to) {
  image_index++;
  if (image_index >= image_number) {
    image_index = image_number - 1;
    morph_to = false;
    move = true;
  } else {
    alarm[0] = morph_ani_delay;
  }
} else if (morph_from) {
  image_index--;
  if (image_index <= 0) {
    image_index = 0;
    morph_from = false;
    obj_boss_aghanim.state = ENEMY_STATE.WAKE;
    instance_destroy(self);
  } else {
    alarm[0] = morph_ani_delay;
  }
}
