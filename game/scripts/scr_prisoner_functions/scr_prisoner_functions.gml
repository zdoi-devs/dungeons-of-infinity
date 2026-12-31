/// @function reset_unused_prisoner_list()
/// @desc Refills and shuffles the list of prisoners that have not appeared yet.
function reset_unused_prisoner_list() {
  // Add 0 to PRISONER_IDS - 1, then shuffle. When picking a prisoner, use the first index from this list then delete it so it doesn't get used twice.
  // Add the letter prisoner in slot 0 only after the rest have been added and shuffled. This way, the letter prisoner should always appear
  ds_list_clear(global.unused_prisoners);
  for (var i = 1; i < PRISONER_IDS; i++) {
    ds_list_add(global.unused_prisoners, i);
  }
  ds_list_shuffle(global.unused_prisoners);
  ds_list_insert(global.unused_prisoners, 0, PRISONER.LETTER);
}
