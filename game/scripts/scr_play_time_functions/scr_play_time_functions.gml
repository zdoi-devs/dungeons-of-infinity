/// @function time_str(_time)
/// @desc Formats a time for display.
/// @param {Real} _time Time in microseconds
/// @return {String} The formatted time
function time_str(_time) {
  // Returns formatted time string where _time is in milliseconds

  _time = (_time) / 1000000;

  var _m_secs = floor(frac(_time) * 100);
  var _secs = floor(_time mod 60);
  var _mins = floor(_time / 60) mod 60;
  var _hours = floor(_time / 3600);

  var _show_hours = (_hours > 0);
  var _show_mins = (_mins > 0 || _show_hours);
  var _min_score_text = _show_hours;
  var _sec_score_text = _show_mins;

  var _time_str = "";

  if (_show_hours)
    _time_str += (string(_hours) + ":");

  if (_show_mins) {
    if (_min_score_text) {
      _time_str += (score_text(_mins, 2) + ":");
    } else {
      _time_str += (string(_mins) + ":");
    }
  }

  if (_sec_score_text) {
    _time_str += (score_text(_secs, 2));
  } else {
    _time_str += (string(_secs));
  }

  _time_str += ("." + score_text(_m_secs, 2));

  return _time_str;
}

/// @function time_playing_start()
/// @desc Starts the play time clock from zero.
function time_playing_start() {
  global.time_playing_total_end = 0;
  global.time_playing_total_saved = 0;
  global.time_paused_total = 0;
  global.time_playing_start = get_timer();
}

/// @function time_playing_total()
/// @desc Returns the play time of this run, without pauses.
/// @return {Real} Time in microseconds
function time_playing_total() {
  return get_timer() - global.time_playing_start - global.time_paused_total + global.time_playing_total_saved;
}

/// @function time_pause_start()
/// @desc Stops the play time clock.
function time_pause_start() {
  global.time_paused_start = get_timer();
}

/// @function time_pause_end()
/// @desc Resumes the play time clock.
function time_pause_end() {
  if (global.time_paused_start == -1)
    exit; // Pause wasn't started so exit

  var _pause_time = get_timer() - global.time_paused_start;
  global.time_paused_total += _pause_time;

  global.time_paused_start = -1;
}
