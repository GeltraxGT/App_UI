import 'package:flutter/material.dart';

/// Mock data for the Home screen — real seed data from
/// `backend/seed.go` and `backend/seed_food.go`, used verbatim.
/// Anything marked (INVENTED) is not in the repo; the spec requires it
/// to be labelled so. See spec §5.

/// Delivery ETA is a constant everywhere: "12 mins" (`shop.DeliveryETA`).
const String deliveryEta = '12 mins';

/// Service area: Lovely Professional University only.
const String serviceCity = 'Lovely Professional University';

const String appVersion = '1.0.1';

class Department {
  const Department({required this.name, required this.icon});

  final String name;
  final IconData icon;
}

/// Departments (seed tabs): All, Food, Grocery, Electronics, Gifts, Beauty.
const List<Department> departments = [
  Department(name: 'All', icon: Icons.grid_view),
  Department(name: 'Food', icon: Icons.restaurant),
  Department(name: 'Grocery', icon: Icons.shopping_basket_outlined),
  Department(name: 'Electronics', icon: Icons.devices_outlined),
  Department(name: 'Gifts', icon: Icons.card_giftcard_outlined),
  Department(name: 'Beauty', icon: Icons.spa_outlined),
];

/// Department headlines (cycle by atlas index, `DepartmentHeadline()`).
const List<String> departmentHeadlines = [
  'A little delight, close by.',
  'A fresher kind of everyday.',
  'Small upgrades, beautifully useful.',
  'Something thoughtful, waiting nearby.',
  'Your everyday feel-good edit.',
  'Make home feel more like home.',
  'A little play goes a long way.',
  'Snack, sip, repeat.',
];

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.tab,
    required this.price,
    this.mrp,
    required this.store,
    required this.description,
    this.imageUrl,
    this.hasOptions = false,
    this.stockNote,
  });

  final String id;
  final String name;
  final String category;
  final String tab;
  final int price;

  /// Struck M.R.P. shown when discounted. INVENTED: the seed carries no
  /// MRPs; these exist only to demonstrate the card's discount pattern.
  final int? mrp;
  final String store;
  final String description;

  /// Seed Unsplash URL, or null for food dishes (no seed photo).
  final String? imageUrl;

  /// True when the product has choice/colour options (no quick-add).
  final bool hasOptions;

  /// Stock exception note, e.g. "Only 3 left". Null when fully stocked.
  final String? stockNote;

  int? get discountPercent {
    if (mrp == null || mrp! <= price) return null;
    return ((mrp! - price) * 100 / mrp!).round();
  }
}

/// Catalogue products (8) — verbatim from `backend/seed.go`.
/// Image URLs are the seed Unsplash links (`?w=400`).
const List<Product> catalogueProducts = [
  Product(
    id: 'p1',
    name: 'Brown Denim Jacket',
    category: "Men's outfit",
    tab: 'All',
    price: 1799,
    mrp: 2199,
    store: 'Velora Store',
    description: 'Washed denim jacket with a boxy fit and button front.',
    imageUrl: 'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=400',
    hasOptions: true,
  ),
  Product(
    id: 'p2',
    name: 'Grey Casual Shoe',
    category: 'Men Footwear',
    tab: 'All',
    price: 999,
    store: 'Velora Store',
    description: 'Canvas low-tops with a cushioned insole.',
    imageUrl:
        'https://images.unsplash.com/photo-1525966222134-fcfa99b8ae77?w=400',
    hasOptions: true,
  ),
  Product(
    id: 'p3',
    name: 'Wireless Headphones',
    category: 'Audio',
    tab: 'Electronics',
    price: 2499,
    mrp: 2999,
    store: 'GadgetHub',
    description: 'Over-ear bluetooth headphones, 30-hour battery.',
    imageUrl:
        'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=400',
  ),
  Product(
    id: 'p4',
    name: 'Smart Watch',
    category: 'Wearables',
    tab: 'Electronics',
    price: 4499,
    store: 'TechnoWorld',
    description: 'Fitness tracking, heart rate, 7-day battery.',
    imageUrl: 'https://images.unsplash.com/photo-1546868871-7041f2a55e12?w=400',
  ),
  Product(
    id: 'p5',
    name: 'Fresh Milk 1L',
    category: 'Dairy',
    tab: 'Grocery',
    price: 68,
    mrp: 79,
    store: 'Nature Fresh',
    description: 'Full-cream milk, pasteurised.',
    imageUrl: 'https://images.unsplash.com/photo-1550583724-b2692b85b150?w=400',
  ),
  Product(
    id: 'p6',
    name: 'Veg Biryani',
    category: 'Biryani',
    tab: 'Food',
    price: 249,
    store: 'Spice Kitchen',
    description: 'Basmati rice layered with spiced vegetables.',
    imageUrl:
        'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=400',
  ),
  Product(
    id: 'p7',
    name: 'Premium Gift Hamper',
    category: 'Hampers',
    tab: 'Gifts',
    price: 1299,
    mrp: 1599,
    store: 'Wrap & Give',
    description: 'Chocolates, candles and a handwritten card.',
    imageUrl:
        'https://images.unsplash.com/photo-1513201099705-a9746e1e201f?w=400',
  ),
  Product(
    id: 'p8',
    name: 'Matte Lipstick',
    category: 'Makeup',
    tab: 'Beauty',
    price: 599,
    mrp: 749,
    store: 'GlowUp',
    description: 'Long-wear matte finish, eight shades.',
    imageUrl:
        'https://images.unsplash.com/photo-1596462502278-27bfdc403348?w=400',
  ),
];

/// A few real dishes from `backend/seed_food.go` so the food rails are
/// not empty. No seed photos exist for dishes — imageUrl is null and the
/// card shows the img-ground placeholder. The short display descriptions
/// are (INVENTED) — the seed carries no dish descriptions.
const List<Product> foodDishes = [
  Product(
    id: 'f1',
    name: 'PB Special Thali',
    category: 'Thalis',
    tab: 'Food',
    price: 129,
    store: 'Pure Bites',
    description: 'The house thali — dal, sabzi, roti, rice and salad.',
  ),
  Product(
    id: 'f2',
    name: 'Veg Biryani',
    category: 'Biryani',
    tab: 'Food',
    price: 119,
    store: 'Pure Bites',
    description: 'Fragrant basmati layered with spiced vegetables.',
  ),
  Product(
    id: 'f3',
    name: 'Chana Bhatura',
    category: 'Breakfast',
    tab: 'Food',
    price: 99,
    store: 'Pure Bites',
    description: 'Fluffy bhatura with spicy chana masala.',
  ),
  Product(
    id: 'f4',
    name: 'Aloo Tikki Burger',
    category: 'Burgers',
    tab: 'Food',
    price: 69,
    store: 'Pure Bites',
    description: 'Crisp aloo tikki, tangy sauce, soft bun.',
  ),
  Product(
    id: 'f5',
    name: 'Bun Samosa',
    category: "Mehar's Special",
    tab: 'Food',
    price: 50,
    store: 'Khana Khajana',
    description: 'Samosa tucked in a soft bun with chutneys.',
  ),
  Product(
    id: 'f6',
    name: 'Pani Wale Gol Gappe',
    category: 'Gol Gappe & Chaat',
    tab: 'Food',
    price: 50,
    store: 'Khana Khajana',
    description: 'Five crisp puris with spiced pani.',
  ),
];

/// All mock products: the 8 catalogue products + the food dishes.
const List<Product> allProducts = [...catalogueProducts, ...foodDishes];

/// "Around you" shelf: fresh picks with a real saving — the discounted
/// catalogue products.
List<Product> get aroundYouProducts =>
    catalogueProducts.where((p) => p.discountPercent != null).toList();

/// "Saved for later" shelf — a subset of the catalogue.
const List<String> savedProductIds = ['p3', 'p6'];

List<Product> get savedProducts =>
    allProducts.where((p) => savedProductIds.contains(p.id)).toList();

/// Categories for the per-department sections (tab = All): one section
/// per department (web `home.templ` `categorySection` — heading = the
/// department name, tiles = that department's categories, first 8).
/// The `.limited` grid shows 6 tiles on a phone.
List<String> get homeDepartments =>
    departments.where((d) => d.name != 'All').map((d) => d.name).toList();

/// Distinct categories of the products in [tab], in first-appearance
/// order.
List<String> categoriesInTab(String tab) {
  final seen = <String>{};
  final out = <String>[];
  for (final p in productsInTab(tab)) {
    if (seen.add(p.category)) out.add(p.category);
  }
  return out;
}

/// First product in a category — its photo is the category tile's
/// artwork (web `categoryVisual` fallback: a photograph of something
/// the category sells).
Product? firstProductInCategory(String category) {
  for (final p in allProducts) {
    if (p.category == category) return p;
  }
  return null;
}

/// True when the named store is closed (INVENTED flags in [shops]).
/// A product from a closed store is "out" for quick-add, per the web
/// `QuickAdd` rule (store closed → grey disc, no add).
bool storeClosedFor(String storeName) =>
    shops.any((s) => s.name == storeName && s.closed);

List<Product> productsInCategory(String category) =>
    allProducts.where((p) => p.category == category).toList();

List<Product> productsInTab(String tab) {
  if (tab == 'All') return allProducts;
  return allProducts.where((p) => p.tab == tab).toList();
}

/// Shops in [tab]: null or 'All' returns every shop.
List<Shop> shopsInTab(String? tab) {
  if (tab == null || tab == 'All') return shops;
  return shops.where((s) => s.tab == tab).toList();
}

class Shop {
  const Shop({
    required this.id,
    required this.name,
    required this.tagline,
    required this.tab,
    this.imageUrl,
    this.closed = false,
  });

  final String id;
  final String name;
  final String tagline;
  final String tab;
  final String? imageUrl;

  /// INVENTED open/closed flags — the seed carries none. Wrap & Give is
  /// the one closed store, per the spec's suggestion.
  final bool closed;
}

/// Shops (6) — verbatim from `backend/seed.go`, plus the two food
/// stores with real menus from `backend/seed_food.go`.
const List<Shop> shops = [
  Shop(
    id: 'velora',
    name: 'Velora Store',
    tagline: 'Trendy fashion, up to 40% off',
    tab: 'All',
    imageUrl:
        'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=400',
  ),
  Shop(
    id: 'gadgethub',
    name: 'GadgetHub',
    tagline: 'Latest electronics & audio',
    tab: 'Electronics',
    imageUrl:
        'https://images.unsplash.com/photo-1498049794561-7780e7231661?w=400',
  ),
  Shop(
    id: 'freshmart',
    name: 'FreshMart',
    tagline: 'Farm-fresh groceries daily',
    tab: 'Grocery',
    imageUrl: 'https://images.unsplash.com/photo-1542838132-92c53300491e?w=400',
  ),
  Shop(
    id: 'spice-kitchen',
    name: 'Spice Kitchen',
    tagline: 'Hot meals in 30 min',
    tab: 'Food',
    imageUrl:
        'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=400',
  ),
  Shop(
    id: 'wrap-give',
    name: 'Wrap & Give',
    tagline: 'Gifts for every occasion',
    tab: 'Gifts',
    imageUrl:
        'https://images.unsplash.com/photo-1513201099705-a9746e1e201f?w=400',
    closed: true,
  ),
  Shop(
    id: 'glowup',
    name: 'GlowUp',
    tagline: 'Skincare & makeup essentials',
    tab: 'Beauty',
    imageUrl:
        'https://images.unsplash.com/photo-1596462502278-27bfdc403348?w=400',
  ),
  Shop(
    id: 'pure-bites',
    name: 'Pure Bites',
    tagline: 'Bite into happiness',
    tab: 'Food',
  ),
  Shop(
    id: 'khana-khajana',
    name: 'Khana Khajana',
    tagline: 'Chaat, chinese and tandoor',
    tab: 'Food',
  ),
];

class Campaign {
  const Campaign({
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.cta,
    required this.background,
    required this.action,
    required this.actionForeground,
    required this.imageAsset,
    this.targetTab,
  });

  final String tag;
  final String title;
  final String subtitle;
  final String cta;
  final Color background;
  final Color action;
  final Color actionForeground;
  final String imageAsset;

  /// Department tab the banner opens (null = whole shop).
  /// INVENTED target mapping — the repo has no seed campaigns (spec §5);
  /// campaign 2's CTA "Shop groceries" implies the Grocery tab.
  final String? targetTab;
}

/// INVENTED campaigns — the repo has no seed campaigns (spec §5).
/// Copy is the spec's fallback banner copy + a department headline;
/// palettes are the spec's Forest/Lime and Berry/Blush presets.
const List<Campaign> campaigns = [
  Campaign(
    tag: 'THE LOCAL EDIT',
    title: 'A little delight, close by.',
    // Subtitle shortened from the spec's fallback copy so title (2
    // lines) + subtitle (1 line) fit the web's 260px banner.
    subtitle: 'A considered edit, nearby.',
    cta: 'Explore the edit',
    background: Color(0xFF143E32),
    action: Color(0xFFC6EE63),
    actionForeground: Color(0xFF143E32),
    imageAsset: 'assets/images/campaign_forest.webp',
  ),
  Campaign(
    tag: 'FRESH PICKS',
    title: 'A fresher kind of everyday.',
    // Shortened (see the first campaign) to fit one line.
    subtitle: 'Farm-fresh groceries, fast.',
    cta: 'Shop groceries',
    background: Color(0xFF5B1D3D),
    action: Color(0xFFF7B7D2),
    actionForeground: Color(0xFF5B1D3D),
    imageAsset: 'assets/images/campaign_berry.webp',
    targetTab: 'Grocery',
  ),
];

/// Search placeholder hints — INVENTED (no season hints in the seed;
/// cycles the department headlines per spec §5).
const String searchPlaceholder = 'Search products, shops and more';

/// One menu section of a store — web `StoreSection`
/// (`store_menu.go`): the menu heading + its dishes, in seed order.
class MenuSection {
  const MenuSection({required this.name, required this.items});

  final String name;
  final List<Product> items;
}

/// Full real menus — verbatim from `backend/seed_food.go` (names,
/// sections and prices exactly as printed; half/full portions are
/// separate lines, as the seed notes). Dishes have no seed photo and
/// no seed description, so `imageUrl` is null and `description` is
/// empty; the card shows the img-ground placeholder. The `foodDishes`
/// above are the same dishes with short display descriptions for the
/// Home rails.
List<MenuSection> _buildMenu(
  String storeId,
  String storeName,
  List<(String, List<(String, int)>)> raw,
) {
  final sections = <MenuSection>[];
  var index = 0;
  for (final (section, dishes) in raw) {
    sections.add(
      MenuSection(
        name: section,
        items: [
          for (final (name, price) in dishes)
            Product(
              id: '$storeId-${index++}',
              name: name,
              category: section,
              tab: 'Food',
              price: price,
              store: storeName,
              description: '',
            ),
        ],
      ),
    );
  }
  return sections;
}

/// Pure Bites — 15 sections, 107 dishes (`pureBitesMenu()`).
final List<MenuSection> pureBitesMenu = _buildMenu(
  'pure-bites',
  'Pure Bites',
  [
    ('Thalis', [
      ('PB Special Thali', 129),
      ('Normal Thali', 99),
      ('Lacha Parantha Thali', 110),
      ('Roti Sabzi Thali', 89),
    ]),
    ('Combos (Rice / Roti)', [
      ('Chana Combo', 79),
      ('Kadi Combo', 89),
      ('Paneer Combo', 99),
      ('Rajma Combo', 79),
      ('Mix Veg Combo', 79),
      ('Soya Champ Combo', 89),
      ('Dal Makhani Combo', 99),
    ]),
    ('Breakfast', [
      ('Chana Bhatura', 99),
      ('Puri Bhaji / Chana Puri', 79),
      ('Aloo Parantha', 39),
      ('Gobhi Parantha', 39),
      ('Mix Parantha', 55),
      ('Paneer Parantha', 60),
      ('Bread Pakora', 79),
    ]),
    ('Main Course', [
      ('Dal Makhani (Half)', 99),
      ('Dal Makhani (Full)', 135),
      ('Mix Veg', 99),
      ('White Chana', 99),
      ('Rajma Masala', 110),
      ('Dal Tadka', 99),
      ('Jeera Aloo', 99),
      ('Aloo Gobhi', 99),
      ('Kadhai Paneer (Half)', 129),
      ('Kadhai Paneer (Full)', 179),
      ('Shahi Paneer (Half)', 129),
      ('Shahi Paneer (Full)', 179),
      ('Mutter Paneer (Half)', 129),
      ('Mutter Paneer (Full)', 169),
      ('Paneer Bhurji', 99),
      ('Paneer Lababdar (Half)', 129),
      ('Paneer Lababdar (Full)', 189),
      ('Masala Mushroom', 159),
      ('Mushroom Kadhai', 169),
      ('Tawa Champ Gravy', 149),
      ('Palak Paneer', 149),
    ]),
    ('Biryani', [
      ('Veg Biryani', 119),
      ('Hyderabadi Biryani', 139),
      ('Paneer Biryani', 139),
      ('Soya Champ Biryani', 129),
    ]),
    ('Burgers', [
      ('Aloo Tikki Burger', 69),
      ('Aloo Cheese Burger', 89),
      ('Double Cheese Burger', 119),
      ('Paneer Tikki Burger', 129),
      ("PB's Special Burger", 129),
    ]),
    ('Sandwiches', [
      ('Cheese Corn Sandwich', 99),
      ('Spinach Corn Sandwich', 119),
      ('Paneer Makhani Sandwich', 129),
      ('Mac and Cheese Sandwich', 119),
      ('Cheese Loaded Sandwich', 129),
      ('Desi Aloo Sandwich', 99),
      ("PB's Special Sandwich", 149),
    ]),
    ('Wraps', [
      ('Aloo Tikki Wrap', 99),
      ('Paneer Wrap', 119),
      ('Mushroom Corn Wrap', 119),
    ]),
    ('French Fries', [
      ('Salted Fries', 79),
      ('Peri Peri Fries', 99),
      ('Cheese Loaded Fries', 119),
      ('Aloo Tikki Loaded Fries', 129),
      ('Paneer Loaded Fries', 139),
    ]),
    ('Pasta', [
      ('White Sauce Pasta', 129),
      ('Red Sauce Pasta', 139),
      ('Mix Sauce Pasta', 139),
    ]),
    ('Mojitos', [
      ('Black Currant Mojito', 89),
      ('Strawberry Mojito', 89),
      ('Blueberry Mojito', 89),
      ('Iced Tea (Lemon / Peach)', 89),
      ('Mint Mojito', 89),
      ('Watermelon Mojito', 89),
      ('Passionfruit Mojito', 89),
      ('Green Apple Mojito', 99),
    ]),
    ('Frappes', [
      ('Hazelnut Frappe', 129),
      ('Mocha Frappe', 139),
      ('Caramel Frappe', 139),
      ('Vanilla Frappe', 139),
      ('Oreo Frappe', 129),
      ('Biscoff Frappe', 139),
    ]),
    ('Shakes', [
      ('Mango Shake', 79),
      ('Vanilla Shake', 89),
      ('Butterscotch Shake', 89),
      ('Vanilla Banana Shake', 89),
      ('Oreo Shake', 99),
      ('KitKat Shake', 99),
      ('Bourbon Shake', 99),
      ('Nutella Shake', 139),
      ('Biscoff Shake', 149),
      ('Blackcurrant Shake', 99),
      ('Strawberry Shake', 99),
      ('Sweet Lassi', 89),
    ]),
    ('Hot Beverages', [
      ('Hot Coffee', 49),
      ('Kullad Tea', 39),
      ('Regular Tea', 29),
      ('Hot Chocolate', 119),
      ('Herbal Tea', 99),
      ('Green Tea', 69),
    ]),
    ('Extras', [
      ('Roti', 8),
      ('Butter Roti', 10),
      ('Parantha', 20),
      ('Lacha Parantha', 25),
      ('Steam Rice', 69),
      ('Green Salad', 69),
      ('Mix Vegetable Raita', 89),
      ('Extra Cheese', 19),
      ('Extra Aloo Tikki', 39),
    ]),
  ],
);

/// Khana Khajana — 14 sections, 118 dishes (`khanaKhajanaMenu()`).
final List<MenuSection> khanaKhajanaMenu = _buildMenu(
  'khana-khajana',
  'Khana Khajana',
  [
    ("Mehar's Special", [
      ('Bun Samosa', 50),
      ('Samosa Chaat (Single)', 50),
      ('Samosa Chaat (Double)', 80),
      ('Special Cholle Tikki Chaat', 100),
      ('Royal Creamy Bhalla', 120),
      ('Patty Kulcha (Maida)', 200),
      ('Patty Kulcha (Atta)', 230),
    ]),
    ('Gol Gappe & Chaat', [
      ('Pani Wale Gol Gappe (5 pcs)', 50),
      ('Stuffed Gol Gappe (5 pcs)', 60),
      ('Tikki Chaat', 80),
      ('Bhalla Papdi Chaat', 120),
      ('Shahi Papdi Chaat', 130),
    ]),
    ('All Day Breakfast', [
      ('Jumbo Puri Chole', 100),
      ('Chole Bhature', 120),
      ('Amritsari Naan (Maida)', 120),
      ('Amritsari Naan (Atta)', 140),
      ('Onion Naan (Maida)', 130),
      ('Onion Naan (Atta)', 140),
      ('Mix Naan (Maida)', 150),
      ('Mix Naan (Atta)', 170),
      ('Gobi Naan (Maida)', 150),
      ('Gobi Naan (Atta)', 170),
      ('Paneer Naan (Maida)', 220),
      ('Paneer Naan (Atta)', 250),
      ('Cheese Kulcha (Maida)', 250),
      ('Cheese Kulcha (Atta)', 270),
    ]),
    ('Chinese', [
      ('Spring Roll', 80),
      ('Veg Noodles', 180),
      ('Honey Chilli Potatoes', 180),
      ('Hakka Noodles', 190),
      ('Chilli Garlic Noodles', 180),
      ('Singapuri Noodles', 200),
      ('Gravy Manchurian', 200),
      ('Paneer Noodles', 220),
      ('Dry Manchurian', 230),
      ('Cheese Corn Rolls', 240),
      ('Mushroom Duplex', 300),
      ('Cheese Chilli', 300),
      ('Crispy Corn', 150),
      ('Paneer Fingers', 300),
      ('Mushroom Chilli', 290),
      ('Veg Fried Rice', 100),
      ('Paneer Fried Rice', 150),
    ]),
    ('Dosa', [
      ('Sambar Vada', 100),
      ('Plain Paper Dosa', 120),
      ('Onion Dosa', 120),
      ('Masala Dosa', 150),
      ('Butter Masala Dosa', 160),
      ('Paneer Dosa', 180),
      ('Butter Paneer Dosa', 200),
    ]),
    ('Sandwiches & Wraps', [
      ('Brown Bread Sandwich', 40),
      ('White Bread Sandwich', 30),
      ('Grilled Veg Sandwich', 120),
      ('Grilled Paneer Sandwich', 150),
      ('Veg Wrap', 100),
      ('Paneer Wrap', 130),
    ]),
    ('Momos & Soup', [
      ('Steamed Veg Momos (10 pcs)', 120),
      ('Fried Veg Momos (10 pcs)', 140),
      ('Hot & Sour Soup', 130),
      ('Veg Manchow Soup', 130),
      ('Lemon Coriander Soup', 130),
      ('Sweet Corn Soup', 130),
    ]),
    ('Rice Bowls (weekends)', [
      ('Special Palak & Chana Bowl', 70),
      ('Rajma & Chawal', 80),
      ('Curry & Chawal', 90),
    ]),
    ('Pizza', [
      ('Simple Cheese Pizza (Small)', 190),
      ('Simple Cheese Pizza (Medium)', 240),
      ('Simple Cheese Pizza (Large)', 350),
      ('Corn & Capsicum Pizza (Small)', 200),
      ('Corn & Capsicum Pizza (Medium)', 280),
      ('Corn & Capsicum Pizza (Large)', 400),
      ('Veg Pizza (Small)', 220),
      ('Veg Pizza (Medium)', 300),
      ('Veg Pizza (Large)', 440),
      ('Veg Supreme Pizza (Small)', 250),
      ('Veg Supreme Pizza (Medium)', 350),
      ('Veg Supreme Pizza (Large)', 480),
      ('Double Cheese Pizza (Small)', 250),
      ('Double Cheese Pizza (Medium)', 350),
      ('Double Cheese Pizza (Large)', 480),
      ('Spicy Paneer Pizza (Small)', 250),
      ('Spicy Paneer Pizza (Medium)', 360),
      ('Spicy Paneer Pizza (Large)', 500),
    ]),
    ('Burgers', [
      ('Aloo Tikki Burger', 60),
      ('Aloo Tikki Burger Combo', 160),
      ('Mix Veg Burger', 70),
      ('Mix Veg Burger Combo', 170),
      ('Jumbo Burger', 120),
      ('Jumbo Burger Combo', 200),
      ('Paneer Supreme Burger', 140),
      ('Paneer Supreme Burger Combo', 220),
      ('Extra Cheese Slice', 30),
    ]),
    ('Fries & Thali', [
      ('Regular Fries', 80),
      ('Peri Peri Fries', 100),
      ('Special Veg Thali', 250),
    ]),
    ('Shakes', [
      ('Vanilla Shake', 140),
      ('Chocolate Shake', 140),
      ('Strawberry Shake', 140),
      ('Cold Coffee', 120),
      ('Oreo Shake', 150),
      ('KitKat Shake', 150),
      ('Milk Badam Can', 150),
      ('Butterscotch Shake', 170),
      ('Pineapple Shake', 140),
      ('Mango Shake', 140),
    ]),
    ('Mocktails & Lassi', [
      ('Fresh Lime Soda', 60),
      ('Garden Mint Mojito', 150),
      ('Ocean Blue Lagoon', 150),
      ('Go Green Apple', 150),
      ('Salted Lassi', 70),
      ('Sweet Lassi', 80),
      ('Mango Lassi', 100),
      ('Rose Lassi', 120),
    ]),
    ('Hot Beverages', [
      ('Adrak Elaichi Tea', 60),
      ('Gur Elaichi Tea', 70),
      ('Masala Tea', 60),
      ('Hot Coffee', 70),
      ('French Vanilla Coffee', 120),
    ]),
  ],
);

/// Generated cover for the food stores (INVENTED — the seed carries no
/// store image for Pure Bites or Khana Khajana). The 6 catalogue shops
/// use their real seed Unsplash image as the cover, like the web
/// (`storeImage(d.Store.ImageURL, 0)`).
const String foodStoreCoverAsset = 'assets/images/store_cover_food.webp';

/// Menu sections for [shop]: the food stores' real menus; the 6
/// catalogue shops show their catalogue products grouped by category
/// (web `GroupStoreProducts` groups by category). A shop with no
/// products (FreshMart in the seed) returns an empty list and the
/// screen shows "No products listed yet".
List<MenuSection> menuSectionsFor(Shop shop) {
  switch (shop.id) {
    case 'pure-bites':
      return pureBitesMenu;
    case 'khana-khajana':
      return khanaKhajanaMenu;
  }
  final sections = <MenuSection>[];
  for (final p in catalogueProducts.where((p) => p.store == shop.name)) {
    final index = sections.indexWhere((s) => s.name == p.category);
    if (index == -1) {
      sections.add(MenuSection(name: p.category, items: [p]));
    } else {
      sections[index].items.add(p);
    }
  }
  return sections;
}

/// Total dishes across both food-store menus: 225 (107 Pure Bites +
/// 118 Khana Khajana). The spec says 226 — the seed file's 226th
/// `dish(` match is the `func dish` definition itself, not a dish.
int get totalMenuDishes =>
    pureBitesMenu.fold(0, (n, s) => n + s.items.length) +
    khanaKhajanaMenu.fold(0, (n, s) => n + s.items.length);

/// Delivery charge — (INVENTED — spec §5 suggests ₹25; the amount is
/// DB-driven (`checkout_charges`) and no seed value exists in the repo).
const int deliveryCharge = 25;

/// One delivery address (spec §1.11 / §5).
class Address {
  const Address({
    required this.label,
    required this.name,
    required this.line,
    required this.city,
    required this.pincode,
    required this.phone,
    this.isDefault = false,
  });

  /// 'Home' / 'Office' / 'Other'.
  final String label;
  final String name;

  /// 'Hostel B, Room 214, Lovely Professional University'.
  final String line;
  final String city;
  final String pincode;
  final String phone;
  final bool isDefault;

  /// 'Line, City Pincode' — the cart's "Deliver to" card line.
  String get summary => '$line, $city $pincode';
}

/// Mock addresses — (INVENTED, spec §5: "Home · Hostel B, Room 214,
/// Lovely Professional University, Phagwara 144411" + one Office
/// address; one default). Name/phone are the mock user's (INVENTED).
const List<Address> mockAddresses = [
  Address(
    label: 'Home',
    name: 'Aarav Sharma',
    line: 'Hostel B, Room 214, Lovely Professional University',
    city: 'Phagwara',
    pincode: '144411',
    phone: '+91 98765 43210',
    isDefault: true,
  ),
  Address(
    label: 'Office',
    name: 'Aarav Sharma',
    line: 'Block C, Innovation Centre, Lovely Professional University',
    city: 'Phagwara',
    pincode: '144411',
    phone: '+91 98765 43210',
  ),
];

/// The default mock address (the first `isDefault` entry, else the
/// first address, else null when there are none).
Address? get defaultMockAddress {
  for (final address in mockAddresses) {
    if (address.isDefault) return address;
  }
  return mockAddresses.isEmpty ? null : mockAddresses.first;
}
