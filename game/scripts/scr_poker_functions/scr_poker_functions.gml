/// @function poker_hand_string(_hand_index)
/// @desc Returns the name of a poker hand.
/// @param {Enum.POKER_HAND} _hand_index Hand to name
/// @return {String} The name, or "" for a losing hand
function poker_hand_string(_hand_index) {
  switch (_hand_index) {
    case POKER_HAND.PAIR:
      return text_get("arcade.poker.jacks_or_better");
    case POKER_HAND.TWO_PAIR:
      return text_get("arcade.poker.2_pairs");
    case POKER_HAND.THREE:
      return text_get("arcade.poker.3_of_a_kind");
    case POKER_HAND.STRAIGHT:
      return text_get("arcade.poker.straight");
    case POKER_HAND.FLUSH:
      return text_get("arcade.poker.flush");
    case POKER_HAND.FULL_HOUSE:
      return text_get("arcade.poker.full_house");
    case POKER_HAND.FOUR:
      return text_get("arcade.poker.four_of_a_kind");
    case POKER_HAND.STRAIGHT_FLUSH:
      return text_get("arcade.poker.straight_flush");
    case POKER_HAND.ROYAL:
      return text_get("arcade.poker.royal_flush");
  }
  return "";
}

/// @function poker_card_index(_number, _suit)
/// @desc Returns the index of a card in the deck.
/// @param {Real} _number Value of the card, from 0 (two) to 12 (ace)
/// @param {Enum.POKER_SUIT} _suit Suit of the card
/// @return {Real} Index from 0 to 51
function poker_card_index(_number, _suit) {
  return (_suit * 13) + _number;
}

/// @function poker_real_value_to_index(_real_value)
/// @desc Converts the value of a card (2 to 14) to the value used by the deck (0 to 12).
/// @param {Real} _real_value Value from 2 to 14, where 14 is the ace
/// @return {Real} Value from 0 to 12
function poker_real_value_to_index(_real_value) {
  return _real_value - 2;
}
