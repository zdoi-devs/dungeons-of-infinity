/// @description obj_prisoner Alarm 0 Event - Change Dir

state = prisoner_get_main_state_for_index();

switch (state) {
  case PRISONER_STATE.WALKING:
    dir *= -1;
    image_index = 1;
    break;

  case PRISONER_STATE.SITTING:
    switch (Index) {
      default:
        image_index = 0;
        break;
      // These prisoners move their heads side to side
      case PRISONER.HUNGRY:
      case PRISONER.GAMES:
      case PRISONER.THIEF:
        if (image_index == 0)
          image_index = choose(1, 2);
        else
          image_index = 0;
        break;
    }
    break;
}

alarm[0] = irandom_range(change_dir_alarm_min, change_dir_alarm_max);
