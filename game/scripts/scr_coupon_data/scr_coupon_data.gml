enum COUPON {
  BLUE, // 15% off
  SILVER, // 30% off
  GOLD, // 50% off
  GREEN, // Magic item
  RED, // Health item
  PINK // Treasure
}

global.coupon_modifier[COUPON.BLUE] = 0.85;
global.coupon_modifier[COUPON.SILVER] = 0.7;
global.coupon_modifier[COUPON.GOLD] = 0.5;
global.coupon_modifier[COUPON.GREEN] = 0;
global.coupon_modifier[COUPON.RED] = 0;
global.coupon_modifier[COUPON.PINK] = 0;
