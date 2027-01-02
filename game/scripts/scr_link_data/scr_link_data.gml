// Feather disable GM2064

enum LINK_STATE {
  IDLE,
  STANDING,
  WALKING,
  HIT,
  DEAD,
  AUTO_MOVE,
  PICK_UP,
  PUT_DOWN,
  TREASURE_OPENING,
  HOLDING_ITEM,
  THROWING,
  PUSHING,
  SWORD,
  SWORD_SPIN,
  SWORD_POKE,
  BOW,
  BOOMERANG,
  HOOKSHOT,
  ROD,
  POWDER,
  SHOCKED,
  STAR,
  FALLING,
  FALLING_OVER_EDGE,
  DESCENDING,
  WARPING,
  INVENTORY,
  DIALOGUE,
  VIDEO_GAME,
  DASH,
  DASH_BONK
}

enum ACTION_KEY {
  UP,
  DOWN,
  LEFT,
  RIGHT,
  SWORD,
  INTERACT,
  RUN,
  ITEM,
  JUMP,
  STRAFE
}

enum LINK_WEAPON_CLASS {
  SWORD,
  POT,
  ARROW,
  BOOMERANG,
  HOOKSHOT,
  BOMB,
  FIRE,
  ICE,
  SWORD_BEAM,
  STONE,
  TRANSFORM
}
#macro LINK_WEAPONS 11

#macro LINK_HEALTH global.inventory.ItemData[ITEM_CLASS.HEART].Amount

// Link's area with the ALttP Hitbox option, from his origin. It has the same size as spr_link_hit_box_alttp
#macro LINK_ALTTP_HIT_BOX_X -4
#macro LINK_ALTTP_HIT_BOX_Y -13
#macro LINK_ALTTP_HIT_BOX_SIZE 8

// Pegasus Boots. All numbers are those of A Link to the Past, in pixels and frames, except for DASH_CORNER_SIZE
// and DASH_STUCK_FRAMES

#macro DASH_CHARGE_FRAMES 29 // Link starts running once this has counted down below 0
#macro DASH_CHARGE_FAST 16 // From here on he steps every frame instead of every second one, and can be heard
#macro DASH_SOUND_FRAMES 8
#macro DASH_WATER_SOUND_OFFSET 4 // In water, a splash plays this long after each step. The original has no fixed offset
#macro DASH_SPEED 4
#macro DASH_SPEED_WATER 3
#macro DASH_CORNER_SIZE 10 // How much of Link's 16 pixels may hit a wall for him to slide around it. 7 in A Link to the Past
#macro DASH_STUCK_FRAMES 16 // Frames without getting ahead until Link bounces off. More than DASH_CORNER_SIZE
#macro DASH_BONK_SPEED 1.5
#macro DASH_BONK_Z_SPEED 2.25
#macro DASH_BONK_GRAVITY 0.125
#macro DASH_BONK_SHAKE 3
#macro DASH_BONK_SHAKE_FRAMES 16
#macro DASH_DUST_FRAMES 3 // How long each step of the dust animation lasts

// Images of spr_dash_dust
enum DASH_DUST_TILE {
  LARGE,
  MEDIUM,
  SMALL
}

// Dust while Link charges. Each step of the animation has up to three tiles: [tile, x, y]
global.dash_dust_charge = [
  [[DASH_DUST_TILE.MEDIUM, 10, -2], [DASH_DUST_TILE.LARGE, 5, 0]],
  [[DASH_DUST_TILE.LARGE, 0, -3], [DASH_DUST_TILE.SMALL, 10, -2], [DASH_DUST_TILE.MEDIUM, 5, 0]],
  [[DASH_DUST_TILE.MEDIUM, 0, -3], [DASH_DUST_TILE.SMALL, 5, 0]],
  [[DASH_DUST_TILE.SMALL, 0, -3]],
  [[DASH_DUST_TILE.LARGE, 9, -2]]
];

// The same in shallow water, which has no large dust
global.dash_dust_charge_water = [
  [[DASH_DUST_TILE.MEDIUM, 10, -2], [DASH_DUST_TILE.MEDIUM, 5, 0]],
  [[DASH_DUST_TILE.MEDIUM, 0, -3], [DASH_DUST_TILE.SMALL, 10, -2], [DASH_DUST_TILE.MEDIUM, 5, 0]],
  [[DASH_DUST_TILE.MEDIUM, 0, -3], [DASH_DUST_TILE.SMALL, 5, 0]],
  [[DASH_DUST_TILE.SMALL, 0, -3]],
  [[DASH_DUST_TILE.MEDIUM, 9, -2]]
];

// Dust that Link leaves behind while he runs
global.dash_dust_run = [
  [[DASH_DUST_TILE.LARGE, 0, 0]],
  [[DASH_DUST_TILE.MEDIUM, 0, 0]],
  [[DASH_DUST_TILE.SMALL, 0, 0]]
];

// Where the dust is for each direction, from the top left corner of Link's sprite: [x, y]
global.dash_dust_charge_offset[DIR_UP] = [0, 20];
global.dash_dust_charge_offset[DIR_DOWN] = [0, 20];
global.dash_dust_charge_offset[DIR_LEFT] = [4, 20];
global.dash_dust_charge_offset[DIR_RIGHT] = [-4, 20];
global.dash_dust_run_offset[DIR_UP] = [4, 20];
global.dash_dust_run_offset[DIR_DOWN] = [4, 4];
global.dash_dust_run_offset[DIR_LEFT] = [6, 16];
global.dash_dust_run_offset[DIR_RIGHT] = [0, 16];
