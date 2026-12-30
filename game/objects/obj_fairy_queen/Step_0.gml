/// @description obj_fairy_queen Step Event

if (start_state && !instance_exists(obj_dialogue_box)) {
  with (obj_link)
    link_update_state(LINK_STATE.IDLE);
  global.paused = true;
  start_state = false;
  move_camera1 = true;
  obj_camera.override = true;
}

if (move_camera1) {
  obj_camera.Y -= 1;
  if (obj_camera.Y <= global.current_room_y + 16) {
    music_fade(0, 80, SONG_INDEX.FAIRY);
    alarm[1] = 80;
    move_camera1 = false;
  }
}

if (spawning) {
  image_alpha += 0.01;
  if (image_alpha >= 1) {
    image_alpha = 1;
    spawning = false;
    alarm[2] = 45;
  }
  var _light_rgb = image_alpha * 0.8;
  lighting_update_light_rgb(room_index, light_index, [_light_rgb, _light_rgb, _light_rgb]);
}

if (move_camera2 && !instance_exists(obj_dialogue_box)) {
  with (obj_link)
    link_update_state(LINK_STATE.IDLE);
  global.paused = true;

  obj_camera.Y += 1;

  image_alpha -= 0.01;
  if (image_alpha <= 0)
    image_alpha = 0;
  var _light_rgb = image_alpha * 0.8;
  lighting_update_light_rgb(room_index, light_index, [_light_rgb, _light_rgb, _light_rgb]);

  if (obj_camera.Y >= global.current_room_y + 140) {
    spawn_items = true;
    move_camera2 = false;
  }
}

if (spawn_items) {
  item_inst1 = item_spawn(probs_random_item_class(ITEM_FROM.WISH_POND), x - 40, y + 140, ITEM_FROM.WISH_POND, ITEM_SPAWN_TYPE.APPEAR, LOWER);
  item_inst2 = item_spawn(probs_random_item_class(ITEM_FROM.WISH_POND), x + 40, y + 140, ITEM_FROM.WISH_POND, ITEM_SPAWN_TYPE.APPEAR, LOWER);
  audio_play_sound(snd_warp, 1, false);

  alarm[3] = 180;

  spawn_items = false;
}

if (move_camera3) {
  obj_camera.Y -= 1;
  if (obj_camera.Y <= camera_start_y) {
    obj_camera.Y = camera_start_y;
    item_inst1.Lighting = true;
    item_inst2.Lighting = true;
    with (obj_link)
      link_update_state(LINK_STATE.STANDING);
    global.paused = false;
    obj_camera.override = false;
    move_camera3 = false;
    instance_destroy(id);
  }
}
