/// @description obj_dialogue_box Create Event - Dialogue box that runs a dialogue script

if (!variable_instance_exists(id, "Y"))
  Y = 144;
if (!variable_instance_exists(id, "center_text"))
  center_text = false;

text_color = c_white;

surface = -1;
surface_w = DIALOGUE_BOX_W - 14;
surface_h = 0;
surface_max_h = 48;
surface_y = 0;
surface_shift_delay = 0;
surface_shift_delay_last_state = 0;

box_center = surface_w / 2;

show_box = true;

script = -1;
script_pos = 0;
script_code = 0;
script_next = true;
input_choice = 0;
input_choices = 0;
dialogue_array = "";
lines_left = 0;

Status = -1;
goto_flag = false;

depth = -2000;

if (variable_instance_exists(id, "text_method")) {
  if (text_method != undefined) {
    text_method();
  }
}

camera_exists = instance_exists(obj_camera);
if (!camera_exists)
  exit;

if (obj_camera.room_transition == DIR_NONE && obj_link.state != LINK_STATE.AUTO_MOVE) {
  with (obj_link)
    link_update_state(LINK_STATE.DIALOGUE);
  global.paused = true;
}
