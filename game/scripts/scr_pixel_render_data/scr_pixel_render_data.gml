#macro MAX_ROOM_LIGHTS 48

// Lights never get weaker than this, no matter how far away they are. The pixel render shader has the same value as
// BaseLightIntensity
#macro LIGHTING_MIN_INTENSITY 0.0185
#macro LIGHTING_REACH 61 // Pixels per radius from which on a light only has that minimum
#macro LIGHTING_VIEW_MARGIN 32 // Pixels around the camera that count as on screen, because it can shake
#macro LIGHTING_VIEW_W (CAM_W + (LIGHTING_VIEW_MARGIN * 2)) // Size of that area
#macro LIGHTING_VIEW_H (CAM_H + (LIGHTING_VIEW_MARGIN * 2))

// ALttP Lighting QoL option: a darkness is subtracted from the colors of the whole room. All values are the ones of the
// original, which has 32 shades per color
#macro LIGHTING_DARKNESS_MAX 31 // Solid black
#macro LIGHTING_CONE_SIZE 96 // Width and height of the cone of Link's lamp
#macro LIGHTING_CONE_EDGE_DARKNESS 6 // The outer part of the cone is a bit darker
// By number of lit torches in the room. Its minimum below counts as that many more
global.lighting_torch_darkness = [LIGHTING_DARKNESS_MAX, 8, 4, 0];
#macro LIGHTING_STAR_TORCHES 1 // While Link has the star, every room is at least as bright as with this many lit torches
#macro LIGHTING_ARCADE_TORCHES 1 // The same for the arcade of the village, with or without the star

// Rooms of the dwarven village that are at least as bright as with this many lit torches, by position of their upper left
// corner in the grid. The torches of the room with the shops never go out, and do not make it any brighter
global.lighting_mines_rooms = [
  { grid_x: 6, grid_y: 0, torches: 1, is_always_lit: false }, // Entrance
  { grid_x: 5, grid_y: 2, torches: 1, is_always_lit: false }, // Large room below it
  { grid_x: 3, grid_y: 2, torches: 1, is_always_lit: true }, // Shops
  { grid_x: 3, grid_y: 0, torches: 1, is_always_lit: false }, // Great fairy
  { grid_x: 7, grid_y: 1, torches: 1, is_always_lit: false }, // Zora
  { grid_x: 5, grid_y: 4, torches: 1, is_always_lit: false } // Exit with the kinstone
];

// With this lamp or a better one, a lit torch in an adjacent room makes a dark room brighter. Not from the original
#macro LIGHTING_NEIGHBOR_LAMP 1
#macro LIGHTING_NEIGHBOR_TORCHES 1 // By as much as this many lit torches

#macro LIGHTING_TORCH_MAX_DISTANCE 4 // Torches go out if Link is more rooms away than this
global.lighting_torch_burn_frames = [480, 840]; // How long a torch burns, by lamp (8 and 14 seconds). Not from the original

// Fade to black and back between levels
#macro LEVEL_FADE_FRAMES 32 // Length of each of the two
#macro LEVEL_FADE_STEPS 16 // How many times the brightness changes in each

enum MOSAIC_TYPE {
  WARP,
  SHOCK,
  SICK
}
