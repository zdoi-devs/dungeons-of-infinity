/// @description obj_cape Alarm 0 Event - Magic decrease

if (magic_use(1) == 0) {
  instance_destroy();
  exit;
}

alarm[0] = magic_delay;
