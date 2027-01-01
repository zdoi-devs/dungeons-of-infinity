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
#macro LIGHTING_FADE_FRAMES 16 // Length of each fade between rooms
#macro LIGHTING_CONE_SIZE 96 // Width and height of the cone of Link's lamp
#macro LIGHTING_CONE_EDGE_DARKNESS 6 // The outer part of the cone is a bit darker
global.lighting_torch_darkness = [LIGHTING_DARKNESS_MAX, 8, 4, 0]; // By number of lit torches in the room
#macro LIGHTING_TORCH_MAX_DISTANCE 4 // Torches go out if Link is more rooms away than this
global.lighting_torch_burn_frames = [300, 600]; // How long a torch burns, by lamp

enum MOSAIC_TYPE {
  WARP,
  SHOCK,
  SICK
}
