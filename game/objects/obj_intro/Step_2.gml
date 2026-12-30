/// @description obj_intro End Step Event

draw_dark_screen = true;
with (obj_link_death) {
  if (show_red || falling || fade_to_game_over || game_over || show_menu)
    other.draw_dark_screen = false;
}

if (!setup)
  exit;

repeat (irandom_range(10, 20)) {
  instance_create_layer(irandom_range(obj_camera.X, obj_camera.X2), irandom_range(obj_camera.Y, obj_camera.Y2), "ObjsHighest", obj_rain_drop);
}

repeat (irandom_range(10, 20)) {
  instance_create_layer(irandom_range(obj_camera.X, obj_camera.X2), irandom_range(obj_camera.Y, obj_camera.Y2), "ObjsHighest", obj_rain_splash);
}

repeat (irandom_range(5, 12)) {
  instance_create_layer(irandom_range(obj_camera.X, obj_camera.X2), irandom_range(obj_camera.Y, obj_camera.Y2), "ObjsHighest", obj_leaf_outside);
}

setup = false;
