import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../theme.dart';
import '../widgets/product_card.dart';
import '../widgets/screen_header.dart';
import 'product_screen.dart';

/// Store detail — `GET /store/{name}`, spec §1.3. Web `stores.templ`
/// `StorePage`/`storeBody` governs: back disc, 160px cover (24px
/// radius, object-contain), 38px serif name, 16px muted tagline,
/// amber closed banner, "Local delivery" + "Online or cash" chips,
/// "Menu"/"Products" heading + count, in-shop search, category
/// links, one 2-col grid per section, "No matching items" empty
/// state, floating "Menu" button opening the category sheet.
///
/// No bottom nav on this page: the web wraps it in `withTopBar`
/// ("a screen that has no bottom bar").
///
/// Category links: the web renders the category nav only on desktop
/// (`hidden lg:flex`); on a phone the categories live ONLY in the
/// Menu sheet — that is why the floating Menu button exists. There
/// is no inline category row on phones (an earlier build showed one
/// as a "phone adaptation"; the comparison agent flagged it and it
/// was removed — the web template governs).
class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key, required this.shop});

  final Shop shop;

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  final _scrollController = ScrollController();
  final _resultsKey = GlobalKey();
  final Map<String, GlobalKey> _sectionKeys = {};

  /// '' = every section; otherwise the selected section name.
  String _selectedCategory = '';

  String _query = '';

  bool _menuOpen = false;

  /// Whether the search field is focused — the web field is
  /// `ring-1 ring-strong/15 focus-within:ring-2 focus-within:ring-strong`.
  bool _searchFocused = false;

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(() {
      if (!mounted) return;
      final focused = _searchFocus.hasFocus;
      if (focused != _searchFocused) {
        setState(() => _searchFocused = focused);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  List<MenuSection> get _sections => menuSectionsFor(widget.shop);

  /// Web `StoreSearchMatches` (`shop/store_search.go`): every word
  /// of the query must appear in "name + category + group"
  /// (lowercased). The group is the classification group; the mock
  /// uses the section name as the group. (An earlier build appended
  /// a literal `' Food'` to every product, so searching "food"
  /// matched the whole menu — the comparison agent flagged it.)
  bool _matches(Product product, String section) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return true;
    final text =
        '${product.name} ${product.category} $section'.toLowerCase();
    return query.split(RegExp(r'\s+')).every(text.contains);
  }

  /// Sections after the category + search filters, with empty
  /// sections dropped (web hides sections with zero matches).
  List<MenuSection> get _visibleSections {
    final out = <MenuSection>[];
    for (final section in _sections) {
      if (_selectedCategory.isNotEmpty &&
          section.name != _selectedCategory) {
        continue;
      }
      final items =
          section.items.where((p) => _matches(p, section.name)).toList();
      if (items.isNotEmpty) {
        out.add(MenuSection(name: section.name, items: items));
      }
    }
    return out;
  }

  /// Matching items in [section] under the current query (ignores
  /// the category selection) — the category link counts.
  int _countIn(String sectionName) {
    final section = _sections.firstWhere((s) => s.name == sectionName);
    return section.items.where((p) => _matches(p, section.name)).length;
  }

  int get _totalCount =>
      _visibleSections.fold(0, (n, s) => n + s.items.length);

  int get _allCount =>
      _sections.fold(0, (n, s) => n + _countIn(s.name));

  GlobalKey _keyFor(String section) =>
      _sectionKeys.putIfAbsent(section, () => GlobalKey());

  void _selectCategory(String name) {
    setState(() => _selectedCategory = name);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = name.isEmpty
          ? _resultsKey.currentContext
          : _keyFor(name).currentContext;
      if (context != null) {
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 300),
          alignment: 0.0,
        );
      }
    });
  }

  /// The field's X clears the query only and keeps the focus in the
  /// field — the web does `search(''); $refs.shopSearch.focus()`;
  /// the category stays selected.
  void _clearQuery() {
    _searchController.clear();
    setState(() => _query = '');
    _searchFocus.requestFocus();
  }

  /// The empty-state "Clear search" resets both — the web does
  /// `active = ''; search('')`.
  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedCategory = '';
    });
  }

  /// The Menu sheet (web `store-category-menu` dialog): a floating
  /// panel, `min(320px, 100vw-48px)` wide, bottom-right (20px off
  /// the bottom-right corner), 24px radius on all corners, with the
  /// Close button below the panel, right-aligned. Tapping the
  /// backdrop closes it, as on the web.
  Future<void> _openMenu() async {
    setState(() => _menuOpen = true);
    final width = math.min(320.0, MediaQuery.sizeOf(context).width - 48);
    await showGeneralDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      barrierDismissible: true,
      barrierLabel: 'Close menu',
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (dialogContext, _, _) => Material(
        color: Colors.transparent,
        child: Align(
          alignment: Alignment.bottomRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 20, bottom: 20),
            child: SizedBox(
              width: width,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: AppShadows.raised,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight:
                            MediaQuery.sizeOf(context).height - 140,
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: _sheetRows(
                            onPick: (name) {
                              Navigator.of(dialogContext).pop();
                              _selectCategory(name);
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: SizedBox(
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            Navigator.of(dialogContext).pop(),
                        icon: const Icon(Icons.close, size: 20),
                        label: const Text('Close'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.strong,
                          foregroundColor: Colors.white,
                          textStyle: const TextStyle(
                            fontFamily: AppText.uiFont,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppRadii.featured,
                            ),
                          ),
                          padding:
                              const EdgeInsets.symmetric(horizontal: 20),
                          elevation: 6,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (mounted) setState(() => _menuOpen = false);
  }

  /// Rows for the Menu sheet, with 4px gaps (web nav
  /// `flex flex-col gap-1`): "All items" + one row per section,
  /// each with its live count under the current query.
  List<Widget> _sheetRows({required void Function(String name) onPick}) {
    final rows = <Widget>[
      _MenuCategoryRow(
        key: const ValueKey('menu-category-all'),
        label: 'All items',
        count: _allCount,
        selected: _selectedCategory.isEmpty,
        onTap: () => onPick(''),
      ),
    ];
    for (final section in _sections) {
      rows.add(
        _MenuCategoryRow(
          key: ValueKey('menu-category-${section.name}'),
          label: section.name,
          count: _countIn(section.name),
          selected: _selectedCategory == section.name,
          onTap: () => onPick(section.name),
        ),
      );
    }
    final out = <Widget>[];
    for (var i = 0; i < rows.length; i++) {
      if (i > 0) out.add(const SizedBox(height: 4));
      out.add(rows[i]);
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final shop = widget.shop;
    final sections = _sections;
    final isFood = shop.tab == 'Food';
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BackDisc(),
              const SizedBox(height: 12),
              // Cover: 160px tall, 24px radius, object-contain (web
              // `storeImage(d.Store.ImageURL, 0)`). The cover wrapper
              // has no background — the canvas shows through the
              // letterbox. Catalogue shops use their seed image;
              // food stores have none in the seed and use the
              // generated cover asset.
              Container(
                height: 160,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                ),
                clipBehavior: Clip.antiAlias,
                child: SizedBox(
                  width: double.infinity,
                  child: NetworkPhoto(
                    imageUrl: shop.imageUrl,
                    assetPath: shop.imageUrl == null
                        ? foodStoreCoverAsset
                        : null,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                shop.name,
                style: AppText.display.copyWith(fontSize: 38),
              ),
              if (shop.tagline.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  shop.tagline,
                  style: AppText.bodyMuted.copyWith(
                    fontSize: 16,
                    height: 24 / 16,
                  ),
                ),
              ],
              if (shop.closed) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadii.small),
                  ),
                  child: const Text(
                    'Closed today. Browse the menu and come back '
                    'tomorrow to order.',
                    style: TextStyle(
                      fontFamily: AppText.uiFont,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.warning,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              const Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _InfoChip(icon: Icons.local_shipping_outlined, label: 'Local delivery'),
                  _InfoChip(icon: Icons.account_balance_wallet_outlined, label: 'Online or cash'),
                ],
              ),
              if (sections.isEmpty) ...[
                const SizedBox(height: 40),
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Text(
                      'No products listed yet',
                      style: AppText.bodyMuted,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ] else ...[
                const SizedBox(height: 40),
                Row(
                  key: _resultsKey,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      isFood ? 'Menu' : 'Products',
                      key: const ValueKey('store-menu-heading'),
                      style: AppText.display.copyWith(fontSize: 30),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '($_totalCount)',
                      key: const ValueKey('store-menu-count'),
                      style: AppText.bodyMuted.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // In-shop search (web: min-h-12, max-w-620, 12px
                // radius, surface, ring-1 strong/15, focus ring-2
                // strong).
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadii.small),
                      border: Border.all(
                        color: _searchFocused
                            ? AppColors.strong
                            : AppColors.strong.withValues(alpha: 0.15),
                        width: _searchFocused ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search,
                          size: 20,
                          color: AppColors.muted,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            key: const ValueKey('store-search'),
                            controller: _searchController,
                            focusNode: _searchFocus,
                            onChanged: (value) =>
                                setState(() => _query = value),
                            style: AppText.body.copyWith(fontSize: 15),
                            decoration: InputDecoration(
                              hintText: 'Search in ${shop.name}',
                              hintStyle: AppText.body.copyWith(
                                fontSize: 15,
                                color: AppColors.muted,
                              ),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        if (_query.isNotEmpty)
                          SizedBox(
                            width: 44,
                            height: 44,
                            child: IconButton(
                              onPressed: _clearQuery,
                              icon: const Icon(Icons.close, size: 16),
                              color: AppColors.muted,
                              tooltip: 'Clear shop search',
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                // No inline category row on phones: the web nav is
                // `hidden lg:flex`; the 32px gap is the web's
                // products `mt-8`.
                const SizedBox(height: 32),
                if (_totalCount == 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: Center(
                      child: Column(
                        children: [
                          const Text(
                            'No matching items',
                            style: TextStyle(
                              fontFamily: AppText.uiFont,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Try a different item name or clear your '
                            'search to browse this shop.',
                            style: TextStyle(
                              fontFamily: AppText.uiFont,
                              fontSize: 14,
                              height: 20 / 14,
                              color: AppColors.muted,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 44,
                            child: ElevatedButton(
                              onPressed: _clearSearch,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.strong,
                                foregroundColor: Colors.white,
                                textStyle: const TextStyle(
                                  fontFamily: AppText.uiFont,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                                shape: const StadiumBorder(),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                              ),
                              child: const Text('Clear search'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ..._visibleSections.map((section) {
                    final key = _keyFor(section.name);
                    return Padding(
                      key: key,
                      padding: const EdgeInsets.only(bottom: 40),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Flexible(
                                child: Text(
                                  section.name,
                                  style: const TextStyle(
                                    fontFamily: AppText.uiFont,
                                    fontSize: 21,
                                    fontWeight: FontWeight.w600,
                                    height: 28 / 21,
                                    color: AppColors.text,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '(${section.items.length})',
                                style: AppText.bodyMuted.copyWith(
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 16,
                              childAspectRatio: 1 / 2,
                            ),
                            itemCount: section.items.length,
                            itemBuilder: (context, index) {
                              final product = section.items[index];
                              return ProductCard(
                                product: product,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => ProductDetailScreen(
                                        product: product,
                                        heroTag: 'store-${product.id}',
                                      ),
                                    ),
                                  );
                                },
                                heroTag: 'store-${product.id}',
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ],
          ),
        ),
      ),
      // Floating "Menu" button (phone only on the web, `lg:hidden`):
      // 56px tall, rounded-full, strong, white text + menu icon,
      // raised shadow, 20px off the bottom-right corner. Only when
      // the store has products (the web renders it in the products
      // branch, not for an empty store).
      floatingActionButton: sections.isEmpty || _menuOpen
          ? null
          : Padding(
              padding: const EdgeInsets.only(right: 4, bottom: 4),
              child: SizedBox(
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _openMenu,
                  icon: const Icon(Icons.menu, size: 20),
                  label: const Text('Menu'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.strong,
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(
                      fontFamily: AppText.uiFont,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    elevation: 6,
                  ),
                ),
              ),
            ),
    );
  }
}

/// Web `infoChip`: white pill, 18px radius, 13px icon + 12px
/// semibold label.
class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadii.featured),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.text),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontFamily: AppText.uiFont,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }
}

/// One Menu-sheet link — web `.store-floating-menu nav a`:
/// transparent background, 16px text, min-height 52px, padding
/// 12px/14px, label left + count right (count 15px). Selected =
/// bg #E4F7B4 + strong text + weight 700. (The desktop
/// `storeCategoryLink` style — strong bg, white text — belongs to
/// the desktop nav, not the sheet.)
class _MenuCategoryRow extends StatelessWidget {
  const _MenuCategoryRow({
    super.key,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.small),
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.limePale : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadii.small),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: AppText.uiFont,
                  fontSize: 16,
                  height: 24 / 16,
                  fontWeight:
                      selected ? FontWeight.w700 : FontWeight.w500,
                  color: AppColors.strong,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '$count',
              style: TextStyle(
                fontFamily: AppText.uiFont,
                fontSize: 15,
                fontWeight:
                    selected ? FontWeight.w700 : FontWeight.w500,
                color: AppColors.strong,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
