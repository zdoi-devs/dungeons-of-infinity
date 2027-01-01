/// @description obj_hookshot Destroy Event

event_inherited();
sound_finish(sound_inst);

if (is_pulling)
  hookshot_end_pull();

if (captured_item == noone)
  exit;
if (!instance_exists(captured_item))
  exit;

// Put item back on it's original layer
with (captured_item) {
  z = 0;

  switch (obj_link.facing) {
    case DIR_UP:
      obj_set_y(obj_link.y - 10);
      break;
    case DIR_DOWN:
      obj_set_y(obj_link.y + 10);
      break;
    case DIR_LEFT:
      x = obj_link.x - 10;
      obj_set_y(obj_link.y);
      break;
    case DIR_RIGHT:
      x = obj_link.x + 10;
      obj_set_y(obj_link.y);
      break;
  }

  layer = layer_get_id("Objs_" + get_floor_level_string(obj_link.floor_level));
  show_shadow = true;
}
