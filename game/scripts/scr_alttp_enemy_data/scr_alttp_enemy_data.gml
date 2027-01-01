// Enemies that can be like in A Link to the Past, in the order of the menu and of global.alttp_enemies
enum ALTTP_ENEMY {
  LANMOLAS,
  MOLDORM,
  MINI_MOLDORMS,
  BEAMOS,
  BUBBLES,
  KEESE,
  BARIS,
  HELMASAURS,
  HARDHAT_BEETLES,
  HOARDERS,
  GURU_BARS,
  BUZZ,
  CANNONS,
  CRABS,
  ARMOS,
  POPOS,
  MIMICS
}

// What is turned on for each enemy. "visuals" is how it looks and sounds, and "logic" is how it moves, attacks and
// dies. An enemy without one of these fields has nothing to choose there.
// alttp_enemies_load() and alttp_enemies_save() keep them in options.ini, where the name of the field follows the
// key, such as ALttPKeeseVisuals. To add an enemy, add it here and to the enum, and its keys to options.ini.
// text.xlsx needs its label, and the descriptions as <label>.visuals.info and <label>.logic.info.
global.alttp_enemies = [
  { label: "menu.qol.alttp_lanmolas", key: "ALttPLanmolas", visuals: false, logic: false },
  { label: "menu.qol.alttp_moldorm", key: "ALttPMoldorm", visuals: false, logic: false },
  { label: "menu.qol.alttp_mini_moldorms", key: "ALttPMiniMoldorms", visuals: false, logic: false },
  { label: "menu.qol.alttp_beamos", key: "ALttPBeamos", visuals: false, logic: false },
  { label: "menu.qol.alttp_bubbles", key: "ALttPBubbles", visuals: false },
  { label: "menu.qol.alttp_keese", key: "ALttPKeese", visuals: false, logic: false },
  { label: "menu.qol.alttp_baris", key: "ALttPBaris", visuals: false, logic: false },
  { label: "menu.qol.alttp_helmasaurs", key: "ALttPHelmasaurs", visuals: false, logic: false },
  { label: "menu.qol.alttp_hardhat_beetles", key: "ALttPHardhatBeetles", visuals: false, logic: false },
  { label: "menu.qol.alttp_hoarders", key: "ALttPHoarders", visuals: false, logic: false },
  { label: "menu.qol.alttp_guru_bars", key: "ALttPGuruBars", visuals: false, logic: false },
  { label: "menu.qol.alttp_buzz", key: "ALttPBuzz", visuals: false, logic: false },
  { label: "menu.qol.alttp_cannons", key: "ALttPCannons", logic: false },
  { label: "menu.qol.alttp_crabs", key: "ALttPCrabs", visuals: false, logic: false },
  { label: "menu.qol.alttp_armos", key: "ALttPArmos", visuals: false, logic: false },
  { label: "menu.qol.alttp_popos", key: "ALttPPopos", visuals: false, logic: false },
  { label: "menu.qol.alttp_mimics", key: "ALttPMimics", logic: false }
];

// Fields above for each column of the menu, and how their keys in options.ini end
global.alttp_enemy_fields = ["visuals", "logic"];
global.alttp_enemy_key_ends = ["Visuals", "Logic"];

// The object of each enemy that has the variable alttp_visuals
global.alttp_enemy_objects = [];
global.alttp_enemy_objects[ALTTP_ENEMY.LANMOLAS] = obj_boss_lanmola_c;
global.alttp_enemy_objects[ALTTP_ENEMY.MOLDORM] = obj_boss_moldorm;
global.alttp_enemy_objects[ALTTP_ENEMY.MINI_MOLDORMS] = obj_enemy_moldorm;
global.alttp_enemy_objects[ALTTP_ENEMY.BEAMOS] = obj_enemy_beamos;
global.alttp_enemy_objects[ALTTP_ENEMY.BUBBLES] = obj_enemy_bubble;
global.alttp_enemy_objects[ALTTP_ENEMY.KEESE] = obj_enemy_keese;
global.alttp_enemy_objects[ALTTP_ENEMY.BARIS] = obj_enemy_bari;
global.alttp_enemy_objects[ALTTP_ENEMY.HELMASAURS] = obj_enemy_helmasaur;
global.alttp_enemy_objects[ALTTP_ENEMY.HARDHAT_BEETLES] = obj_enemy_hardhat_beetle;
global.alttp_enemy_objects[ALTTP_ENEMY.HOARDERS] = obj_enemy_hoarder;
global.alttp_enemy_objects[ALTTP_ENEMY.GURU_BARS] = obj_enemy_guru_bar;
global.alttp_enemy_objects[ALTTP_ENEMY.BUZZ] = obj_enemy_buzz;
global.alttp_enemy_objects[ALTTP_ENEMY.CRABS] = obj_enemy_crab;
global.alttp_enemy_objects[ALTTP_ENEMY.ARMOS] = obj_boss_armos_c;
global.alttp_enemy_objects[ALTTP_ENEMY.POPOS] = obj_enemy_popo;
