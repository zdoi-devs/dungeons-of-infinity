/// @description obj_pitfall_harry Alarm 0 Event - Flash

if (!global.arcade_vp_show)
  exit;

visible = !visible;
killed_flash_counter--;
if (killed_flash_counter == 0) {
  killed_done = true;
  visible = true;
} else {
  alarm[0] = 10;
}
