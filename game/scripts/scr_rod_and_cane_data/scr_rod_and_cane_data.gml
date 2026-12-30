// Feather disable GM2064

enum CANE {
  RUPEES,
  BOMBS,
  HEARTS
}

global.cane_names = ["Rupees", "Bombs", "Hearts"];
enum ROD {
  STONE,
  ICE,
  FIRE,
  BOMB,
  HEART,
  WEALTH
}
global.rod_names = ["Stone", "Ice", "Fire", "Bombs", "Hearts", "Wealth"];

enum ROD_CHARGER_STATE {
  IDLE,
  DB_STARTED
}

global.rod_charger_sign_text = "Place a rod into the slot to charge it from your magic meter.";

global.max_rod_charge[ROD.STONE] = 20;
global.max_rod_charge[ROD.ICE] = 16;
global.max_rod_charge[ROD.FIRE] = 16;
global.max_rod_charge[ROD.BOMB] = 16;
global.max_rod_charge[ROD.HEART] = 12;
global.max_rod_charge[ROD.WEALTH] = 12;
