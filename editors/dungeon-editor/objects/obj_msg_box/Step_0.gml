/// @description obj_msg_box Step Event

if (prompt_yes_no) {
  if (keyboard_check_pressed(ord("Y")))
    choice = MSG_BOX.YES;
  if (keyboard_check_pressed(ord("N")))
    choice = MSG_BOX.NO;
}
if (!prompt_yes_no && keyboard_check_pressed(vk_enter))
  instance_destroy(self);
