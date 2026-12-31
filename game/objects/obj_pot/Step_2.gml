/// @description obj_pot End Step Event

switch (state) {
  case PICKUP_OBJ_STATE.DESTROYED:

    if (!audio_is_playing(global.crash_sound_id) || allow_another_crash_sound) {
      // This is so you don't hear more than 1 sound at a time, apparant when breaking multiple pots with sword. So add a small delay until next sound
      allow_another_crash_sound = false;
      global.crash_sound_id = audio_play_sound(snd_pot_shatter, 1, false);
      alarm[0] = 3;
    }

    var _inst = instance_create_layer(x, y - 8, "ObjsHigher_" + floor_level_str, obj_pot_explosion);
    if (global.xmas) {
      _inst.palette_index = 0;
    } else {
      _inst.palette_index = 1 + Index;
    }

    pickup_obj_reveal_contents();

    instance_destroy(id);

    break;
}
