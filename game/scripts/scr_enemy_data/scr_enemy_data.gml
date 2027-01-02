// Feather disable GM2064

enum ENEMY_STATE {
  IDLE,
  WAKE,
  STANDING,
  WALKING,
  RUNNING,
  JUMPING,
  CHARGING,
  SHOOTING,
  SLEEP,
  ALERTED,
  KNOCK_BACK,
  PUSH_BACK,
  HIT,
  STUNNED,
  SHOCK,
  FROZEN,
  ON_FIRE,
  STONE,
  TRANSFORMED,
  KILLED
}

enum ENEMY_HIT_EFFECT {
  FUNCTION = -10,
  TRANSFORM,
  STONE,
  FREEZE,
  FIRE,
  SHOCK_LINK,
  STUN_DAMAGE,
  STUN,
  PUSH_BACK,
  NO_DAMAGE,
  IGNORE,
  DAMAGE
}

enum ENEMY_SIZE {
  TINY,
  SMALL,
  MEDIUM,
  LARGE
}

enum ENEMY_TRANSFORMATION {
  BOMB,
  HEART,
  RUPEES
}

// Areas in which enemies are hit and hurt Link with the "ALttP Hitbox" option. See global.alttp_hit_boxes
enum ENEMY_HIT_BOX {
  BODY,
  BODY_TOUCH,
  BODY_SMALL,
  SOLDIER,
  LARGE,
  BOSS,
  FIRE_BAR
}

#macro PAUSE_CHECK if(global.paused || state == ENEMY_STATE.KNOCK_BACK || state == ENEMY_STATE.PUSH_BACK || state == ENEMY_STATE.STUNNED || state == ENEMY_STATE.FROZEN || state == ENEMY_STATE.ON_FIRE || state == ENEMY_STATE.STONE) { obj_pause(); exit; } else image_speed = last_image_speed

// Speeds taken from A Link to the Past are in 1/16 pixels per frame, like on the Super Nintendo
#macro ENEMY_SUBPIXELS 16

// Frames until an enemy that slides towards Link, like the Helmasaur, aims at him again
#macro ENEMY_SLIDE_AIM_DELAY 32

// How enemies like the Helmasaur knock Link back when he hits them with his sword
#macro ENEMY_RECOIL_LINK_SPEED 2
#macro ENEMY_RECOIL_LINK_FRAMES 16

// Left edge, top edge, width and height of each ENEMY_HIT_BOX in A Link to the Past, measured from the top left corner
// of the 16x16 pixels that the enemy stands on. Areas that only touch at their edges count as well
global.alttp_hit_boxes = [
  [2, 0, 12, 14],   // BODY
  [1, 0, 14, 15],   // BODY_TOUCH: takes the place of BODY when Link touches the enemy
  [2, 0, 12, 14],   // BODY_SMALL: like BODY, but the same for touching Link
  [2, -3, 12, 17],  // SOLDIER
  [-3, -4, 20, 21], // LARGE
  [-4, -4, 24, 24], // BOSS
  [1, 5, 15, 7]     // FIRE_BAR
];

#macro ROLLING_SPIKE_HIT_BOX_INSET 2 // How much shorter than the spikes their area is, at each end

// Speed of enemies that fly in curves for each of the 16 angles, clockwise from the right. The -9 is in the original
global.enemy_circle_speed_x = [16, 14, 11, 8, 0, -8, -11, -14, -16, -14, -11, -8, 0, 8, 11, 14];
global.enemy_circle_speed_y = [0, 8, 11, 14, 16, 14, 11, 8, 0, -9, -11, -14, -16, -14, -11, -8];

// How green ([0]) and red ([1]) Mimics move while the player holds a direction. The index is the sum of 1 for right,
// 2 for left, 4 for down and 8 for up. The slow -5 of the green one is in the original
global.mimic_speed_x = [
  [0, 16, -16, 0, 0, 13, -13, 0, 0, 13, -13],
  [0, -24, 24, 0, 0, -16, 16, 0, 0, -16, 16]
];
global.mimic_speed_y = [
  [0, 0, 0, 0, -16, -5, -5, 0, 16, 13, 13],
  [0, 0, 0, 0, -24, -16, -16, 0, 24, 16, 16]
];

// How red Mimics shoot. Sizes are in pixels, and times in frames
#macro MIMIC_SIGHT_SIZE 8 // How far Link can be from the line in front of them
#macro MIMIC_SHOT_DELAY 8 // From when they open their mouth
#macro MIMIC_SHOT_INTERVAL 32
#macro MIMIC_MOUTH_FRAMES 16

#macro CANNON_SHOOT_FRAMES 32 // Frames between two shots of a cannon while Link runs

// Cannons with the option to be like in A Link to the Past, with its numbers
#macro CANNON_ALTTP_DELAY 8 // Frames from noticing the sword until it shoots
#macro CANNON_ALTTP_SPEED 2.5
#macro CANNON_ALTTP_DISTANCE 12 // From the middle of the cannon to where the shot appears

// Knockback colors
#macro KNOCKBACK_RED [1.0,0.0,0.0]
#macro KNOCKBACK_GREEN [0.0,1.0,0.0]
#macro KNOCKBACK_BLUE [0.0,0.0,1.0]
#macro KNOCKBACK_BRIGHT [-1,-1,-1] // bright
#macro KNOCKBACK_GREYSCALE [-2,-2,-2] // Greyscale
#macro KNOCKBACK_INVERT [-3,-3,-3] // invert

// H = hit Effect IDs. Using small names to make entering data in the table easier
#macro HIT_FUNCTION -10 // Function (value determined by some condition)
#macro HIT_TRANSFORM -9 // Transform
#macro HIT_STONE -8 // Stone
#macro HIT_FREEZE -7 // Freeze
#macro HIT_FIRE -6 // Fire
#macro HIT_SHOCK -5 // Shock Link
#macro HIT_STUN_DAMAGE -4 // Stun Damage
#macro HIT_STUN -3 // Stun
#macro HIT_PUSH_BACK -2 // Push Back
#macro HIT_NONE -1 // No Damage (wall hit effect)
// 0.5= Ignore but register hit
// >0.5= damage amount

#macro ENEMY_ENERGY_CONSIDERED_DEAD 0.05 // Amount if enemy energy <= than this amount is considered dead. This is because global.link_sword_damage might have very small fractional values slightly larger than 0, making Link have to hit it 1 extra time to kill it if the bounds were <= 0

#macro BOMB_DAMAGE 4

#macro ENERGY_INDEXES 15

/// @function enemies_init_data()
/// @desc Fills the enemy tables: hits needed to kill, damage from each of Link's weapons, and which
/// enemies appear on which levels.
function enemies_init_data() {
  global.enemy_hits_to_kill[0] = array_create(ENERGY_INDEXES); // Index 0 will take on the same values as index 1
  // Table that says how many hits we want to kill an enemy with n Attack points:
  //					Link			Enemy Energy index
  //				  Attk Pts   0	1	2	3	4	5	6	7	8	9	10	11	12  13, 14		<- 10,11,12 are reserved for the bosses, 13 is for Moldorm when enemies are tougher, 14 for the chicken, 0 not used
  global.enemy_hits_to_kill[1] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 10, 14, 18, 24, 999];
  global.enemy_hits_to_kill[2] = [1, 1, 2, 3, 4, 5, 6, 7, 8, 9,  9,  13, 16, 22, 999];
  global.enemy_hits_to_kill[3] = [1, 1, 1, 2, 3, 4, 5, 6, 7, 8,  8,  12, 15, 20, 999];
  global.enemy_hits_to_kill[4] = [1, 1, 1, 2, 3, 3, 4, 5, 6, 7,  7,  10, 14, 18, 999];
  global.enemy_hits_to_kill[5] = [1, 1, 1, 1, 2, 3, 3, 4, 5, 6,  6,  9,  13, 16, 999];
  global.enemy_hits_to_kill[6] = [1, 1, 1, 1, 2, 2, 3, 3, 4, 5,  5,  8,  12, 15, 999];
  global.enemy_hits_to_kill[7] = [1, 1, 1, 1, 1, 2, 2, 3, 3, 4,  4,  7,  11, 14, 999];
  global.enemy_hits_to_kill[8] = [1, 1, 1, 1, 1, 1, 2, 2, 2, 3,  3,  6,  10, 13, 999];

  // Then create a table that holds the damage needed for each attack index to kill the enemy in n hits from the table above.
  // Link will then use this table to determine how much damage his sword inflicts.
  // Example: An enemy with a max energy of 6, if we want to kill it in 3 hits with, we need to inflict 6 / 3 = 2 damage to do that
  for (var _attack_index = 1; _attack_index <= 8; _attack_index++) {
    global.link_sword_damage[_attack_index] = array_create(ENERGY_INDEXES);
    for (var _energy_index = 0; _energy_index < ENERGY_INDEXES; _energy_index++) {
      global.link_sword_damage[_attack_index][_energy_index] = global.enemy_hits_to_kill[1][_energy_index] / global.enemy_hits_to_kill[_attack_index][_energy_index];
    }
  }
  // Attack index 0
  for (var _energy_index = 0; _energy_index < ENERGY_INDEXES; _energy_index++) {
    global.enemy_hits_to_kill[0][_energy_index] = global.enemy_hits_to_kill[1][_energy_index];
    global.link_sword_damage[0][_energy_index] = global.link_sword_damage[1][_energy_index];
  }

  //					Pack	Hit effects for link weapons. Values in brackets are the true/false values after testing a condition												Levels
  // Ene Atk SItm	Itm	Pts	[   SWORD   ,   POT     ,   ARROW   , BOOMERANG ,  HOOKSHOT ,   BOMB    ,   FIRE    ,     ICE   ,SWORD BEAM	,	STONE	,TRANSFORM ]	[St,Cas,Bsm,Jai,Cat,Sew,Vil,Lan,Rns,Wat,Min,Mol,Ag1]
  enemy_data_init(obj_boss_armos,          10, 1,    0, 0, 0, [[HIT_FUNCTION, HIT_NONE], HIT_NONE, [1.5, HIT_NONE], HIT_NONE, HIT_NONE, [BOMB_DAMAGE / 2, 0], [2, HIT_NONE], [2, HIT_NONE], HIT_NONE, [2, HIT_NONE], [2, HIT_NONE]], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
  enemy_data_init(obj_boss_lanmola,        11, 2.25, 0, 0, 0, [HIT_FUNCTION, HIT_NONE, 1.5, HIT_NONE, HIT_NONE, 0, 2, 2, HIT_NONE, 2, 2],                                                                                            [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
  enemy_data_init(obj_boss_moldorm,        12, 0,    0, 0, 0, [0.5, HIT_NONE, HIT_NONE, HIT_NONE, HIT_NONE, 0, HIT_NONE, HIT_NONE, HIT_NONE, HIT_NONE, HIT_NONE],                                                                    [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
  enemy_data_init(obj_boss_moldorm_body_l, 0,  0,    0, 0, 0, [0, HIT_NONE, 0, 0, 0, 0, 0, 0, 0, 0, 0],                                                                                                                              [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
  enemy_data_init(obj_boss_moldorm_body_s, 0,  0,    0, 0, 0, [0, HIT_NONE, 0, 0, 0, 0, 0, 0, 0, 0, 0],                                                                                                                              [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
  enemy_data_init(obj_boss_moldorm_tail,   0,  0,    0, 0, 0, [0.5, HIT_NONE, 0.5, HIT_NONE, HIT_NONE, 0, 0.5, 0.5, HIT_NONE, 0.5, 0.5],                                                                                             [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
  enemy_data_init(obj_boss_aghanim,        12, 1.75, 0, 0, 0, [[HIT_SHOCK, 0], HIT_NONE, HIT_NONE, HIT_NONE, HIT_NONE, [4, 0], HIT_NONE, HIT_NONE, HIT_NONE, HIT_NONE, 0],                                                           [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);

  enemy_data_init(obj_enemy_bubble,          0, 1,    0, 0, 5, [[HIT_FUNCTION, 0], 0, 0, 0, 0, 0,           0,        0,          [HIT_FUNCTION, 0], HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 0, 0, 0, 0, 2, 1, 1, 0, 1, 1]);
  enemy_data_init(obj_enemy_buzz,            0, 0.75, 1, 1, 1, [HIT_FUNCTION,      2, 2, 9, 9, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION,      HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 0, 0, 1, 0, 2, 1, 0, 0, 0, 0]);
  enemy_data_init(obj_enemy_hoarder,         0, 1.25, 1, 1, 1, [HIT_FUNCTION,      2, 2, 9, 9, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION,      HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 3, 0]);
  enemy_data_init(obj_enemy_hover,           0, 1.5,  1, 1, 3, [HIT_FUNCTION,      2, 2, 9, 9, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION,      HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 0, 0, 3, 0, 0, 0, 2, 0, 0, 0]);
  enemy_data_init(obj_enemy_keese,           0, 0.25, 0, 0, 3, [HIT_FUNCTION,      2, 2, 9, 9, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION,      HIT_STONE, HIT_TRANSFORM], [0, 0, 1, 1, 2, 1, 0, 0, 2, 2, 0, 0, 0]);
  enemy_data_init(obj_enemy_kyameron_moving, 0, 0.75, 0, 0, 0, [HIT_FUNCTION,      1, 1, 9, 9, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION,      HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
  enemy_data_init(obj_enemy_poe,             0, 1,    0, 0, 3, [HIT_FUNCTION,      2, 2, 9, 9, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION,      HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 0, 2, 0, 0, 0, 2, 1, 0, 0, 2]);
  enemy_data_init(obj_enemy_rat,             0, 0.25, 1, 1, 2, [HIT_FUNCTION,      2, 2, 9, 9, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION,      HIT_STONE, HIT_TRANSFORM], [0, 0, 2, 1, 1, 2, 0, 0, 1, 0, 0, 0, 0]);

  enemy_data_init(obj_enemy_rope, 1, 0.5, 1, 1, 3, [HIT_FUNCTION, 2, 2, HIT_STUN, HIT_STUN, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION, HIT_STONE, HIT_TRANSFORM], [0, 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0]);

  enemy_data_init(obj_enemy_bari, 2, 1.25, 1, 1, 3, [[HIT_FUNCTION, HIT_SHOCK], 2, 2, HIT_STUN, HIT_STUN, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION, HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 0, 0, 2, 0, 0, 0, 1, 0, 0, 2]);
  enemy_data_init(obj_enemy_zol, 2, 1.25, 0, 1, 3, [[HIT_FUNCTION, 0], [2, 0], [2, 0], [HIT_STUN, 0], [HIT_STUN, 0], [BOMB_DAMAGE, 0], [HIT_FIRE, 0], [HIT_FREEZE, 0], [HIT_FUNCTION, 0], [HIT_STONE, 0], [HIT_TRANSFORM, 0]], [0, 0, 0, 0, 0, 2, 0, 0, 0, 1, 0, 0, 0]);

  enemy_data_init(obj_enemy_buzz_blob, 3, 1.25, 0, 1, 3, [[HIT_FUNCTION, HIT_SHOCK], 2, 2, HIT_STUN, HIT_STUN, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION, HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 0, 0, 1, 0, 1, 1, 0, 0, 1, 0]);
  enemy_data_init(obj_enemy_pikit,     3, 1.25, 0, 0, 3, [HIT_FUNCTION,              2, 2, HIT_STUN, HIT_STUN, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION, HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 0, 0, 2, 0, 1, 0, 0, 0, 0, 0]);
  enemy_data_init(obj_enemy_popo,      3, 1.5,  1, 1, 3, [HIT_FUNCTION,              2, 2, HIT_STUN, HIT_STUN, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION, HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0]);
  enemy_data_init(obj_enemy_skeleton,  3, 1,    1, 1, 4, [HIT_FUNCTION,              2, 2, HIT_STUN, HIT_STUN, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION, HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0]);

  enemy_data_init(obj_enemy_crab, 4, 1.25, 1, 1, 3, [HIT_FUNCTION, 2, 2, HIT_STUN, HIT_STUN, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION, HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 0, 0, 2, 0, 1, 0, 0, 0, 0, 0]);
  enemy_data_init(obj_enemy_gibdo, 4, 1.25, 1, 1, 4, [HIT_FUNCTION, 2, 2, HIT_STUN, HIT_STUN, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION, HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 0, 2, 0, 0, 3, 0, 0, 0, 0, 0]);
  enemy_data_init(obj_enemy_helmasaur, 4, 1.5, 1, 1, 3, [[HIT_FUNCTION, HIT_PUSH_BACK], HIT_NONE, 2, HIT_STUN, HIT_STUN, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION, HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0]);
  enemy_data_init(obj_enemy_kodongo, 4, 1.75, 1, 1, 3, [HIT_FUNCTION, 2, 2, HIT_STUN, HIT_STUN, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION, HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 3, 1]);
  enemy_data_init(obj_enemy_leever, 4, 1.75, 0, 1, 3, [[HIT_FUNCTION, 0], [2, HIT_NONE], [2, 0], [HIT_STUN, HIT_NONE], [HIT_STUN, HIT_NONE], [BOMB_DAMAGE, 0], [HIT_FIRE, HIT_NONE], [HIT_FREEZE, 0], [HIT_FUNCTION, 0], [HIT_STONE, 0], [HIT_TRANSFORM, 0]], [0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0]);
  enemy_data_init(obj_enemy_moldorm, 4, 2, 1, 1, 3, [HIT_FUNCTION, 2, 2, HIT_STUN, HIT_STUN, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION, HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0]);
  enemy_data_init(obj_enemy_octorok, 4, 1.5, 1, 1, 3, [HIT_FUNCTION, 2, 2, HIT_STUN, HIT_STUN, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION, HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 2, 0]);
  enemy_data_init(obj_enemy_ropa, 4, 1.75, 1, 1, 3, [HIT_FUNCTION, 2, 2, HIT_STUN, HIT_STUN, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION, HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 3, 1]);
  enemy_data_init(obj_enemy_wizzrobe, 4, 2.5, 0, 1, 3, [[HIT_FUNCTION, 0], [2, 0], [9, 0], [HIT_STUN, 0], [HIT_STUN, 0], [BOMB_DAMAGE, 0], [HIT_FIRE, 0], [HIT_FREEZE, 0], [HIT_FUNCTION, 0], [HIT_STONE, 0], [HIT_TRANSFORM, 0]], [0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 2]);

  enemy_data_init(obj_enemy_hardhat_beetle, 5, 2.25, 1, 1, 3, [HIT_FUNCTION, 2, 2, HIT_STUN, HIT_STUN, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION, HIT_STONE, HIT_TRANSFORM],                                                        [0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 0]);
  enemy_data_init(obj_enemy_snap_dragon,    5, 2,    1, 1, 4, [HIT_FUNCTION, 2, 2, HIT_STUN, HIT_STUN, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION, HIT_STONE, HIT_TRANSFORM],                                                        [0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 2]);
  enemy_data_init(obj_enemy_geldman,        5, 2,    0, 1, 5, [[HIT_FUNCTION, 0], [2, 0], [2, 0], [HIT_STUN, 0], [HIT_STUN, 0], [BOMB_DAMAGE, 0], [HIT_FIRE, 0], [HIT_FREEZE, 0], [HIT_FUNCTION, 0], [HIT_STONE, 0], [HIT_TRANSFORM, 0]], [0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0]);

  enemy_data_init(obj_enemy_goriya, 6, 2.5,  1, 1, 5, [HIT_FUNCTION, 2, 2, HIT_STUN, HIT_STUN, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION, HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 0, 0]);
  enemy_data_init(obj_enemy_zirro,  6, 2.25, 0, 0, 5, [HIT_FUNCTION, 2, 9, HIT_STUN, HIT_STUN, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION, HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 1]);
  enemy_data_init(obj_enemy_zazak,  6, 2.75, 1, 1, 5, [HIT_FUNCTION, 2, 2, HIT_STUN, HIT_STUN, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION, HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0]);

  enemy_data_init(obj_enemy_eyegore, 7, 3, 1, 1, 6, [[HIT_FUNCTION, HIT_NONE], [2, HIT_NONE], [4, HIT_NONE], [HIT_STUN, HIT_NONE], [HIT_STUN, HIT_NONE], [BOMB_DAMAGE, 0], [HIT_FIRE, HIT_NONE], [HIT_FREEZE, 0], [HIT_FUNCTION, HIT_NONE], [HIT_STONE, 0], [HIT_TRANSFORM, 0]], [0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 0]);

  enemy_data_init(obj_enemy_tektite, 8, 3, 1, 1, 5, [HIT_FUNCTION, 2, 9, HIT_STUN, HIT_STUN, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION, HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2]);

  enemy_data_init(obj_enemy_armos, 9, 3.5, 1, 1, 6, [[HIT_FUNCTION, HIT_NONE], [2, HIT_NONE], [2, HIT_NONE], HIT_NONE, HIT_NONE, [BOMB_DAMAGE, 0], [HIT_FIRE, HIT_NONE], [HIT_FREEZE, 0], [HIT_FUNCTION, HIT_NONE], [HIT_STONE, 0], [HIT_TRANSFORM, 0]], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3]);
  enemy_data_init(obj_enemy_hinox, 9, 3.75, 1, 1, 6, [HIT_FUNCTION, HIT_NONE, HIT_NONE, HIT_NONE, HIT_NONE, 0, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION, HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5]);

  enemy_data_init(obj_enemy_beamos,             0, 2, 0, 0, 0, [0,                 0, 0, 0, 0, 0, 0,             0,               0,                 HIT_STONE, 0], [0, 0, 0, 0, 0, 0, 0, 3, 3, 3, 0, 0, 4]);
  enemy_data_init(obj_enemy_cannon,             0, 0, 0, 0, 0, [[HIT_FUNCTION, 0], 0, 0, 0, 0, 0, HIT_FIRE,      HIT_FREEZE,      [HIT_FUNCTION, 0], HIT_STONE, 0], [0, 0, 0, 0, 0, 1, 0, 1, 1, 1, 0, 1, 1]);
  enemy_data_init(obj_enemy_guru,               0, 0, 0, 0, 0, [0,                 0, 0, 0, 0, 0, [HIT_FIRE, 0], [HIT_FREEZE, 0], 0,                 0,         0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
  enemy_data_init(obj_enemy_guru_bar,           0, 0, 0, 0, 0, [0,                 0, 0, 0, 0, 0, 0,             0,               0,                 0,         0], [0, 0, 0, 0, 1, 0, 0, 1, 1, 2, 0, 1, 1]);
  enemy_data_init(obj_enemy_kyameron_emitter,   0, 0, 0, 0, 3, [0,                 0, 0, 0, 0, 0, 0,             0,               0,                 0,         0], [0, 0, 0, 0, 0, 2, 0, 0, 0, 2, 0, 0, 0]);
  enemy_data_init(obj_enemy_medusa,             0, 0, 0, 0, 0, [[HIT_FUNCTION, 0], 0, 0, 0, 0, 0, HIT_FIRE,      HIT_FREEZE,      [HIT_FUNCTION, 0], HIT_STONE, 0], [0, 0, 0, 0, 0, 0, 0, 2, 1, 1, 0, 1, 1]);
  enemy_data_init(obj_enemy_rolling_spike,      0, 2, 0, 0, 0, [0,                 0, 0, 0, 0, 0, 0,             0,               0,                 HIT_STONE, 0], [0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 1, 1]);
  enemy_data_init(obj_enemy_moving_spike_block, 0, 2, 0, 0, 0, [[HIT_FUNCTION, 0], 0, 0, 0, 0, 0, 0,             0,               [HIT_FUNCTION, 0], HIT_STONE, 0], [0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 1, 1]);

  enemy_data_init(obj_enemy_soldier_advanced, 0, 0, 1, 1, 4, [[HIT_FUNCTION, HIT_PUSH_BACK], 2, 2, HIT_STUN, HIT_STUN, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION, HIT_STONE, HIT_TRANSFORM], [0, 2, 3, 3, 2, 0, 0, 0, 0, 2, 0, 0, 5]);
  enemy_data_init(obj_enemy_soldier_simple,   0, 0, 1, 1, 3, [HIT_FUNCTION,                  2, 2, HIT_STUN, HIT_STUN, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION, HIT_STONE, HIT_TRANSFORM], [0, 3, 3, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
  enemy_data_init(obj_enemy_soldier_mace,     0, 0, 1, 1, 6, [HIT_FUNCTION,                  2, 2, HIT_NONE, HIT_NONE, BOMB_DAMAGE, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION, HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 2]);

  enemy_data_init(obj_enemy_chicken,      14, 0, 0, 0, 0, [HIT_FUNCTION, 1, 1, 1, 1, 1, HIT_FIRE, HIT_FREEZE, HIT_FUNCTION, HIT_STONE, HIT_TRANSFORM], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
  enemy_data_init(obj_enemy_foot_soldier, 14, 0, 0, 0, 0, [HIT_FUNCTION, 1, 1, 1, 1, 1, HIT_NONE, HIT_NONE,   HIT_FUNCTION, 0,         0],             [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
  enemy_data_init(obj_enemy_wallmaster,   14, 2, 0, 0, 0, [HIT_FUNCTION, 1, 1, 1, 1, 1, 1,        1,          HIT_FUNCTION, 1,         1],             [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);

  global.knock_back_colors = array_create(0);
  array_push(global.knock_back_colors, KNOCKBACK_RED, KNOCKBACK_RED, KNOCKBACK_GREEN, KNOCKBACK_GREEN, KNOCKBACK_INVERT, KNOCKBACK_INVERT, KNOCKBACK_BLUE, KNOCKBACK_BLUE, KNOCKBACK_BRIGHT, KNOCKBACK_BRIGHT, KNOCKBACK_INVERT, KNOCKBACK_INVERT, KNOCKBACK_RED, KNOCKBACK_RED, KNOCKBACK_GREEN, KNOCKBACK_GREEN, KNOCKBACK_INVERT, KNOCKBACK_INVERT, KNOCKBACK_BLUE, KNOCKBACK_BLUE, KNOCKBACK_BRIGHT, KNOCKBACK_BRIGHT, KNOCKBACK_INVERT, KNOCKBACK_INVERT);
  global.knock_back_color_frames = array_length(global.knock_back_colors);
}

/// @function enemy_data_init(_obj_index, _energy_index, _attack, _special_item, _item, _pack_points, _link_weapon_effects, _levels)
/// @desc Adds one enemy to global.enemy_data.
/// @param {Asset.GMObject} _obj_index Object to look up
/// @param {Real} _energy_index Row of the hits-to-kill table that sets the enemy's energy
/// @param {Real} _attack Attack points
/// @param {Real} _special_item Special item setting of the enemy
/// @param {Real} _item Item setting of the enemy
/// @param {Real} _pack_points Points the enemy uses up when a pack of enemies is picked
/// @param {Array} _link_weapon_effects Damage or hit effect per LINK_WEAPON_CLASS
/// @param {Array} _levels How often the enemy appears, per DUNGEON_LEVEL
function enemy_data_init(_obj_index, _energy_index, _attack, _special_item, _item, _pack_points, _link_weapon_effects, _levels) {
  global.enemy_data[_obj_index] = {};

  global.enemy_data[_obj_index][$ "energy_index"] = _energy_index;
  global.enemy_data[_obj_index][$ "attack"] = _attack;
  global.enemy_data[_obj_index][$ "special_item"] = _special_item;
  global.enemy_data[_obj_index][$ "item"] = _item;
  global.enemy_data[_obj_index][$ "pack_points"] = _pack_points;

  global.enemy_data[_obj_index][$ "link_weapon_effects"] = array_create(LINK_WEAPONS);
  for (var _weapon_index = 0; _weapon_index < LINK_WEAPONS; _weapon_index++) {
    global.enemy_data[_obj_index][$ "link_weapon_effects"][_weapon_index] = _link_weapon_effects[_weapon_index];
  }

  global.enemy_data[_obj_index][$ "levels"] = array_create(DUNGEON_LEVELS - 1);
  for (var _level_index = 0; _level_index < DUNGEON_LEVELS - 1; _level_index++) {
    global.enemy_data[_obj_index][$ "levels"][_level_index] = _levels[_level_index];
  }
}

/// @function enemies_init_hit_boxes()
/// @desc Fills global.enemy_hit_boxes: where each enemy has its area of A Link to the Past. Enemies that are not in
/// it use the collision mask of their sprite.
function enemies_init_hit_boxes() {
  global.enemy_hit_boxes = ds_map_create();

  //                 Object                        Y    Area
  enemy_hit_box_init(obj_boss_aghanim,             -22, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_boss_armos,               -21, ENEMY_HIT_BOX.BOSS);
  enemy_hit_box_init(obj_boss_lanmola,             -8,  ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_boss_moldorm,             -8,  ENEMY_HIT_BOX.BOSS);
  enemy_hit_box_init(obj_boss_moldorm_tail,        -8,  ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_armos,              -14, ENEMY_HIT_BOX.SOLDIER);
  enemy_hit_box_init(obj_enemy_bari,               -12, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_beamos,             -16, ENEMY_HIT_BOX.BODY_SMALL);
  enemy_hit_box_init(obj_enemy_bubble,             -6,  ENEMY_HIT_BOX.BODY_SMALL);
  enemy_hit_box_init(obj_enemy_buzz,               -8,  ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_buzz_blob,          -14, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_cannon,             -8,  ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_chicken,            -13, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_crab,               -13, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_delavant,           -8,  ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_eyegore,            -18, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_geldman,            -14, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_gibdo,              -14, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_goriya,             -14, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_guru,               -8,  ENEMY_HIT_BOX.FIRE_BAR);
  enemy_hit_box_init(obj_enemy_hardhat_beetle,     -15, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_helmasaur,          -9,  ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_hinox,              -14, ENEMY_HIT_BOX.LARGE);
  enemy_hit_box_init(obj_enemy_hoarder,            -12, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_hover,              -14, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_keese,              -11, ENEMY_HIT_BOX.BODY_SMALL);
  enemy_hit_box_init(obj_enemy_kodongo,            -13, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_kyameron_moving,    -8,  ENEMY_HIT_BOX.BODY_SMALL);
  enemy_hit_box_init(obj_enemy_leever,             -13, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_medusa,             -8,  ENEMY_HIT_BOX.BODY_SMALL);
  enemy_hit_box_init(obj_enemy_moldorm,            -8,  ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_moving_spike_block, -8,  ENEMY_HIT_BOX.BODY_SMALL);
  enemy_hit_box_init(obj_enemy_octorok,            -13, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_pikit,              -14, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_poe,                -14, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_popo,               -15, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_rat,                -8,  ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_ropa,               -14, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_rope,               -13, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_skeleton,           -13, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_snap_dragon,        -13, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_soldier_advanced,   -14, ENEMY_HIT_BOX.SOLDIER);
  enemy_hit_box_init(obj_enemy_soldier_mace,       -14, ENEMY_HIT_BOX.SOLDIER);
  enemy_hit_box_init(obj_enemy_soldier_simple,     -13, ENEMY_HIT_BOX.SOLDIER);
  enemy_hit_box_init(obj_enemy_soldier_slasher,    -14, ENEMY_HIT_BOX.SOLDIER);
  enemy_hit_box_init(obj_enemy_tektite,            -14, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_wallmaster,         -11, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_wizzrobe,           -13, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_zazak,              -13, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_zirro,              -14, ENEMY_HIT_BOX.BODY);
  enemy_hit_box_init(obj_enemy_zol,                -13, ENEMY_HIT_BOX.BODY_SMALL);
}

/// @function projectiles_init_hit_boxes()
/// @desc Fills global.projectile_hit_boxes: the areas of A Link to the Past for everything that is shot or thrown, by
/// enemies and by Link. What is not in it, like Aghanim's gravity ball, is not in the original and uses its mask.
function projectiles_init_hit_boxes() {
  global.projectile_hit_boxes = ds_map_create();

  //                      Object                    X   Y   W   H   Distance
  // Shot by enemies
  projectile_hit_box_init(obj_aghanim_energy_ball,  -6, -8, 12, 14);
  projectile_hit_box_init(obj_aghanim_new_blue_ball, -6, -8, 12, 14);
  projectile_hit_box_init(obj_beam,                 -2, -2, 4,  4);
  projectile_hit_box_init(obj_bone,                 -2, -2, 4,  4);
  projectile_hit_box_init(obj_boss_lanmola_rock,    -3, -3, 7,  3);
  projectile_hit_box_init(obj_enemy_fireball,       -7, -8, 14, 15);
  projectile_hit_box_init(obj_enemy_fireball2,      -2, -2, 4,  4,  4); // Only the front of the fireball hurts
  projectile_hit_box_init(obj_red_ball,             -2, -2, 4,  4);
  projectile_hit_box_init(obj_rock,                 -3, -3, 5,  5);

  // Shot or thrown by Link
  projectile_hit_box_init(obj_arrow,                -1, -1, 1,  1); // Only the tip
  projectile_hit_box_init(obj_boomerang,            -4, -4, 8,  8);
  projectile_hit_box_init(obj_bush,                 -8, -6, 15, 8);
  projectile_hit_box_init(obj_cane_beam,            -4, -4, 8,  8);
  projectile_hit_box_init(obj_hookshot,             -4, -4, 8,  8,  4);
  projectile_hit_box_init(obj_pot,                  -8, -4, 15, 8);
  projectile_hit_box_init(obj_rod_beam,             -4, -4, 8,  8);
}

/// @function projectile_hit_box_init(_obj_index, _x, _y, _w, _h, [_distance])
/// @desc Adds one projectile to global.projectile_hit_boxes.
/// @param {Asset.GMObject} _obj_index Object to look up
/// @param {Real} _x Left edge, from its origin
/// @param {Real} _y Top edge, from its origin
/// @param {Real} _w Width
/// @param {Real} _h Height
/// @param {Real} [_distance] How far to move the area in the direction that the projectile flies
function projectile_hit_box_init(_obj_index, _x, _y, _w, _h, _distance = 0) {
  global.projectile_hit_boxes[? _obj_index] = { x: _x, y: _y, w: _w, h: _h, distance: _distance };
}

/// @function enemy_hit_box_init(_obj_index, _offset_y, _hit_box)
/// @desc Adds one enemy to global.enemy_hit_boxes.
/// @param {Asset.GMObject} _obj_index Object to look up
/// @param {Real} _offset_y Top edge of the 16x16 pixels that the enemy stands on, from its origin
/// @param {Enum.ENEMY_HIT_BOX} _hit_box Size of the area
function enemy_hit_box_init(_obj_index, _offset_y, _hit_box) {
  global.enemy_hit_boxes[? _obj_index] = { offset_y: _offset_y, hit_box: _hit_box };
}
