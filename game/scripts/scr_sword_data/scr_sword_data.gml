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
