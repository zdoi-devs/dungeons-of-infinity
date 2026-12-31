/// @description obj_simon_frogs Alarm 0 Event - Next frame of the note

note_frame++;

if (note_frame >= note_frame_count || Index == -1) {
  note_frame = 0;
  Index = -1;
  play_note = false;
} else {
  if (note_frame == 2)
    sound_play(Notes[Index]);
  alarm[0] = note_frame_delay;
}
