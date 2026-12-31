/// @description obj_simon_frogs Step Event

if (play_note_init && !play_note) {
  alarm[0] = note_frame_delay;
  play_note_init = false;
  play_note = true;
}
