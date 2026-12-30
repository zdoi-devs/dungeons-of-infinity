enum RUPEE_GROUP_SIZE {
  _1X1,
  _5X5,
  _3X7
}

/// @function rupee_patterns_init()
/// @desc Fills the table of patterns that groups of rupees are laid out in.
/// @self Id.Instance
function rupee_patterns_init() {
  global.rupee_pattern_size_id[1][1] = RUPEE_GROUP_SIZE._1X1;
  global.rupee_pattern_size_id[5][5] = RUPEE_GROUP_SIZE._5X5;
  global.rupee_pattern_size_id[3][7] = RUPEE_GROUP_SIZE._3X7;

  var i = 0;

  global.rupee_patterns[RUPEE_GROUP_SIZE._1X1, 0] = ["0"];

  // Some patterns are duplicated to increase odds of getting that pattern.

  #region 5x5

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    ".000.",
    "00000",
    "00000",
    "00000",
    ".000."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    "00000",
    "00000",
    "00000",
    "00000",
    "00000"];

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    ".000.",
    ".000.",
    ".000.",
    ".000.",
    ".000."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    ".....",
    "00000",
    "00000",
    "00000",
    "....."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    ".....",
    ".000.",
    ".000.",
    ".000.",
    "....."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    ".....",
    ".000.",
    ".000.",
    ".000.",
    "....."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    ".....",
    ".000.",
    ".000.",
    ".000.",
    "....."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    "0.0.0",
    ".0.0.",
    "0.0.0",
    ".0.0.",
    "0.0.0"];

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    ".0.0.",
    "0.0.0",
    ".0.0.",
    "0.0.0",
    ".0.0."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    "..0..",
    "..0..",
    "00000",
    "..0..",
    "..0.."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    "0.0.0",
    ".000.",
    "00000",
    ".000.",
    "0.0.0"];

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    "0.0.0",
    "0.0.0",
    "0.0.0",
    "0.0.0",
    "0.0.0"];

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    "00000",
    ".....",
    "00000",
    ".....",
    "00000"];

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    "00000",
    ".000.",
    "00000",
    ".000.",
    "00000"];

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    "0.0.0",
    "00000",
    "00000",
    "00000",
    "0.0.0"];

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    ".....",
    ".000.",
    "00000",
    ".000.",
    "....."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    ".....",
    ".000.",
    "00000",
    ".000.",
    "....."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    ".....",
    ".000.",
    "00000",
    ".000.",
    "....."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    "..0..",
    ".000.",
    ".000.",
    ".000.",
    "..0.."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    "..0..",
    ".000.",
    ".000.",
    ".000.",
    "..0.."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    "..0..",
    ".000.",
    ".000.",
    ".000.",
    "..0.."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    ".000.",
    "00000",
    ".000.",
    "00000",
    ".000."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    "0...0",
    "00000",
    ".000.",
    "00000",
    "0...0"];

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    ".....",
    "00000",
    ".000.",
    "00000",
    "....."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._5X5, i++] = [
    "0...0",
    ".000.",
    ".000.",
    ".000.",
    "0...0"];

  #endregion

  #region 3x7

  i = 0;
  global.rupee_patterns[RUPEE_GROUP_SIZE._3X7, i++] = [
    ".0.",
    "000",
    "000",
    "000",
    "000",
    "000",
    ".0."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._3X7, i++] = [
    "000",
    "000",
    "000",
    "000",
    "000",
    "000",
    "000"];

  global.rupee_patterns[RUPEE_GROUP_SIZE._3X7, i++] = [
    "0.0",
    "0.0",
    "0.0",
    "0.0",
    "0.0",
    "0.0",
    "0.0"];

  global.rupee_patterns[RUPEE_GROUP_SIZE._3X7, i++] = [
    "0.0",
    ".0.",
    "0.0",
    ".0.",
    "0.0",
    ".0.",
    "0.0"];

  global.rupee_patterns[RUPEE_GROUP_SIZE._3X7, i++] = [
    ".0.",
    "0.0",
    ".0.",
    "0.0",
    ".0.",
    "0.0",
    ".0."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._3X7, i++] = [
    "...",
    "000",
    "000",
    "000",
    "000",
    "000",
    "..."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._3X7, i++] = [
    "...",
    ".0.",
    "000",
    "000",
    "000",
    ".0.",
    "..."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._3X7, i++] = [
    "...",
    ".0.",
    "000",
    "000",
    "000",
    ".0.",
    "..."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._3X7, i++] = [
    "...",
    ".0.",
    "000",
    "000",
    "000",
    ".0.",
    "..."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._3X7, i++] = [
    "000",
    "000",
    "...",
    "...",
    "...",
    "000",
    "000"];

  global.rupee_patterns[RUPEE_GROUP_SIZE._3X7, i++] = [
    ".0.",
    "000",
    ".0.",
    "...",
    ".0.",
    "000",
    ".0."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._3X7, i++] = [
    ".0.",
    ".0.",
    ".0.",
    ".0.",
    ".0.",
    ".0.",
    ".0."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._3X7, i++] = [
    "000",
    "...",
    "000",
    "...",
    "000",
    "...",
    "000"];

  global.rupee_patterns[RUPEE_GROUP_SIZE._3X7, i++] = [
    "...",
    "000",
    "...",
    "000",
    "...",
    "000",
    "..."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._3X7, i++] = [
    "...",
    "000",
    "...",
    "000",
    "...",
    "000",
    "..."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._3X7, i++] = [
    "...",
    "...",
    "000",
    "000",
    "000",
    "...",
    "..."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._3X7, i++] = [
    "...",
    "...",
    "000",
    "000",
    "000",
    "...",
    "..."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._3X7, i++] = [
    ".0.",
    ".0.",
    ".0.",
    "000",
    ".0.",
    ".0.",
    ".0."];

  global.rupee_patterns[RUPEE_GROUP_SIZE._3X7, i++] = [
    ".0.",
    ".0.",
    ".0.",
    "000",
    ".0.",
    ".0.",
    ".0."];

  #endregion
}
