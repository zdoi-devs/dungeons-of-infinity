/// @description obj_prisoner Step Event

if (global.paused && !db_started) {
  image_speed = 0;
  obj_inc_alarms();
  exit;
}
if (db_started) {
  obj_inc_alarms();
}

switch (state) {
  case PRISONER_STATE.SITTING:
    image_speed = 1;
    break;

  case PRISONER_STATE.WALKING:

    image_speed = 1;
    if (image_index >= image_number - 0.1 || image_index < 1)
      image_index = 1;

    if (obj_collision(x + (4 * dir), y, obj_wall, floor_level) == noone) {
      x += (travel_speed * dir);
    } else {
      dir *= -1;
      alarm[0] = irandom_range(change_dir_alarm_min, change_dir_alarm_max);
    }

    break;

  case PRISONER_STATE.TALKING:
    switch (Index) {
      default:
        image_index = 0;
        break;
      case PRISONER.ASLEEP:
        image_index = 1;
        break;
    }
    image_speed = 0;
    break;
}

if (db_init) {
  global.db_inst = instance_create_layer(0, 0, "System", obj_dialogue_box);

  global.db_inst.script = db_script;

  db_init = false;
  db_started = true;
}
