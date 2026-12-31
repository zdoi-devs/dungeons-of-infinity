/// @description obj_enemy_medusa Step Event

event_inherited();

if (hit_started) {
  instance_destroy(wall_inst);
  exit;
}

PAUSE_OBJ;

// in spawn_enemies(), it checks for walls to place enemies, so the wall can't be created in the create event since it will detect that wall and neber find a good spot
// Any enemies that need walls should do it this way
if (wall_init) {
  wall_inst = wall_obj_create("Objs_" + floor_level_str, x - 8, y - 8, 2, 2);
  wall_inst.block_projectiles = false;
  wall_inst.block_items = false;
  wall_inst.is_enemy = true;
  wall_init = false;
}
