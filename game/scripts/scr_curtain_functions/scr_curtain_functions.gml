// Feather disable GM2064

/// @function curtain_reveal(_inst)
/// @desc Opens a curtain, playing the secret sound if a door was behind it.
/// @param {Id.Instance} _inst Curtain to open
function curtain_reveal(_inst) {
  if (!_inst.revealed) {
    _inst.revealed = true;
    audio_play_sound_stopall(snd_curtain);
    if (_inst.door_inst != noone)
      audio_play_sound_stopall(snd_secret);
  }
}

/// @function level_curtain_type(_level)
/// @desc Returns the curtain style of a level.
/// @param {Enum.DUNGEON_LEVEL} _level Dungeon level to look up
/// @return {Enum.CURTAIN_TYPE} The style, or -1 if the level has none
function level_curtain_type(_level) {
  // Returns curtain type for level, -1 if no curtains are used
  switch (_level) {
    case DUNGEON_LEVEL.CASTLE:
    case DUNGEON_LEVEL.CASTLE_JAILS:
    case DUNGEON_LEVEL.AGHANIM1:
      return CURTAIN_TYPE.CURTAIN;

    case DUNGEON_LEVEL.SEWERS:
    case DUNGEON_LEVEL.RUINS:
      return CURTAIN_TYPE.VINES;
  }

  return -1;
}
