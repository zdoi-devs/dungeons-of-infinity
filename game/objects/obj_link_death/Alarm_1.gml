/// @description obj_link_death Alarm 1 Event - Spin

spin_count--;
if (spin_count <= 0) {
  obj_link.sprite_index = global.link_spr_dead;
  obj_link.image_index = 0;
  falling = true;
} else {
  switch (spin_dir) {
    case DIR_UP:
      spin_dir = DIR_RIGHT;
      obj_link.sprite_index = global.link_spr_stand_right;
      break;
    case DIR_DOWN:
      spin_dir = DIR_LEFT;
      obj_link.sprite_index = global.link_spr_stand_left;
      break;
    case DIR_LEFT:
      spin_dir = DIR_UP;
      obj_link.sprite_index = global.link_spr_stand_up;
      break;
    case DIR_RIGHT:
      spin_dir = DIR_DOWN;
      obj_link.sprite_index = global.link_spr_stand_down;
      break;
  }

  alarm[1] = spin_delay;
}
