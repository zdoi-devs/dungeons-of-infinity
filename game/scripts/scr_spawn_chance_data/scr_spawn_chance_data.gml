//#macro CHANCE_SPAWN_POTS 1
//#macro CHANCE_POT_HAS_ITEM 1
//#macro CHANCE_POT_IS_SINGLE 0
//#macro CHANCE_POT_ALLOW_ANOTHER_GROUP 1
//#macro CHANCE_POT_FILL_WITH_SIMPLE_ITEMS 0

#macro CHANCE_SPAWN_POTS 0.25
#macro CHANCE_POT_HAS_ITEM 0.22
#macro CHANCE_POT_IS_SINGLE 0.88
#macro CHANCE_POT_ALLOW_ANOTHER_GROUP 0.16
#macro CHANCE_POT_FILL_WITH_SIMPLE_ITEMS 0.24

#macro CHANCE_SPAWN_WALL_ENEMIES 0.24
#macro CHANCE_ENEMY_BONUS_ITEM (0.22 - (global.challenge_options[CHALLENGE_OPTION.ENEMIES] * 0.02))
#macro CHANCE_ENEMY_ITEM_EXPLOSION 0.33

#macro CHANCE_SPAWN_ROLLING_SPIKES 0.3
#macro CHANCE_SPAWN_GURU_BARS 0.45
#macro CHANCE_SPAWN_MOVING_SPIKE_BLOCKS 0.35

#macro CHANCE_SPAWN_JAIL 0.8

#macro CHANCE_SPAWN_TORCHES 0.45
#macro CHANCE_TORCHES_LIT 0.45

#macro CHANCE_LOOSE_KEY 0.45

#macro CHANCE_BONUS_TREASURE 0.72
#macro CHANCE_HEART_GUY 0.04 // (if bonus treasure, prob of that treasure being a HeartGuy)
#macro CHANCE_DEAD_GUY 0.12 // (if bonus treasure, prob of that treasure being a DeadGuy)
#macro CHANCE_DEAD_GUY_IS_HUNGRY_GUY 0.5
#macro CHANCE_DEAD_GUY_BONUS_ITEM 0.75

#macro CHANCE_CURSE_LEVEL_INCREASE (global.level.Index * 0.005)
#macro CHANCE_CURSE ( (0.04 + CHANCE_CURSE_LEVEL_INCREASE) * CHALLENGE_MAX_CURSES)
#macro CHANCE_CURSE_DEAD_GUY (CHANCE_CURSE + 0.15)

#macro CHANCE_SPECIAL_ROOM_FAIRY_OR_GEM_POND 0.60
#macro CHANCE_FAIRY_ROOM 0.5 // If room is fairyorGem, prob that it's Fairy. Gem pond will be used if fairy isn't selected
#macro CHANCE_LARGE_FAIRY 0.7

#macro CHANCE_SECRET_DOOR 0.65 // If special room isn't fairy or gempond, chance that it will use a secret door
#macro CHANCE_SECRET_DOOR_CRACK 0.50 // If secret door, chance that it will be a visible crack
#macro CHANCE_TREASURE_ROOM_NON_SECRET_DOOR 0.5
#macro CHANCE_LARGE_TREASURE_ROOM_NON_SECRET_DOOR 0.45

#macro CHANCE_DECOR_CARPETS 0.8
#macro CHANCE_DECOR_CARPETS_FULL 0.4 // If carpets are drawn, chance that it will be a full carpet instead of the path carpets

#macro CHANCE_DECOR_MONUMENTS 0.85
#macro CHANCE_DECOR_MONUMENTS_BONUS_POTS 0.33
#macro CHANCE_DECOR_MONUMENTS_DEADGUY_TREASURE 0.15

#macro CHANCE_DECOR_CURTAIN_OVER_DOOR 0.2
#macro CHANCE_DECOR_CURTAIN_OVER_DOOR_SECRET 0.75
#macro CHANCE_DECOR_REPLACE_MURAL_WITH_LIGHT 0.4
#macro CHANCE_DECOR_LIGHTS_LIT 0.75

#macro CHANCE_SPAWN_KINSTONE_MONUMENT 0.125
#macro CHANCE_SPAWN_ROD_CHARGER 0.4 // If kinstone spawned, chance it will instead be a rod charger
#macro CHANCE_SPAWN_ROD_CHARGER_SPECIAL 0.25 // If spawning a special room with kinstones, chance that one of them will be a rod charger

#macro CHANCE_SPAWN_SHOP_SWORD 0.04 // Extra prob that sword will be spawned in shop
#macro CHANCE_SPAWN_TREASURE_SWORD (min(0.05 + ((global.level.Index - 1) * 0.05), 0.28)) // Extra prob that sword will be spawned from treasure if you have index 0 sword

#macro CHANCE_SPAWN_SHOP_BOW_SWORDLESS 0.12
#macro CHANCE_SPAWN_TREASURE_BOW_SWORDLESS 0.04

#macro CHANCE_CURSE_EXTRA_CHANCE_TREASURE_HEART_PIECE 0.15 // Extra prob if you're cursed and shops can't sell to you
#macro CHANCE_CURSE_EXTRA_CHANCE_HEART 0.12 // Extra prob if you're cursed and you need to collect hearts, add extra chance

#macro CHANCE_LEVEL_HAS_STAR 0.8

#macro CHANCE_WATER_IN_ROOM (global.level.Index == DUNGEON_LEVEL.AGHANIM1 ? 0.55 : 0.75)

#macro CHANCE_TMNT 0.18

#macro CHANCE_SPAWN_SPIKES (0.5 + (global.level.Index / 30))
#macro CHANCE_SPIKE_SECTION (0.4 + (global.level.Index / 30))

#macro CHANCE_OBSTACLE_TEMPLATE (0.15 + (global.level.Index / 38))
#macro CHANCE_SECTION_TEMPLATE 0.2 // If Sections are <= 20, chance template will be one of the section templates. If section > 20, it will always be a section template

#macro CHANCE_CHICKEN_EGG 0.1
#macro CHANCE_CHICKEN_GOLDEN_EGG 0.1 // If chicken has an egg, chance it will be a golden egg
