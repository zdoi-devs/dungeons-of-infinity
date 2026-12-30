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
global.challenge_option_info[CHALLENGE_OPTION.STARTING_HEARTS] = { label: "menu.challenges.starting_hearts", titles: ["menu.challenges.starting_hearts.level_0", "menu.challenges.starting_hearts.level_1", "menu.challenges.starting_hearts.level_2", "menu.challenges.starting_hearts.level_3"] };
global.challenge_option_info[CHALLENGE_OPTION.HEARTS_MAX]      = { label: "menu.challenges.hearts_max", titles: ["menu.challenges.hearts_max.level_0", "menu.challenges.hearts_max.level_1", "menu.challenges.hearts_max.level_2", "menu.challenges.hearts_max.level_3"] };
global.challenge_option_info[CHALLENGE_OPTION.DEFENSE]         = { label: "menu.challenges.defense", titles: ["menu.challenges.defense.level_0", "menu.challenges.defense.level_1", "menu.challenges.defense.level_2", "menu.challenges.defense.level_3"] };
global.challenge_option_info[CHALLENGE_OPTION.DARKNESS]        = { label: "menu.challenges.darkness", titles: ["menu.challenges.darkness.level_0", "menu.challenges.darkness.level_1", "menu.challenges.darkness.level_2", "menu.challenges.darkness.level_3"] };
global.challenge_option_info[CHALLENGE_OPTION.INVENTORY]       = { label: "menu.challenges.inventory", titles: ["menu.challenges.inventory.level_0", "menu.challenges.inventory.level_1", "menu.challenges.inventory.level_2", "menu.challenges.inventory.level_3"] };
global.challenge_option_info[CHALLENGE_OPTION.MAX_RUPEES]      = { label: "menu.challenges.max_rupees", titles: ["menu.challenges.max_rupees.level_0", "menu.challenges.max_rupees.level_1", "menu.challenges.max_rupees.level_2", "menu.challenges.max_rupees.level_3"] };
global.challenge_option_info[CHALLENGE_OPTION.SHOP_PRICES]     = { label: "menu.challenges.shop_prices", titles: ["menu.challenges.shop_prices.level_0", "menu.challenges.shop_prices.level_1", "menu.challenges.shop_prices.level_2", "menu.challenges.shop_prices.level_3"] };
global.challenge_option_info[CHALLENGE_OPTION.ENEMIES]         = { label: "menu.challenges.enemies", titles: ["menu.challenges.enemies.level_0", "menu.challenges.enemies.level_1", "menu.challenges.enemies.level_2", "menu.challenges.enemies.level_3"] };
global.challenge_option_info[CHALLENGE_OPTION.CURSES]          = { label: "menu.challenges.curses", titles: ["menu.challenges.curses.level_0", "menu.challenges.curses.level_1", "menu.challenges.curses.level_2", "menu.challenges.curses.level_3"] };

// Menu label and description of each on/off challenge, keyed by Challenges
global.challenge_info = [];
global.challenge_info[CHALLENGES.NO_MAP]      = { label: "menu.challenges.no_map", title: "menu.challenges.no_map.title" };
global.challenge_info[CHALLENGES.NO_FOOD]     = { label: "menu.challenges.no_food", title: "menu.challenges.no_food.title" };
global.challenge_info[CHALLENGES.WALL_MASTER] = { label: "menu.challenges.wall_master", title: "menu.challenges.wall_master.title" };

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
