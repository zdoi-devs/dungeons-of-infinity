/// @description obj_enemy_pikit_tongue End Step Event

if (!instance_exists(parent_inst))
  exit;

state = parent_inst.state;
knock_back_color_frame = parent_inst.knock_back_color_frame;
