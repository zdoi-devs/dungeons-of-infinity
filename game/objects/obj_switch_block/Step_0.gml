/// @description obj_switch_block Step Event

if (toggle) {
  if ((color == global.level.switch_block_active_color && raised) || (color != global.level.switch_block_active_color && !raised)) {
    ani_delay_counter--;
    if (ani_delay_counter == 0) {
      ani_delay_counter = ani_delay_frames;
      img_index = img_index + (color == global.level.switch_block_active_color && raised ? -1 : 1);
      if (img_index == 0 || img_index == 4) {
        raised = !raised;
        switch_block_set_walls(self);
        toggle = false;
      }
    }
  } else {
    toggle = false;
  }
}
