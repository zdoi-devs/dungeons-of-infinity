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

global.food_names = ["Cherries", "Blueberries", "Strawberry", "Kiwi", "Candy", "Lollypop", "Mushroom", "Apple", "Orange", "Pear", "Banana",
  "Carrot", "Potato", "Avocado", "Corn", "Watermelon", "Bananas", "Nuts", "Egg", "Cookie", "Milk",
  "Chocolate Milk", "Muffin", "Croissant", "Cheese", "Drumstick", "Pink Donut", "Chocolate Donut", "Popsicle", "Ice Cream Bar",
  "Energy Bar", "Lemon Tart", "Strawberry Cake Slice", "Chocolate Cake Slice", "Bacon & Eggs", "Sushi", "Fish",
  "Sandwich", "Broth", "Tomato Soup", "Salad", "Ramen", "Chili", "Pizza", "Hero Sandwich",
  "Burger", "Spaghetti", "Ham", "Strawberry Cake", "Chocolate Cake", "Chicken", "Golden Egg"];

global.food_names_plural = ["Cherries", "Blueberries", "Strawberries", "Kiwis", "Candies", "Lollypops", "Mushrooms", "Apples", "Oranges", "Pears", "Bananas",
  "Carrots", "Potatoes", "Avocados", "Corns", "Watermelons", "Bananas", "Nuts", "Eggs", "Cookies", "Milks",
  "Chocolate Milks", "Muffins", "Croissants", "Cheeses", "Drumsticks", "Pink Donuts", "Chocolate Donuts", "Popsicles", "Ice Cream Bars",
  "Energy Bars", "Lemon Tarts", "Strawberry Cake Slices", "Chocolate Cake Slices", "Bacon & Eggs", "Sushi", "Fish",
  "Sandwiches", "Broths", "Tomato Soups", "Salads", "Ramen", "Chili", "Pizzas", "Hero Sandwiches",
  "Burgers", "Spaghetti", "Hams", "Strawberry Cakes", "Chocolate Cakes", "Chickens", "Golden Eggs"];

global.pop_names = ["Popsi", "Kitty Cola", "Gator Gush", "Grape Rush", "Alien NRG", "Mangoba", "Pinky Drinky",
  "Blue Goo", "Power Thirst", "Crantastic", "Omega Juice", "Berry Blast", "Brute Beer",
  "Orange Burst", "Tropic Sip", "Creamy Crush", "Dr.Drank", "Island Fizz", "Melon Slurp",
  "Bug Chug", "Kwench", "Burple", "Brite", "Quick Buzz", "Buzz Ale", "Korok Delight", "Minish Mix"];

global.pop_flavors = array_length(global.pop_names);

#macro POP_HEARTS 3
#macro GOLDEN_EGG_RUPEES 200

global.food_classes = [[FOOD.CHERRIES, FOOD.BLUEBERRIES, FOOD.STRAWBERRY, FOOD.KIWI, FOOD.MUSHROOM, FOOD.CANDY, FOOD.LOLLYPOP], // 2 hearts
  [FOOD.APPLE, FOOD.ORANGE, FOOD.PEAR, FOOD.BANANA, FOOD.CARROT, FOOD.POTATO, FOOD.AVOCADO, FOOD.NUTS, FOOD.EGG, FOOD.COOKIE, FOOD.MILK, FOOD.BROTH], // 3 hearts
  [FOOD.BANANAS, FOOD.WATERMELON, FOOD.CORN, FOOD.CHOCOLATE_MILK, FOOD.MUFFIN, FOOD.CROISSANT, FOOD.CHEESE, FOOD.DRUMSTICK, FOOD.DONUT_PINK, FOOD.DONUT_BROWN, FOOD.POPSICLE, FOOD.ICE_CREAM_BAR, FOOD.LEMON_TART, FOOD.SOUP, FOOD.SALAD], // 4 hearts
  [FOOD.ENERGY_BAR, FOOD.CAKE_SLICE_PINK, FOOD.CAKE_SLICE_BROWN, FOOD.BACON_EGGS, FOOD.SUSHI, FOOD.FISH, FOOD.SANDWICH, FOOD.RAMEN, FOOD.CHILI, FOOD.PIZZA], // 5 hearts
  [FOOD.HERO_SANDWICH, FOOD.BURGER, FOOD.SPAGHETTI, FOOD.HAM, FOOD.CAKE_PINK, FOOD.CAKE_BROWN, FOOD.CHICKEN] // 6 hearts
];
