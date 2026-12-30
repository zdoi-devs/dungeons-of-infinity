/// @function menu_cheat_rows([_group])
/// @desc Builds a toggle row for every cheat of a group.
/// @self Id.Instance
/// @param {String} [_group] Group of cheats, or undefined for the main Cheats page
/// @return {Array} The rows
function menu_cheat_rows(_group = undefined) {
  var _rows = [];
  for (var i = 0; i < array_length(global.cheat_list); i++) {
    var _cheat = global.cheat_list[i];
    if (_cheat[$ "group"] != _group)
      continue;
    array_push(_rows, menu_toggle(text_get(_cheat.label), menu_get_cheat, menu_set_cheat, { key: _cheat.key }));
  }
  return _rows;
}

/// @function menu_create_cheat_pages(_main_page, _main_config, _group_config, _link)
/// @desc Creates the Cheats page from global.cheat_list, and a page for each group of cheats. Cheats
/// without a group go on the Cheats page itself, followed by a link to each group. The title and pause
/// menus share this, and only differ in their layout and in how they open a page.
/// @self Id.Instance
/// @param {Real} _main_page Index of the Cheats page
/// @param {Struct} _main_config Page settings of the Cheats page (see menu_create)
/// @param {Struct} _group_config Page settings of every group page
/// @param {Function} _link Builds a link row, called as link(label, page): menu_link_swap or
/// game_menu_link
function menu_create_cheat_pages(_main_page, _main_config, _group_config, _link) {
  var _main_rows = array_concat([menu_back_item(), menu_cheat_save_item()], menu_cheat_rows());

  var _groups = menu_cheat_groups();
  for (var i = 0; i < array_length(_groups); i++) {
    var _title = text_get(_groups[i]);
    var _group_rows = array_concat([menu_back_item(), menu_cheat_save_item()], menu_cheat_rows(_groups[i]));
    var _group_page = menu_new_page_index();
    menu_create(_group_page, _title, _group_rows, _group_config);

    // Only the first link has space above it, to set the links apart from the cheats
    array_push(_main_rows, _link((i == 0 ? "{s}" : "") + _title, _group_page));
  }

  menu_create(_main_page, text_get("menu.cheats"), _main_rows, _main_config);
}

/// @function menu_cheat_save_item()
/// @desc Builds the Save row of a cheat page. If saving would turn cheats on while they are off, the
/// "Enable Cheats?" page asks first. Each menu object defines menu_open_cheat_warning() and
/// menu_close_cheat_warning(confirm) for its own window layout.
/// @self Id.Instance
/// @return {Struct} The row
function menu_cheat_save_item() {
  return menu_item(text_get("menu.save"), menu_try_save_cheats);
}

/// @function menu_try_save_cheats()
/// @desc Saves the cheats, or asks first if this would turn cheats on.
/// @self Id.Instance
function menu_try_save_cheats() {
  if (!global.cheats_enabled && cheats_any_enabled(false))
    menu_open_cheat_warning();
  else
    menu_save();
}

/// @function menu_cheat_warning_rows()
/// @desc Builds the rows of the "Enable Cheats?" page. Cancel returns to the cheat page with its changes
/// still unsaved.
/// @self Id.Instance
/// @return {Array} The rows
function menu_cheat_warning_rows() {
  return [
    menu_back_item(text_get("menu.cancel")),
    menu_item(text_get("menu.ok"), function() {
      menu_close_cheat_warning(true);
    })
  ];
}

/// @function game_menu_save_cheats()
/// @desc Saves the user data, applies the enabled cheats to the current game and updates the inventory.
/// @self Id.Instance
function game_menu_save_cheats() {
  user_save();
  init_gameplay_cheats();
  inventory_update();
  global.cheats_enabled = cheats_any_enabled(true);
}
