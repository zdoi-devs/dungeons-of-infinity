/// @description obj_claw_machine Alarm 1 Event - Raise the claw

state = CLAW_MACHINE_STATE.RAISE_CLAW;
audio_play_sound(snd_claw_machine_raise, 1, false);
if (win)
  prizes--;
