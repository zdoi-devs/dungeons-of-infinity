/// @description obj_npc_walking Alarm 0 Event - Look around, then keep walking

// Pause delay

if (chance_roll(0.5)) {
  dir = random_dir();
  npc_update_dir();
  alarm[0] = irandom_range(45, 75);
} else {
  npc_update_state(NPC_STATE.WALKING);
}
