/// @description obj_simon_frogs Create Event - Row of four frogs that each play a note

image_xscale = 72;
image_yscale = 15;

Index = -1;

play_note_init = false;
play_note = false;
note_frames = [0, 1, 2, 2, 2, 2, 1];
note_frame = 0;
note_frame_count = array_length(note_frames);
note_frame_delay = 5;

Notes[0] = snd_frog1;
Notes[1] = snd_frog2;
Notes[2] = snd_frog3;
Notes[3] = snd_frog4;
