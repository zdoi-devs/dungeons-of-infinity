/// @description obj_gem_pond_water Create Event - Water of a gem pond

floor_level = get_floor_level_id(x, y);
floor_level_str = get_floor_level_string(floor_level);

X2 = x + W - 1;
Y2 = y + H - 1;
center_x = x + (W / 2);

gems_in_water = array_create(GEM_COUNT);
wish_stone = false;

switch (tile_gid) {
  case TEMPLATE_OBJ_GID.GEM_POND:
    palette = 0;
    break;

  case TEMPLATE_OBJ_GID.WISH_POND:
    palette = 1;
    break;
}
