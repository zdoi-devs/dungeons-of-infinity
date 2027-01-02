/// @description obj_arcades Begin Step Event

if (!surface_exists(game_surface) && room_w != 0 && room_h != 0)
  game_surface = surface_create(room_w, room_h);
