enum FOOD {
  CHERRIES,
  BLUEBERRIES,
  STRAWBERRY,
  KIWI,
  CANDY,
  LOLLYPOP,
  MUSHROOM,
  APPLE,
  ORANGE,
  PEAR,
  BANANA,
  CARROT,
  POTATO,
  AVOCADO,
  CORN,
  WATERMELON,
  BANANAS,
  NUTS,
  EGG,
  COOKIE,
  MILK,
  CHOCOLATE_MILK,
  MUFFIN,
  CROISSANT,
  CHEESE,
  DRUMSTICK,
  DONUT_PINK,
  DONUT_BROWN,
  POPSICLE,
  ICE_CREAM_BAR,
  ENERGY_BAR,
  LEMON_TART,
  CAKE_SLICE_PINK,
  CAKE_SLICE_BROWN,
  BACON_EGGS,
  SUSHI,
  FISH,
  SANDWICH,
  BROTH,
  SOUP,
  SALAD,
  RAMEN,
  CHILI,
  PIZZA,
  HERO_SANDWICH,
  BURGER,
  SPAGHETTI,
  HAM,
  CAKE_PINK,
  CAKE_BROWN,
  CHICKEN,
  GOLDEN_EGG
}

global.food_names = ["item.food.cherries", "item.food.blueberries", "item.food.strawberry", "item.food.kiwi", "item.food.candy", "item.food.lollypop", "item.food.mushroom", "item.food.apple", "item.food.orange", "item.food.pear", "item.food.banana",
  "item.food.carrot", "item.food.potato", "item.food.avocado", "item.food.corn", "item.food.watermelon", "item.food.bananas", "item.food.nuts", "item.food.egg", "item.food.cookie", "item.food.milk",
  "item.food.chocolate_milk", "item.food.muffin", "item.food.croissant", "item.food.cheese", "item.food.drumstick", "item.food.pink_donut", "item.food.chocolate_donut", "item.food.popsicle", "item.food.ice_cream_bar",
  "item.food.energy_bar", "item.food.lemon_tart", "item.food.strawberry_cake_slice", "item.food.chocolate_cake_slice", "item.food.bacon_and_eggs", "item.food.sushi", "item.food.fish",
  "item.food.sandwich", "item.food.broth", "item.food.tomato_soup", "item.food.salad", "item.food.ramen", "item.food.chili", "item.food.pizza", "item.food.hero_sandwich",
  "item.food.burger", "item.food.spaghetti", "item.food.ham", "item.food.strawberry_cake", "item.food.chocolate_cake", "item.food.chicken", "item.food.golden_egg"];

global.food_names_plural = ["item.food.cherries.plural", "item.food.blueberries.plural", "item.food.strawberry.plural", "item.food.kiwi.plural", "item.food.candy.plural", "item.food.lollypop.plural", "item.food.mushroom.plural", "item.food.apple.plural", "item.food.orange.plural", "item.food.pear.plural", "item.food.banana.plural",
  "item.food.carrot.plural", "item.food.potato.plural", "item.food.avocado.plural", "item.food.corn.plural", "item.food.watermelon.plural", "item.food.bananas.plural", "item.food.nuts.plural", "item.food.egg.plural", "item.food.cookie.plural", "item.food.milk.plural",
  "item.food.chocolate_milk.plural", "item.food.muffin.plural", "item.food.croissant.plural", "item.food.cheese.plural", "item.food.drumstick.plural", "item.food.pink_donut.plural", "item.food.chocolate_donut.plural", "item.food.popsicle.plural", "item.food.ice_cream_bar.plural",
  "item.food.energy_bar.plural", "item.food.lemon_tart.plural", "item.food.strawberry_cake_slice.plural", "item.food.chocolate_cake_slice.plural", "item.food.bacon_and_eggs.plural", "item.food.sushi.plural", "item.food.fish.plural",
  "item.food.sandwich.plural", "item.food.broth.plural", "item.food.tomato_soup.plural", "item.food.salad.plural", "item.food.ramen.plural", "item.food.chili.plural", "item.food.pizza.plural", "item.food.hero_sandwich.plural",
  "item.food.burger.plural", "item.food.spaghetti.plural", "item.food.ham.plural", "item.food.strawberry_cake.plural", "item.food.chocolate_cake.plural", "item.food.chicken.plural", "item.food.golden_egg.plural"];

global.pop_names = ["item.pop.popsi", "item.pop.kitty_cola", "item.pop.gator_gush", "item.pop.grape_rush", "item.pop.alien_nrg", "item.pop.mangoba", "item.pop.pinky_drinky",
  "item.pop.blue_goo", "item.pop.power_thirst", "item.pop.crantastic", "item.pop.omega_juice", "item.pop.berry_blast", "item.pop.brute_beer",
  "item.pop.orange_burst", "item.pop.tropic_sip", "item.pop.creamy_crush", "item.pop.dr_drank", "item.pop.island_fizz", "item.pop.melon_slurp",
  "item.pop.bug_chug", "item.pop.kwench", "item.pop.burple", "item.pop.brite", "item.pop.quick_buzz", "item.pop.buzz_ale", "item.pop.korok_delight", "item.pop.minish_mix"];

global.pop_flavors = array_length(global.pop_names);

#macro POP_HEARTS 3
#macro GOLDEN_EGG_RUPEES 200

global.food_classes = [[FOOD.CHERRIES, FOOD.BLUEBERRIES, FOOD.STRAWBERRY, FOOD.KIWI, FOOD.MUSHROOM, FOOD.CANDY, FOOD.LOLLYPOP], // 2 hearts
  [FOOD.APPLE, FOOD.ORANGE, FOOD.PEAR, FOOD.BANANA, FOOD.CARROT, FOOD.POTATO, FOOD.AVOCADO, FOOD.NUTS, FOOD.EGG, FOOD.COOKIE, FOOD.MILK, FOOD.BROTH], // 3 hearts
  [FOOD.BANANAS, FOOD.WATERMELON, FOOD.CORN, FOOD.CHOCOLATE_MILK, FOOD.MUFFIN, FOOD.CROISSANT, FOOD.CHEESE, FOOD.DRUMSTICK, FOOD.DONUT_PINK, FOOD.DONUT_BROWN, FOOD.POPSICLE, FOOD.ICE_CREAM_BAR, FOOD.LEMON_TART, FOOD.SOUP, FOOD.SALAD], // 4 hearts
  [FOOD.ENERGY_BAR, FOOD.CAKE_SLICE_PINK, FOOD.CAKE_SLICE_BROWN, FOOD.BACON_EGGS, FOOD.SUSHI, FOOD.FISH, FOOD.SANDWICH, FOOD.RAMEN, FOOD.CHILI, FOOD.PIZZA], // 5 hearts
  [FOOD.HERO_SANDWICH, FOOD.BURGER, FOOD.SPAGHETTI, FOOD.HAM, FOOD.CAKE_PINK, FOOD.CAKE_BROWN, FOOD.CHICKEN] // 6 hearts
];
