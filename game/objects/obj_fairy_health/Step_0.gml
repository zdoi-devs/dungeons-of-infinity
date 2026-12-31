/// @description obj_fairy_health Step Event

if (db_init) {
  global.db_inst = instance_create_layer(0, 0, "System", obj_dialogue_box);

  global.db_inst.script = db_script;

  db_init = false;
  db_started = true;

  link_dir = point_direction(x, y, obj_link.x, obj_link.y - 12);
  sparkle_vx = lengthdir_x(sparkle_v, link_dir);
  sparkle_vy = lengthdir_y(sparkle_v, link_dir);
}

if (db_started) {
  if (!instance_exists(global.db_inst)) {
    with (obj_link)
      link_update_state(LINK_STATE.IDLE);
    audio_play_sound(snd_fairy_sprinkle, 1, true);
    alarm[0] = 1;
    add_start = true;
    sparkle_delay = 2;
    db_started = false;
  }
  exit;
}

if (!add_start)
  exit;

sparkle_x += sparkle_vx;
sparkle_y += sparkle_vy;

if ((sparkle_vx > 0 && sparkle_x >= obj_link.x) || (sparkle_vx < 0 && sparkle_x <= obj_link.x)) {
  sparkle_x = obj_link.x;
  sparkle_vx = 0;
}

if ((sparkle_vy > 0 && sparkle_y >= obj_link.y - 12) || (sparkle_vy < 0 && sparkle_y <= obj_link.y - 12)) {
  sparkle_y = obj_link.y - 12;
  sparkle_vy = 0;
}

if (sparkle_vx == 0 && sparkle_vy == 0 && !add) {
  health_add(CHALLENGE_MAX_HEARTS, false);
  add = true;
}

if (!end_reached && add) {
  if (obj_hud.add_health <= 0) {
    alarm[1] = destroy_delay;
    alarm[2] = flash_delay;
    end_reached = true;
  }
}

if (wait_for_sound_end) {
  if (audio_sound_get_gain(snd_fairy_sprinkle) <= 0) {
    audio_stop_sound(snd_fairy_sprinkle);
    audio_sound_gain(snd_fairy_sprinkle, 1, 0);
    with (obj_link)
      link_update_state(LINK_STATE.STANDING);
    // If the fairy exists in the map items list, then delete it
    var i = ds_list_find_index(global.large_map_items, id);
    if (i != -1)
      ds_list_delete(global.large_map_items, i);
    // Change music for room
    global.level.Rooms[global.current_room_index].room_song_index = global.music_level_song_index[global.level.Index];
    instance_destroy(id);
  }
}
