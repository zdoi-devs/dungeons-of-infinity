// Feather disable GM2064

/// @function crystal_create_light(_inst)
/// @desc Adds a light to a crystal switch.
/// @param {Id.Instance} _inst Crystal switch
function crystal_create_light(_inst) {
  with (_inst) {
    light_id = lighting_create_light(room_index, x, y - 8, 0.9, red_color);
    crystal_update_light_color();
  }
}

/// @function switch_block_set_walls(_sb_inst)
/// @desc Makes the walls of a switch block solid or open, depending on whether the block is raised.
/// @param {Id.Instance} _sb_inst Switch block
function switch_block_set_walls(_sb_inst) {
  if (_sb_inst.segment_l_wall != noone) {
    _sb_inst.segment_l_wall.block_link = _sb_inst.raised;
    _sb_inst.segment_l_wall.block_link_carry = _sb_inst.raised;
    _sb_inst.segment_l_wall.block_enemies = _sb_inst.raised;
  }
  if (_sb_inst.segment_r_wall != noone) {
    _sb_inst.segment_r_wall.block_link = _sb_inst.raised;
    _sb_inst.segment_r_wall.block_link_carry = _sb_inst.raised;
    _sb_inst.segment_r_wall.block_enemies = _sb_inst.raised;
  }
  if (_sb_inst.segment_t_wall != noone) {
    _sb_inst.segment_t_wall.block_link = _sb_inst.raised;
    _sb_inst.segment_t_wall.block_link_carry = _sb_inst.raised;
    _sb_inst.segment_t_wall.block_enemies = _sb_inst.raised;
  }
  if (_sb_inst.segment_b_wall != noone) {
    _sb_inst.segment_b_wall.block_link = _sb_inst.raised;
    _sb_inst.segment_b_wall.block_link_carry = _sb_inst.raised;
    _sb_inst.segment_b_wall.block_enemies = _sb_inst.raised;
  }
}
