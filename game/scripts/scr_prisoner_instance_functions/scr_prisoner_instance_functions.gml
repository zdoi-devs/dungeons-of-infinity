/// @function prisoner_get_main_state_for_index()
/// @desc Returns the state a prisoner is normally in.
/// @self Id.Instance
/// @return {Enum.PRISONER_STATE} Sitting or walking
function prisoner_get_main_state_for_index() {
  return (Index > 2 ? PRISONER_STATE.SITTING : PRISONER_STATE.WALKING);
}
