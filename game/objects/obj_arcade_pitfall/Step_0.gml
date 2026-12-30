/// @description obj_arcade_pitfall Step Event

event_inherited();

switch (state) {
  case ARCADE_STATE.UN_USED:

    break;

  case ARCADE_STATE.RESET:

    global.arcade_active_inst = self;

    cam_x = 0;
    cam_x_min = cam_x;
    arcade_set_cam(cam_w, cam_h);

    game_surface = surface_create(room_w, room_h);

    score_points = 0;
    show_new_hiscore = false;

    with (obj_pitfall_harry)
      instance_destroy(id);
    with (obj_pitfall_enemy)
      instance_destroy(id);
    with (obj_pitfall_treasure)
      instance_destroy(id);

    harry = instance_create_layer(harry_start_x, harry_start_y, "System", obj_pitfall_harry);
    harry.lives_left = 3;
    harry.visible = true;
    harry.killed = false;
    harry.killed_done = false;
    harry.vx = 0;
    harry.vy = 0;
    harry.dir = 1;
    harry.action_jumping = false;

    next_enemy_spawn_x = cam_x + cam_w_2;

    state = ARCADE_STATE.ATTRACT_SCREEN;

    break;

  case ARCADE_STATE.ATTRACT_SCREEN:
    break;

  case ARCADE_STATE.GAME_START_INIT:
    music = audio_play_sound(snd_pitfall_music1, 1, false);
    audio_sound_gain(music, 0.8, 0);
    instance_create_layer(cam_x_max - irandom_range(500, 1000), harry_start_y, "System", obj_pitfall_gold);

    break;

  case ARCADE_STATE.GAME_STARTED:

    if (!harry.killed) {
      if (!audio_is_playing(music)) {
        music = audio_play_sound(snd_pitfall_music2, 1, true);
      }
    }

    if (harry.killed_done) {
      harry.lives_left--;
      if (harry.lives_left == 0) {
        global.arcade_active_inst.state = ARCADE_STATE.GAME_OVER;
        harry.visible = false;
        show_new_hiscore = arcade_hiscore_check(ARCADE_GAME.PITFALL);
        exit;
      }
      harry.killed = false;
      harry.killed_done = false;
      harry.y = harry_start_y;
      harry.vx = 0;
      harry.vy = 0;
      harry.dir = 1;
      harry.action_jumping = false;
      music = audio_play_sound(snd_pitfall_music1, 1, false);
      with (obj_pitfall_enemy)
        instance_destroy(id);
    }

    break;

  case ARCADE_STATE.GAME_OVER:

    break;

  case ARCADE_STATE.UNLOAD:
    audio_stop_sound(music);
    with (obj_pitfall_harry)
      instance_destroy(id);
    with (obj_pitfall_enemy)
      instance_destroy(id);
    with (obj_pitfall_treasure)
      instance_destroy(id);
    break;
}
