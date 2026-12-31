/// @description obj_zerberk_mini_arcade_alien Step Event

if (game_over)
  exit;

if (spawned) {
  vx = cos(fly_time_x / (2 * pattern));
  vy = sin(fly_time_y / 1.5) + 0.3 + (obj_zerberk_mini_arcade_game.Level * 0.05);

  fly_time_x += 0.15;
  fly_time_y += 0.15;

  if (y > obj_zerberk_mini_arcade_game.game_h - 13 || place_meeting(x + vx, y + vy, obj_zerberk_mini_arcade_ship)) {
    audio_play_sound(snd_zerberk_mini_arcade_death, 1, false);

    instance_create_depth(obj_zerberk_mini_arcade_ship.x, obj_zerberk_mini_arcade_ship.y, obj_zerberk_mini_arcade_ship.depth - 5, obj_zerberk_mini_arcade_explosion);

    obj_zerberk_mini_arcade_ship.visible = false;
    obj_zerberk_mini_arcade_ship.game_over = true;

    obj_zerberk_mini_arcade_game.alarm[4] = 4;
    obj_zerberk_mini_arcade_game.generate_aliens = false;

    with (obj_zerberk_mini_arcade_alien)
      game_over = true;
  }
}

if (!spawned) {
  vy -= 0.075;
  if (vy <= 0) {
    fly_time_x = random(6.28);
    spawned = true;
  }
}

x += (vx + (obj_zerberk_mini_arcade_game.Level * 0.015 * sign(vx)));
y += vy;

if (x + vx < clamp_buffer || x + vx > obj_zerberk_mini_arcade_game.game_w - clamp_buffer - 1) {
  x = clamp(x, clamp_buffer, obj_zerberk_mini_arcade_game.game_w - clamp_buffer - 1);
  fly_time_x += 3.14;
}
