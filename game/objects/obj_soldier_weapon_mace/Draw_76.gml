/// @description obj_soldier_weapon_mace Pre-Draw Event

if (!instance_exists(soldier_inst))
  exit;

state = soldier_inst.state;
knock_back_color_frame = soldier_inst.knock_back_color_frame;
