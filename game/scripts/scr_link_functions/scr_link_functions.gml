// Feather disable GM2064

/// @function link_get_state_name(_state)
/// @desc Returns the name of a state, for debugging.
/// @param {Enum.LINK_STATE} _state State to name
/// @return {String} Name of the state
function link_get_state_name(_state) { // Temp, only used for debug text in Render obj

  switch (_state) {
    case LINK_STATE.IDLE:
      return "Idle";
    case LINK_STATE.STANDING:
      return "Standing";
    case LINK_STATE.WALKING:
      return "Walking";
    case LINK_STATE.HIT:
      return "Hit";
    case LINK_STATE.DEAD:
      return "Dead";
    case LINK_STATE.AUTO_MOVE:
      return "AutoMove";
    case LINK_STATE.SWORD:
      return "Sword";
    case LINK_STATE.SWORD_SPIN:
      return "Sword Spin";
    case LINK_STATE.BOW:
      return "Bow";
    case LINK_STATE.PICK_UP:
      return "PickUp";
    case LINK_STATE.PUT_DOWN:
      return "PutDown";
    case LINK_STATE.TREASURE_OPENING:
      return "TreasureOpening";
    case LINK_STATE.HOLDING_ITEM:
      return "HoldingItem";
    case LINK_STATE.THROWING:
      return "Throwing";
    case LINK_STATE.PUSHING:
      return "Pushing";
    case LINK_STATE.BOOMERANG:
      return "Boomerang";
    case LINK_STATE.HOOKSHOT:
      return "Hookshot";
    case LINK_STATE.ROD:
      return "Rod";
    case LINK_STATE.POWDER:
      return "Powder";
    case LINK_STATE.SHOCKED:
      return "Shocked";
    case LINK_STATE.WARPING:
      return "Warping";
    case LINK_STATE.FALLING:
      return "Falling";
    case LINK_STATE.FALLING_OVER_EDGE:
      return "FallingOverEdge";
    case LINK_STATE.DESCENDING:
      return "Descending";
    case LINK_STATE.INVENTORY:
      return "Inventory";
    case LINK_STATE.DIALOGUE:
      return "Dialogue";
    case LINK_STATE.VIDEO_GAME:
      return "VideoGame";
    case LINK_STATE.DASH:
      return "Dash";
    case LINK_STATE.DASH_BONK:
      return "DashBonk";
  }

  return "unknown";
}

/// @function dash_dust_draw_tile(_tile, _x, _y, _lighting)
/// @desc Draws one 8x8 tile of the dust of a dash.
/// @param {Enum.DASH_DUST_TILE} _tile Tile to draw
/// @param {Real} _x Left edge in room pixels
/// @param {Real} _y Top edge in room pixels
/// @param {Bool} _lighting True to apply the room's lighting
function dash_dust_draw_tile(_tile, _x, _y, _lighting) {
  pixel_render(_lighting, _lighting, false, noone, 0, false, 0);
  draw_sprite(spr_dash_dust, _tile, _x, _y);
  shader_reset();
}
