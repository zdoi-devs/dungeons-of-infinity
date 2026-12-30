/// @description obj_boss_lanmola_c Alarm 5 Event - Hit timer 2

hit[2] = false;

if (destroyed[2] && !destroy_init[2]) {
  alarm[9] = section_destroy_delay;
  destroy_init[2] = true;
}
