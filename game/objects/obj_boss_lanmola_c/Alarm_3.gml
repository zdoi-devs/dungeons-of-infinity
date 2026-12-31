/// @description obj_boss_lanmola_c Alarm 3 Event - Hit timer 0

hit[0] = false;

if (destroyed[0] && !destroy_init[0]) {
  alarm[7] = section_destroy_delay;
  destroy_init[0] = true;
}
