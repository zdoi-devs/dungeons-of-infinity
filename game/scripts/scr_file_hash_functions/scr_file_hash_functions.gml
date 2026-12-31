/// @function hash_file_chunked(_path, [_chunk_size])
/// @desc Hashes a file piece by piece, so large files do not have to fit in memory.
/// @param {String} _path File to hash
/// @param {Real} [_chunk_size] Bytes to read at a time
/// @return {String} The hash, or "" if the file does not exist
function hash_file_chunked(_path, _chunk_size = 4 * 1024 * 1024) {
  if (!file_exists(_path))
    return "";

  var _f = file_bin_open(_path, 0);
  var _size = file_bin_size(_f);
  file_bin_close(_f);

  var _buf = buffer_create(_chunk_size, buffer_fixed, 1);
  var _state = "init";
  var _off = 0;

  while (_off < _size) {
    var _len = min(_chunk_size, _size - _off);
    buffer_load_partial(_buf, _path, _off, _len, 0);
    // Fold each chunk's hash into a running state
    _state = sha1_string_utf8(_state + buffer_sha1(_buf, 0, _len));
    _off += _len;
  }

  buffer_delete(_buf);
  return _state;
}

/// @function hash_to_pixel_column(_hash, _height)
/// @desc Turns a hash into a one pixel wide sprite whose colors encode it, used to stamp the run onto the
/// screen.
/// @param {String} _hash Hash as a hex string
/// @param {Real} _height Height of the column in pixels
/// @return {Asset.GMSprite} The new sprite; delete it after use
function hash_to_pixel_column(_hash, _height) {
  var _bytes = buffer_create(_height * 4, buffer_fixed, 1);
  var _stream = [];
  var _block = 0;

  while (array_length(_stream) < _height * 3) {
    var _h = sha1_string_utf8(_hash + string(_block));
    for (var i = 0; i < 20; i++)
      array_push(_stream, hex_byte(_h, i * 2 + 1));
    _block++;
  }

  for (var _p = 0; _p < _height; _p++) {
    buffer_write(_bytes, buffer_u8, _stream[_p * 3 + 0]); // R
    buffer_write(_bytes, buffer_u8, _stream[_p * 3 + 1]); // G
    buffer_write(_bytes, buffer_u8, _stream[_p * 3 + 2]); // B
    buffer_write(_bytes, buffer_u8, 255); // A
  }

  var _surf = surface_create(1, _height);
  buffer_set_surface(_bytes, _surf, 0);
  var _spr = sprite_create_from_surface(_surf, 0, 0, 1, _height, false, false, 0, 0);

  surface_free(_surf);
  buffer_delete(_bytes);
  return _spr;
}

/// @function hash_with_values(_file_hash, _values)
/// @desc Combines a file hash with run values into a new hash.
/// @param {String} _file_hash Hash to start from
/// @param {Array} _values Values to mix in
/// @return {String} The combined hash
function hash_with_values(_file_hash, _values) {
  var _s = _file_hash;
  for (var i = 0; i < array_length(_values); i++) {
    _s += "|" + string(i) + "=" + string(_values[i]);
  }
  return sha1_string_utf8(_s);
}

/// @function hash_files(_paths)
/// @desc Hashes several files into one hash. The order of the files matters.
/// @param {Array} _paths Paths of the files
/// @return {String} The hash, or "" if a file is missing
function hash_files(_paths) {
  var _combined = "";

  for (var i = 0; i < array_length(_paths); i++) {
    var _h = hash_file_chunked(_paths[i]);
    if (_h == "") {
      show_debug_message("Missing file: " + _paths[i]);
      return "";
    }
    show_debug_message(_paths[i] + " -> " + _h);
    // Index included so the order of the files matters
    _combined += string(i) + ":" + _h + ";";
  }

  return sha1_string_utf8(_combined);
}

/// @function fill_pixel_buffer(_buf, _hash, _count)
/// @desc Fills a pixel buffer with opaque colors taken from a hash.
/// @param {Id.Buffer} _buf Buffer to fill
/// @param {String} _hash Hash as a hex string
/// @param {Real} _count Number of pixels
function fill_pixel_buffer(_buf, _hash, _count) {
  buffer_seek(_buf, buffer_seek_start, 0);
  var _written = 0;
  var _block = 0;

  while (_written < _count) {
    var _h = sha1_string_utf8(_hash + string(_block));
    for (var i = 0; i < 6 && _written < _count; i++) {
      buffer_write(_buf, buffer_u8, hex_byte(_h, i * 6 + 1)); // R
      buffer_write(_buf, buffer_u8, hex_byte(_h, i * 6 + 3)); // G
      buffer_write(_buf, buffer_u8, hex_byte(_h, i * 6 + 5)); // B
      buffer_write(_buf, buffer_u8, 255); // A
      _written++;
    }
    _block++;
  }
}

/// @function hex_byte(_hex, _i)
/// @desc Reads two hex digits from a string.
/// @param {String} _hex Lowercase hex string
/// @param {Real} _i Position of the first digit, starting at 1
/// @return {Real} Value from 0 to 255
function hex_byte(_hex, _i) {
  var _digits = "0123456789abcdef";
  var _hi = string_pos(string_char_at(_hex, _i), _digits) - 1;
  var _lo = string_pos(string_char_at(_hex, _i + 1), _digits) - 1;
  return (_hi << 4) | _lo;
}

/// @function hash_files_and_log(_paths, _logfile)
/// @desc Hashes several files into one hash and writes each file's hash to a log.
/// @param {Array} _paths Paths of the files
/// @param {String} _logfile Name of the log file in the save folder
/// @return {String} The hash, or "" if a file is missing
function hash_files_and_log(_paths, _logfile) {
  var _f = file_text_open_write(game_save_id + _logfile);
  var _combined = "";

  for (var i = 0; i < array_length(_paths); i++) {
    var _h = hash_file_chunked(_paths[i]);
    file_text_write_string(_f, _paths[i] + " -> " + (_h == "" ? "MISSING" : _h));
    file_text_writeln(_f);

    if (_h == "") {
      file_text_close(_f);
      return "";
    }
    _combined += string(i) + ":" + _h + ";";
  }

  var _final = sha1_string_utf8(_combined);
  file_text_write_string(_f, "combined -> " + _final);
  file_text_writeln(_f);
  file_text_close(_f);
  return _final;
}

/// @function encode_data_to_buffer(_data)
/// @desc Writes a value as JSON into a new buffer.
/// @param {Any} _data Struct or array to write
/// @return {Id.Buffer} The new buffer; delete it after use
function encode_data_to_buffer(_data) {
  var _json_str = json_stringify(_data);
  var _buffer = buffer_create(string_byte_length(_json_str) + 1, buffer_fixed, 1);
  buffer_write(_buffer, buffer_string, _json_str);
  return _buffer;
}
