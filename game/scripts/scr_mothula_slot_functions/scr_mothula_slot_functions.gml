/// @function mothula_slot_create_reel()
/// @desc Creates the sprite of a slot machine reel, with all its symbols in a column.
function mothula_slot_create_reel() {
  var _mothula_slot_reel_surface = surface_create(48, global.mothula_slot_reel_h);

  surface_set_target(_mothula_slot_reel_surface);
  draw_clear_alpha(c_black, 0.0);

  for (var _reel_pos = 0; _reel_pos < global.mothula_slot_reel_symbol_count; _reel_pos++) {
    var _symbol = global.mothula_slot_reel_symbols[(_reel_pos * 2) + 1];
    var _symbol_pos = ((_reel_pos + 1) mod global.mothula_slot_reel_symbol_count) * 32;

    draw_sprite(spr_arcade_mothula_symbols, _symbol - 1, 0, _symbol_pos);
  }

  surface_reset_target();

  global.mothula_slot_reel_sprite = sprite_create_from_surface(_mothula_slot_reel_surface, 0, 0, 48, global.mothula_slot_reel_h, false, false, 0, 0);

  surface_free(_mothula_slot_reel_surface);
}
