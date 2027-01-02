/// @function poker_init_deck()
/// @desc Fills and shuffles the deck.
/// @self Id.Instance
function poker_init_deck() {
  ds_list_clear(deck);
  for (var i = 0; i < 52; i++) {
    ds_list_add(deck, i);
  }
  ds_list_shuffle(deck);
}

/// @function poker_pick_card(_hand_index)
/// @desc Takes the top card of the deck into the hand.
/// @self Id.Instance
/// @param {Real} _hand_index Place in the hand, from 0 to 4
function poker_pick_card(_hand_index) {
  hand[_hand_index] = deck[| 0];
  ds_list_delete(deck, 0);
}

/// @function poker_reset_held_cards()
/// @desc Releases every held card.
/// @self Id.Instance
function poker_reset_held_cards() {
  for (var i = 0; i < 5; i++) {
    held_cards[i] = false;
  }
}

/// @function poker_hand_value()
/// @desc Finds the best poker hand in the five cards.
/// @self Id.Instance
/// @return {Enum.POKER_HAND} The hand
function poker_hand_value() {
  card_values_list = ds_list_create();
  card_suits_list = ds_list_create();
  // first go throught each card in the hand and convert the value to real value(0-12), and also the suit(0-3, Heart, club, diamond, spade)
  for (var i = 0; i < 5; i++) {
    ds_list_add(card_values_list, hand[i] mod 13);
    ds_list_add(card_suits_list, hand[i] div 13);
  }

  ds_list_sort(card_values_list, true);
  ds_list_sort(card_suits_list, true);

  // Transfer list to array so we can destroy the list before returning a value
  for (var i = 0; i < 5; i++) {
    card_values[i] = card_values_list[| i];
    card_suits[i] = card_suits_list[| i];
  }
  ds_list_destroy(card_values_list);
  ds_list_destroy(card_suits_list);

  // straights
  if ((card_values[0] + 1 == card_values[1] && card_values[1] + 1 == card_values[2] && card_values[2] + 1 == card_values[3] && card_values[3] + 1 == card_values[4]) ||
    (card_values[0] == 0 && card_values[1] == 1 && card_values[2] == 2 && card_values[3] == 3 && card_values[4] == 12)) { // Special case for 2,3,4,5,A since A is either a 1 or 13

    // Straight flush
    if (card_suits[0] == card_suits[1] && card_suits[1] == card_suits[2] && card_suits[2] == card_suits[3] && card_suits[3] == card_suits[4]) {
      // Royal flush
      if (card_values[0] == 8 && card_values[1] == 9 && card_values[2] == 10 && card_values[3] == 11 && card_values[4] == 12) {
        return POKER_HAND.ROYAL;
      }

      return POKER_HAND.STRAIGHT_FLUSH;
    }

    return POKER_HAND.STRAIGHT;
  }

  // Four of a kind
  if ((card_values[0] == card_values[1] && card_values[1] == card_values[2] && card_values[2] == card_values[3]) ||
    (card_values[1] == card_values[2] && card_values[2] == card_values[3] && card_values[3] == card_values[4])) {
    return POKER_HAND.FOUR;
  }

  // Full house
  if ((card_values[0] == card_values[1] && card_values[1] == card_values[2] && card_values[3] == card_values[4] && card_values[3] != card_values[0] && card_values[4] != card_values[0]) ||
    (card_values[0] == card_values[1] && card_values[2] == card_values[3] && card_values[3] == card_values[4] && card_values[0] != card_values[2] && card_values[1] != card_values[2])) {
    return POKER_HAND.FULL_HOUSE;
  }

  // flush
  if (card_suits[0] == card_suits[1] && card_suits[1] == card_suits[2] && card_suits[2] == card_suits[3] && card_suits[3] == card_suits[4]) {
    return POKER_HAND.FLUSH;
  }

  // Three of a kind
  if ((card_values[0] == card_values[1] && card_values[1] == card_values[2] && card_values[3] != card_values[0] && card_values[3] != card_values[4]) ||
    (card_values[1] == card_values[2] && card_values[2] == card_values[3] && card_values[0] != card_values[1] && card_values[0] != card_values[4]) ||
    (card_values[2] == card_values[3] && card_values[3] == card_values[4] && card_values[0] != card_values[2] && card_values[0] != card_values[1])) {
    return POKER_HAND.THREE;
  }

  // 2 Pairs
  if ((card_values[0] == card_values[1] && card_values[2] == card_values[3] && card_values[4] != card_values[0] && card_values[4] != card_values[2]) ||
    (card_values[0] == card_values[1] && card_values[3] == card_values[4] && card_values[2] != card_values[0] && card_values[2] != card_values[3]) ||
    (card_values[1] == card_values[2] && card_values[3] == card_values[4] && card_values[0] != card_values[1] && card_values[0] != card_values[3])) {
    return POKER_HAND.TWO_PAIR;
  }

  // 1 Pairs
  if ((card_values[0] == card_values[1] && card_values[0] >= 9) ||
    (card_values[1] == card_values[2] && card_values[1] >= 9) ||
    (card_values[2] == card_values[3] && card_values[2] >= 9) ||
    (card_values[3] == card_values[4] && card_values[3] >= 9)) {
    return POKER_HAND.PAIR;
  }
}

/// @function poker_get_win_amount()
/// @desc Returns how much the current hand pays for the current bet.
/// @self Id.Instance
/// @return {Real} The payout
function poker_get_win_amount() {
  return win_mul[current_hand] * (bet + 1);
}

/// @function poker_move_card_to_front(_card_index)
/// @desc Moves a card to the top of the deck, for testing.
/// @self Id.Instance
/// @param {Real} _card_index Card to move, from poker_card_index
function poker_move_card_to_front(_card_index) {
  // For testing purposes
  var _deck_index = ds_list_find_index(deck, _card_index);
  ds_list_delete(deck, _deck_index);
  ds_list_insert(deck, 0, _card_index);
}
