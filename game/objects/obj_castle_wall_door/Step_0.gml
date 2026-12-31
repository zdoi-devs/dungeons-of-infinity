/// @description obj_castle_wall_door Step Event

if (closed) {
  if (opened) {
    image_index = 1;
    audio_play_sound_stopall(snd_secret);
    var _wall_inst = instance_position(x, y, obj_wall);
    wall_obj_cutout_h(_wall_inst, x + 8, x + 23);
    var _door_wall_inst = wall_obj_create("Objs_Upper", x, y, 4, 3);
    _door_wall_inst.block_link = false;
    _door_wall_inst.block_link_carry = true;
    closed = false;
  }
}
