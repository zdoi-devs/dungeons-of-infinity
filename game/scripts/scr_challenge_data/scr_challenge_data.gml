enum CHALLENGE_OPTION {
  STARTING_HEARTS,
  HEARTS_MAX,
  DEFENSE,
  DARKNESS,
  INVENTORY,
  MAX_RUPEES,
  SHOP_PRICES,
  ENEMIES,
  CURSES
}

enum CHALLENGE_OPTION_DEFENSE {
  NORMAL,
  _4_MAX,
  _3_MAX,
  _2_MAX
}

enum CHALLENGE_OPTION_DARKNESS {
  NORMAL,
  MORE_DARK,
  ALL_DARK,
  NO_LIGHTS
}

enum CHALLENGES {
  NO_MAP,
  NO_FOOD,
  WALL_MASTER
}

// Menu label and per-level description of each challenge option, keyed by CHALLENGE_OPTION
global.challenge_option_info = [];
global.challenge_option_info[CHALLENGE_OPTION.STARTING_HEARTS] = { label: "STARTING HEARTS", titles: ["4 hearts",      "3 hearts",          "2 hearts",            "1 heart"] };
global.challenge_option_info[CHALLENGE_OPTION.HEARTS_MAX]      = { label: "MAX HEARTS",      titles: ["16 hearts",     "8 hearts",          "6 hearts",            "5 hearts"] };
global.challenge_option_info[CHALLENGE_OPTION.DEFENSE]         = { label: "MAX DEFENSE",     titles: ["Normal",        "Lvl 4 defense max", "Lvl 3 defense max",   "Lvl 2 defense max"] };
global.challenge_option_info[CHALLENGE_OPTION.DARKNESS]        = { label: "DARKNESS",        titles: ["Normal",        "More dark rooms",   "All dark rooms",      "No lights, no lamps"] };
global.challenge_option_info[CHALLENGE_OPTION.INVENTORY]       = { label: "STARTING INV",    titles: ["5 slots",       "4 slots",           "3 slots",             "2 slots"] };
global.challenge_option_info[CHALLENGE_OPTION.MAX_RUPEES]      = { label: "MAX RUPEES",      titles: ["No Limit",      "400 Rupees",        "300 Rupees",          "200 Rupees"] };
global.challenge_option_info[CHALLENGE_OPTION.SHOP_PRICES]     = { label: "SHOP PRICES",     titles: ["Normal prices", "More expensive",    "Much more expensive", "5th Avenue"] };
global.challenge_option_info[CHALLENGE_OPTION.ENEMIES]         = { label: "ENEMIES",         titles: ["Normal",        "More enemies",      "Much more enemies",   "I am Death Incarnate!"] };
global.challenge_option_info[CHALLENGE_OPTION.CURSES]          = { label: "CURSES",          titles: ["Normal",        "More curses",       "Much more curses",    "Curses Galore!"] };

// Menu label and description of each on/off challenge, keyed by Challenges
global.challenge_info = [];
global.challenge_info[CHALLENGES.NO_MAP]      = { label: "NO MAP",        title: "Map isn't visible" };
global.challenge_info[CHALLENGES.NO_FOOD]     = { label: "NO FOOD ITEMS", title: "No food items spawned" };
global.challenge_info[CHALLENGES.WALL_MASTER] = { label: "WALL MASTER",   title: "A Wall Master hunts you" };

global.challenge_max_array_hearts = [16, 8, 6, 5];
#macro CHALLENGE_MAX_HEARTS global.challenge_max_array_hearts[global.challenge_options[CHALLENGE_OPTION.HEARTS_MAX]]

global.challenge_max_array_defense = [8, 4, 3, 2];
#macro CHALLENGE_MAX_DEFENSE global.challenge_max_array_defense[global.challenge_options[CHALLENGE_OPTION.DEFENSE]]

global.challenge_max_array_rupees = [-1, 400, 300, 200];
#macro CHALLENGE_MAX_RUPEES global.challenge_max_array_rupees[global.challenge_options[CHALLENGE_OPTION.MAX_RUPEES]]

global.challenge_max_array_shop_prices = [1, 1.5, 2, 2.5];
#macro CHALLENGE_MAX_SHOP_PRICES global.challenge_max_array_shop_prices[global.challenge_options[CHALLENGE_OPTION.SHOP_PRICES]]

global.challenge_max_array_curses = [1, 2, 4, 6];
#macro CHALLENGE_MAX_CURSES global.challenge_max_array_curses[global.challenge_options[CHALLENGE_OPTION.CURSES]]

#macro CHALLENGE_MAX_STARTING_HEARTS 4 - global.challenge_options[CHALLENGE_OPTION.STARTING_HEARTS]
#macro CHALLENGE_MAX_INVENTORY 5 - global.challenge_options[CHALLENGE_OPTION.INVENTORY]
