#macro MAX_ROOM_LIGHTS 48

// Lights never get weaker than this, no matter how far away they are. The pixel render shader has the same value as
// BaseLightIntensity
#macro LIGHTING_MIN_INTENSITY 0.0185
#macro LIGHTING_REACH 61 // Pixels per radius from which on a light only has that minimum
#macro LIGHTING_VIEW_MARGIN 32 // Pixels around the camera that count as on screen, because it can shake
#macro LIGHTING_VIEW_W (CAM_W + (LIGHTING_VIEW_MARGIN * 2)) // Size of that area
#macro LIGHTING_VIEW_H (CAM_H + (LIGHTING_VIEW_MARGIN * 2))

enum MOSAIC_TYPE {
  WARP,
  SHOCK,
  SICK
}
