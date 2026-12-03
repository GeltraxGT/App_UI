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
    hasOptions: true,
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
    hasOptions: true,
  ),
];

/// A few real dishes from `backend/seed_food.go` so the food rails are
/// not empty. No seed photos exist for dishes — imageUrl is null and the
/// card shows the img-ground placeholder.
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
  });

  final String tag;
  final String title;
  final String subtitle;
  final String cta;
  final Color background;
  final Color action;
  final Color actionForeground;
  final String imageAsset;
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
  ),
];

/// Search placeholder hints — INVENTED (no season hints in the seed;
/// cycles the department headlines per spec §5).
const String searchPlaceholder = 'Search products, shops and more';
