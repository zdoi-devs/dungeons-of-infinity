#macro MAX_ROOM_LIGHTS 48

// Lights never get weaker than this, no matter how far away they are. The pixel render shader has the same value as
// BaseLightIntensity
#macro LIGHTING_MIN_INTENSITY 0.0185
#macro LIGHTING_REACH 61 // Pixels per radius from which on a light only has that minimum
#macro LIGHTING_VIEW_MARGIN 32 // Pixels around the camera that count as on screen, because it can shake
#macro LIGHTING_VIEW_W (CAM_W + (LIGHTING_VIEW_MARGIN * 2)) // Size of that area
#macro LIGHTING_VIEW_H (CAM_H + (LIGHTING_VIEW_MARGIN * 2))

// ALttP Lighting QoL option: lights are holes in a black mask over the room. Sizes are in pixels
#macro LIGHTING_HOLE_SCALE 30 // Pixels per radius
#macro LIGHTING_HOLE_RADIUS_MAX 96
#macro LIGHTING_HOLE_MIN_RGB 0.1 // Lights darker than this have no hole
#macro LIGHTING_FLICKER_TIME 8 // Frames that each size is shown
#macro LIGHTING_FLICKER_AMOUNT 0.06 // Part of the radius that a flickering light grows and shrinks by
#macro LIGHTING_CONE_BACK 24 // Radius of the light around Link himself
#macro LIGHTING_CONE_START 16 // Half of the width where the cone starts
#macro LIGHTING_CONE_SLOPE 0.5 // How much each side gets wider per pixel
#macro LIGHTING_CONE_LENGTH 80 // How far the first lamp shines
#macro LIGHTING_CONE_LENGTH_UPGRADE 32 // How much further each better lamp shines
global.lighting_flicker_sizes = [-1, 0, 1, 0]; // Shrunk, normal, grown, normal

enum MOSAIC_TYPE {
  WARP,
  SHOCK,
  SICK
}
