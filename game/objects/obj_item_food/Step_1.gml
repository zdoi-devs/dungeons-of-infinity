/// @description obj_item_food Begin Step Event

if (init_water_spr) {
  switch (Index) {
    default:
      in_water_spr_w = 18;
      break;

    case FOOD.CANDY:
    case FOOD.CARROT:
      in_water_spr_w = 16;
      in_water_spr_x_offset = -2;
      break;

    case FOOD.CORN:
    case FOOD.LOLLYPOP:
    case FOOD.DRUMSTICK:
    case FOOD.POPSICLE:
    case FOOD.ICE_CREAM_BAR:
      in_water_spr_w = 14;
      in_water_spr_x_offset = -2;
      break;

    case FOOD.ENERGY_BAR:
    case FOOD.LEMON_TART:
      in_water_spr_w = 16;
      in_water_spr_x_offset = -1;
      break;

    case FOOD.MUSHROOM:
      in_water_spr_w = 16;
      break;

    case FOOD.SPAGHETTI:
      in_water_spr_w = 20;
      break;

    case FOOD.POTATO:
    case FOOD.CHICKEN:
    case FOOD.SANDWICH:
    case FOOD.HERO_SANDWICH:
      in_water_spr_x_offset = -1;
      break;

    case FOOD.CAKE_BROWN:
    case FOOD.CAKE_PINK:
      in_water_spr_w = 20;
      in_water_spr_y_offset = -5;
      break;

    case FOOD.CAKE_SLICE_PINK:
    case FOOD.CAKE_SLICE_BROWN:
      in_water_spr_y_offset = -5;
      in_water_spr_x_offset = 2;
      break;
  }
  init_water_spr = false;
}
