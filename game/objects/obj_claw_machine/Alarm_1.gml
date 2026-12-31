/// @description obj_claw_machine Alarm 1 Event - Raise the claw

state = CLAW_MACHINE_STATE.RAISE_CLAW;
sound_play(SND_CLAW_MACHINE_RAISE);
if (win)
  prizes--;
