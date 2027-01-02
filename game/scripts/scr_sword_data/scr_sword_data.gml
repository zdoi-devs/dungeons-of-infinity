enum SWORDS {
  BASIC,
  STEEL,
  LONG,
  DRAGON,
  BLOOD,
  MASTER
}

#macro SWORD_CHARGE_READY 0.95

// Poking a wall with the sword held out, like in A Link to the Past
#macro WALL_POKE_IMAGE_FRAMES 4 // How long each of the three images of a poke shows
#macro WALL_POKE_FRAMES 12 // The sword hits the wall every time this many frames have passed

// Where the spark appears, from Link's position
global.wall_poke_spark_x[DIR_UP] = 3;
global.wall_poke_spark_y[DIR_UP] = -25;
global.wall_poke_spark_x[DIR_DOWN] = 2;
global.wall_poke_spark_y[DIR_DOWN] = 11;
global.wall_poke_spark_x[DIR_LEFT] = -20;
global.wall_poke_spark_y[DIR_LEFT] = -4;
global.wall_poke_spark_x[DIR_RIGHT] = 21;
global.wall_poke_spark_y[DIR_RIGHT] = -4;

global.sword_name = ["item.sword.basic", "item.sword.steel", "item.sword.long", "item.sword.dragon", "item.sword.blood", "item.sword.master"];

global.sword_sound = [SND_SWORD1, SND_SWORD2, SND_SWORD3, SND_SWORD4, SND_SWORD5, SND_SWORD6];

// Steel:
// Long: Break pots
// Dragon: Shock resistance
// Blood: Destroy more enemy types
// Master: Sword beam

global.sword_collision_list = ds_list_create();

// Areas in which the sword hits with the "ALttP Hitbox" option: left edge, top edge, width and height, from Link's
// position. The ones of a swing are for the images 3, 4, 5 to 8, and 9. The first sword is shorter than the others
global.sword_swing_hit_boxes[DIR_UP] = [[-3, -30, 8, 12], [0, -32, 8, 8], [-7, -38, 12, 12], [-18, -27, 8, 8]];
global.sword_swing_hit_boxes[DIR_DOWN] = [[-11, 2, 8, 12], [-7, 5, 8, 12], [-4, 6, 12, 12], [4, 6, 11, 4]];
global.sword_swing_hit_boxes[DIR_LEFT] = [[-21, -21, 10, 8], [-24, -16, 14, 8], [-28, -13, 15, 12], [-21, 0, 4, 4]];
global.sword_swing_hit_boxes[DIR_RIGHT] = [[11, -21, 10, 8], [14, -16, 14, 8], [14, -13, 15, 12], [17, 0, 4, 4]];

global.sword_basic_swing_hit_boxes[DIR_UP] = [[-2, -26, 8, 12], [-5, -28, 8, 8], [-7, -32, 12, 12], [-13, -23, 8, 8]];
global.sword_basic_swing_hit_boxes[DIR_DOWN] = [[-5, 0, 8, 12], [-3, 3, 8, 12], [-4, 2, 12, 12], [0, 4, 11, 4]];
global.sword_basic_swing_hit_boxes[DIR_LEFT] = [[-19, -15, 10, 8], [-22, -12, 14, 8], [-24, -13, 15, 12], [-19, -4, 4, 4]];
global.sword_basic_swing_hit_boxes[DIR_RIGHT] = [[9, -15, 10, 8], [12, -12, 14, 8], [10, -13, 15, 12], [15, -4, 4, 4]];

// While Link holds the sword out
global.sword_charge_hit_boxes[DIR_UP] = [-7, -25, 6, 6];
global.sword_charge_hit_boxes[DIR_DOWN] = [0, 4, 6, 6];
global.sword_charge_hit_boxes[DIR_LEFT] = [-16, -7, 6, 6];
global.sword_charge_hit_boxes[DIR_RIGHT] = [10, -7, 6, 6];

// While he pokes a wall, only during the first image
global.sword_poke_hit_boxes[DIR_UP] = [-10, -23, 6, 6];
global.sword_poke_hit_boxes[DIR_DOWN] = [3, 0, 6, 4];
global.sword_poke_hit_boxes[DIR_LEFT] = [-22, -10, 6, 6];
global.sword_poke_hit_boxes[DIR_RIGHT] = [8, -10, 6, 6];

global.sword_spin_hit_box = [-22, -31, 44, 45];
