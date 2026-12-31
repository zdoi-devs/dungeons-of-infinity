/// @description obj_boss_lanmola_c Alarm 4 Event - Hit timer 1

hit[1] = false;

if (destroyed[1] && !destroy_init[1]) {
  alarm[8] = section_destroy_delay;
  destroy_init[1] = true;
}
