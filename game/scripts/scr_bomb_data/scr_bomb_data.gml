#macro BOMB_IGNITE_DELAY 50 // When placing a bomb down
#macro BOMB_IGNITE_DELAY_QUICK 40 // When throwing, it will ignite quicker
#macro BOMB_IGNITE_DELAY_WAND 30

// How the bombs of A Link to the Past blow Link away, with the "ALttP Bombs" option. In pixels and frames

#macro ALTTP_BLAST_SIZE_ENEMIES 24 // The same for enemies
#macro ALTTP_BLAST_SIZE 16 // From the middle of the explosion to each side of the square that hits Link
#macro ALTTP_BLAST_DISTANCE_STEP 4 // Pixels for each entry of global.alttp_blasts
#macro ALTTP_BLAST_GRAVITY 0.125
#macro ALTTP_BLAST_BOUNCES 3 // Times Link bounces off the floor before he stays on it

// How hard the blast is, by Link's distance. The speed is in 1/16 pixels per frame, like enemy_steer needs it
var _close = { speed: 32, z_speed: 1, frames: 32 };
var _middle = { speed: 28, z_speed: 0.75, frames: 24 };
var _middle_low = { speed: 28, z_speed: 0.5, frames: 24 };
var _far = { speed: 24, z_speed: 0.5, frames: 16 };
global.alttp_blasts = [
  _close, _close, _close, _close, _close, _close,
  _middle, _middle, _middle, _middle, _middle_low, _middle_low,
  _far, _far, _far, _far
];
