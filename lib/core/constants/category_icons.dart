import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

List<Map<String, dynamic>> transactionsData = [
  {
    'icon': FontAwesomeIcons.burger,
    'color': Colors.yellow[700],
    'title': 'Food',
    'amount': '-\u{20B9}45.00',
    'date': 'Today',
  },
  {
    'icon': FontAwesomeIcons.bagShopping,
    'color': Colors.purple,
    'title': 'Shopping',
    'amount': '-\u{20B9}230.00',
    'date': 'Today',
  },
  {
    'icon': FontAwesomeIcons.heartCircleCheck,
    'color': Colors.green,
    'title': 'Health',
    'amount': '-\u{20B9}79.00',
    'date': 'Yesterday',
  },
  {
    'icon': FontAwesomeIcons.plane,
    'color': Colors.blue,
    'title': 'Travel',
    'amount': '-\u{20B9}350.00',
    'date': 'Yesterday',
  }
];

final List<IconData> categoryIcons = <FaIconData>[
  // Original indices 0-31 (preserved for backward compatibility with existing data)
  FontAwesomeIcons.utensils,
  FontAwesomeIcons.bagShopping,
  FontAwesomeIcons.cartShopping,
  FontAwesomeIcons.film,
  FontAwesomeIcons.plane,
  FontAwesomeIcons.bus,
  FontAwesomeIcons.heartPulse,
  FontAwesomeIcons.house,
  FontAwesomeIcons.lightbulb,
  FontAwesomeIcons.book,
  FontAwesomeIcons.shieldHalved,
  FontAwesomeIcons.paw,
  FontAwesomeIcons.shower,
  FontAwesomeIcons.receipt,
  FontAwesomeIcons.gift,
  FontAwesomeIcons.coins,
  FontAwesomeIcons.wallet,
  FontAwesomeIcons.chartLine,
  FontAwesomeIcons.briefcase,
  FontAwesomeIcons.building,
  FontAwesomeIcons.laptopCode,
  FontAwesomeIcons.arrowRotateLeft,
  FontAwesomeIcons.piggyBank,
  FontAwesomeIcons.circlePlus,
  FontAwesomeIcons.kitMedical,
  FontAwesomeIcons.chartPie,
  FontAwesomeIcons.creditCard,
  FontAwesomeIcons.fileInvoiceDollar,
  FontAwesomeIcons.fileSignature,
  FontAwesomeIcons.chartBar,
  FontAwesomeIcons.bitcoin,
  FontAwesomeIcons.city,
  FontAwesomeIcons.gasPump, // 32 - Fuel / Petrol
  FontAwesomeIcons.car, // 33 - Car / Auto
  FontAwesomeIcons.motorcycle, // 34 - Bike / Two-wheeler
  FontAwesomeIcons.wrench, // 35 - Maintenance / Vehicle Service
  FontAwesomeIcons.burger, // 36 - Fast Food / Snacks
  FontAwesomeIcons.pizzaSlice, // 37 - Dining
  FontAwesomeIcons.mugHot, // 38 - Coffee / Tea
  FontAwesomeIcons.wineGlass, // 39 - Beverages / Bar
  FontAwesomeIcons.appleWhole, // 40 - Groceries / Fruits
  FontAwesomeIcons.basketShopping, // 41 - Supermarket / Market
  FontAwesomeIcons.bolt, // 42 - Electricity
  FontAwesomeIcons.droplet, // 43 - Water bill
  FontAwesomeIcons.fire, // 44 - Gas cylinder / Heating
  FontAwesomeIcons.plug, // 45 - Electronics / Appliances
  FontAwesomeIcons.mobileScreen, // 46 - Mobile recharge
  FontAwesomeIcons.wifi, // 47 - Internet / Wi-Fi
  FontAwesomeIcons.shirt, // 48 - Clothing / Apparel
  FontAwesomeIcons.glasses, // 49 - Accessories / Eyewear
  FontAwesomeIcons.pills, // 50 - Medicine / Pharmacy
  FontAwesomeIcons.stethoscope, // 51 - Doctor / Consultation
  FontAwesomeIcons.spa, // 52 - Salon / Self-care
  FontAwesomeIcons.tv, // 53 - TV / Subscriptions (Netflix, etc.)
  FontAwesomeIcons.music, // 54 - Music (Spotify, etc.)
  FontAwesomeIcons.gamepad, // 55 - Gaming / In-app purchases
  FontAwesomeIcons.ticket, // 56 - Movies / Events
  FontAwesomeIcons.train, // 57 - Train / Metro
  FontAwesomeIcons.taxi, // 58 - Cab / Ride share
  FontAwesomeIcons.hotel, // 59 - Hotel / Vacation
  FontAwesomeIcons.dumbbell, // 60 - Gym / Fitness
  FontAwesomeIcons.bicycle, // 61 - Cycling
  FontAwesomeIcons.baby, // 62 - Baby / Child care
  FontAwesomeIcons.scissors, // 63 - Haircut / Grooming
  FontAwesomeIcons.handHoldingHeart, // 64 - Charity / Donations
  FontAwesomeIcons.couch, // 65 - Furniture / Home decor
  FontAwesomeIcons.graduationCap, // 66 - Education / Tuition / Courses
  FontAwesomeIcons.buildingColumns, // 67 - Bank / Government fees
  FontAwesomeIcons.moneyBillWave, // 68 - Cash
  FontAwesomeIcons.award, // 69 - Bonus / Performance award
  FontAwesomeIcons.trophy, // 70 - Prize / Lottery
  FontAwesomeIcons.code, // 71 - Tech / Side project
  FontAwesomeIcons.houseCircleCheck, // 72 - Rental income
  FontAwesomeIcons.tag, // 73 - General / Miscellaneous

  // Expanded general & everyday finance icons (indices 32+)
  FontAwesomeIcons.gasPump, // 32 - Fuel / Petrol
  FontAwesomeIcons.car, // 33 - Car / Auto
  FontAwesomeIcons.motorcycle, // 34 - Bike / Two-wheeler
  FontAwesomeIcons.wrench, // 35 - Maintenance / Vehicle Service
  FontAwesomeIcons.burger, // 36 - Fast Food / Snacks
  FontAwesomeIcons.pizzaSlice, // 37 - Dining
  FontAwesomeIcons.mugHot, // 38 - Coffee / Tea
  FontAwesomeIcons.wineGlass, // 39 - Beverages / Bar
  FontAwesomeIcons.appleWhole, // 40 - Groceries / Fruits
  FontAwesomeIcons.basketShopping, // 41 - Supermarket / Market
  FontAwesomeIcons.bolt, // 42 - Electricity
  FontAwesomeIcons.droplet, // 43 - Water bill
  FontAwesomeIcons.fire, // 44 - Gas cylinder / Heating
  FontAwesomeIcons.plug, // 45 - Electronics / Appliances
  FontAwesomeIcons.mobileScreen, // 46 - Mobile recharge
  FontAwesomeIcons.wifi, // 47 - Internet / Wi-Fi
  FontAwesomeIcons.shirt, // 48 - Clothing / Apparel
  FontAwesomeIcons.glasses, // 49 - Accessories / Eyewear
  FontAwesomeIcons.pills, // 50 - Medicine / Pharmacy
  FontAwesomeIcons.stethoscope, // 51 - Doctor / Consultation
  FontAwesomeIcons.spa, // 52 - Salon / Self-care
  FontAwesomeIcons.tv, // 53 - TV / Subscriptions (Netflix, etc.)
  FontAwesomeIcons.music, // 54 - Music (Spotify, etc.)
  FontAwesomeIcons.gamepad, // 55 - Gaming / In-app purchases
  FontAwesomeIcons.ticket, // 56 - Movies / Events
  FontAwesomeIcons.train, // 57 - Train / Metro
  FontAwesomeIcons.taxi, // 58 - Cab / Ride share
  FontAwesomeIcons.hotel, // 59 - Hotel / Vacation
  FontAwesomeIcons.dumbbell, // 60 - Gym / Fitness
  FontAwesomeIcons.bicycle, // 61 - Cycling
  FontAwesomeIcons.baby, // 62 - Baby / Child care
  FontAwesomeIcons.scissors, // 63 - Haircut / Grooming
  FontAwesomeIcons.handHoldingHeart, // 64 - Charity / Donations
  FontAwesomeIcons.couch, // 65 - Furniture / Home decor
  FontAwesomeIcons.graduationCap, // 66 - Education / Tuition / Courses
  FontAwesomeIcons.buildingColumns, // 67 - Bank / Government fees
  FontAwesomeIcons.moneyBillWave, // 68 - Cash
  FontAwesomeIcons.award, // 69 - Bonus / Performance award
  FontAwesomeIcons.trophy, // 70 - Prize / Lottery
  FontAwesomeIcons.code, // 71 - Tech / Side project
  FontAwesomeIcons.houseCircleCheck, // 72 - Rental income
  FontAwesomeIcons.tag, // 73 - General / Miscellaneous
].map((icon) => icon.data).toList();

/// Safe helper to look up a category icon by index, preventing RangeError
IconData getCategoryIcon(int? index) {
  if (index == null || index < 0 || index >= categoryIcons.length) {
    return FontAwesomeIcons.tag.data;
  }
  return categoryIcons[index];
}
