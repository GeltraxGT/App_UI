import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../theme.dart';
import '../widgets/product_card.dart';
import '../widgets/screen_header.dart';
import 'product_screen.dart';

/// Collection / Shop — `GET /shop` (`?tab=`, `?category=`, `?sort=`,
/// `?page=`), spec §1.6. Web `shop.templ` + `collection.templ` govern:
/// sort dropdown (Relevance / Price: low to high / Price: high to low /
/// Name A–Z) + "N products" count; category list ("All" + the
/// categories in the scoped catalogue, selected = lime/50); product
/// grid, 2 columns, 48 per page on the web — the phone pattern is
/// "Show more" infinite-style (the web's numbered circles are
/// desktop), first 12 then 12 more per tap; empty states verbatim.
///
/// Scope: [tab] filters by product.tab; [category] filters by
/// product.category; "All" shows everything in scope.
///
/// Micro animations (transform/opacity only, user-initiated <300ms):
/// - Staggered grid entrances on first paint only: cards fade + rise
///   12px, 40ms stagger, 220ms each.
/// - Filter bottom sheet: slide-up 250ms + scrim fade.
/// - Sort/filter change: grid cross-fades 150ms.
/// When `MediaQuery.accessibleNavigation` is set, entrances are
/// skipped and the sheet fades instead of sliding.
class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key, this.tab, this.category});

  /// Department scope (product.tab). Null = all departments.
  final String? tab;

  /// Initial category filter (product.category). Null = "All".
  final String? category;

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen>
    with SingleTickerProviderStateMixin {
  /// Sort values — the web `sortOptions()` values in
  /// `collection/sort.templ`.
  static const String _sortRelevance = '';
  static const String _sortPriceAsc = 'price_asc';
  static const String _sortPriceDesc = 'price_desc';
  static const String _sortNameAsc = 'name_asc';

  static const Map<String, String> _sortLabels = {
    _sortRelevance: 'Relevance',
    _sortPriceAsc: 'Price: low to high',
    _sortPriceDesc: 'Price: high to low',
    _sortNameAsc: 'Name A–Z',
  };

  /// Phone page size — the Home "Discover" grid loads 12 per step
  /// (spec §1.1.9); the web shop page is 48 per page.
  static const int _pageSize = 12;

  String _sort = _sortRelevance;

  /// '' = "All"; otherwise the selected category name.
  late String _selectedCategory;

  /// Set by the scoped-empty "Browse all" — resets the scope to All.
  /// (INVENTED behaviour: the web "Browse all" goes to `/shop`; here
  /// there is no route to push to, so the scope resets in place.)
  String? _tabOverride;

  int _shown = _pageSize;

  late final AnimationController _entranceController;
  bool _entranceStarted = false;
  bool _entranceDone = false;

  /// Cards animated on first paint (the first page at first paint).
  int _entranceCount = 0;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.category ?? '';
    _entranceController = AnimationController(vsync: this);
    _entranceController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _entranceDone = true);
      }
    });
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  String get _effectiveTab => _tabOverride ?? widget.tab ?? 'All';

  /// The scoped catalogue: the tab's products, in seed order.
  List<Product> get _scoped => productsInTab(_effectiveTab);

  /// Categories present in the scoped catalogue, first-appearance
  /// order (web `filterBody` lists the scope's categories).
  List<String> get _categories => categoriesInTab(_effectiveTab);

  /// Scoped products after the category filter, in seed order.
  List<Product> get _filtered {
    final scoped = _scoped;
    if (_selectedCategory.isEmpty) return scoped;
    return scoped.where((p) => p.category == _selectedCategory).toList();
  }

  List<Product> get _sorted {
    final list = List<Product>.of(_filtered);
    switch (_sort) {
      case _sortPriceAsc:
        list.sort((a, b) => a.price.compareTo(b.price));
      case _sortPriceDesc:
        list.sort((a, b) => b.price.compareTo(a.price));
      case _sortNameAsc:
        list.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
    }
    return list;
  }

  /// Products currently on screen (first [_shown] of the sorted list).
  List<Product> get _visible {
    final sorted = _sorted;
    return sorted.take(_shown).toList();
  }

  int get _remaining => _sorted.length - _visible.length;

  /// Header title — the scope name (web breadcrumbs `Shop / <name>`).
  /// (INVENTED: the web has no single h1 for the shop page; the
  /// scope name is the honest title for the phone header.)
  String get _title {
    if (_tabOverride != null) return 'Shop';
    if (widget.category != null && widget.category!.isNotEmpty) {
      return widget.category!;
    }
    final tab = widget.tab;
    if (tab != null && tab != 'All') return tab;
    return 'Shop';
  }

  void _startEntranceIfNeeded() {
    if (_entranceStarted) return;
    _entranceStarted = true;
    if (MediaQuery.of(context).accessibleNavigation) {
      // Reduced motion: no entrance animation at all.
      _entranceDone = true;
      return;
    }
    final count = _visible.length;
    if (count == 0) return;
    _entranceCount = count;
    _entranceController.duration = Duration(
      milliseconds: 40 * (count - 1) + 220,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _entranceController.forward();
    });
  }

  void _applyCategory(String category) {
    setState(() {
      _selectedCategory = category;
      _shown = _pageSize;
    });
  }

  void _browseAll() {
    setState(() {
      _tabOverride = 'All';
      _selectedCategory = '';
      _shown = _pageSize;
    });
  }

  Future<void> _openFilterSheet() async {
    final reduceMotion = MediaQuery.of(context).accessibleNavigation;
    final picked = await showGeneralDialog<String>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      barrierDismissible: true,
      barrierLabel: 'Close filters',
      // Filter bottom sheet: slide-up 250ms + scrim fade (fade-only
      // when reduced motion is requested).
      transitionDuration: Duration(
        milliseconds: reduceMotion ? 150 : 250,
      ),
      pageBuilder: (dialogContext, _, _) => _FilterSheet(
        categories: _categories,
        selected: _selectedCategory,
      ),
      transitionBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOut,
        );
        if (reduceMotion) {
          return FadeTransition(opacity: curved, child: child);
        }
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );
      },
    );
    if (picked != null && mounted) _applyCategory(picked);
  }

  Widget _card(Product product, int index) {
    final card = InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ProductDetailScreen(
            product: product,
            heroTag: 'shop-${product.id}',
          ),
        ),
      ),
      borderRadius: BorderRadius.circular(AppRadii.def),
      child: ProductCard(product: product),
    );
    if (_entranceDone || index >= _entranceCount) return card;
    final total = _entranceController.duration!.inMilliseconds;
    final start = index * 40;
    final animation = CurvedAnimation(
      parent: _entranceController,
      curve: Interval(
        start / total,
        (start + 220) / total,
        curve: Curves.easeOut,
      ),
    );
    // Staggered grid entrance, first paint only: fade + rise 12px,
    // 40ms stagger, 220ms each.
    return AnimatedBuilder(
      animation: animation,
      builder: (_, child) => Opacity(
        opacity: animation.value,
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - animation.value)),
          child: child,
        ),
      ),
      child: card,
    );
  }

  Widget _grid(List<Product> visible) {
    return GridView.builder(
      key: ValueKey('collection-grid-$_sort-$_selectedCategory-$_shown'),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1 / 2,
      ),
      itemCount: visible.length,
      itemBuilder: (context, index) => _card(visible[index], index),
    );
  }

  Widget _emptyState({
    required String title,
    required String message,
    required VoidCallback onBrowseAll,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Column(
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              size: 48,
              color: AppColors.muted,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontFamily: AppText.uiFont,
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(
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
                onPressed: onBrowseAll,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.strong,
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(
                    fontFamily: AppText.uiFont,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                ),
                child: const Text('Browse all'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scoped = _scoped;
    final visible = _visible;
    final filteredCount = _sorted.length;
    _startEntranceIfNeeded();
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ScreenHeader(title: _title),
              const SizedBox(height: 8),
              // Toolbar: Filter button + sort dropdown + "N products"
              // count (web `shop.templ` toolbar: sort + count
              // `ml-auto`; the Filter button is the mobile Filters
              // component).
              Row(
                children: [
                  SizedBox(
                    height: 44,
                    child: OutlinedButton.icon(
                      key: const ValueKey('collection-filter-button'),
                      onPressed: _openFilterSheet,
                      icon: const Icon(Icons.filter_list, size: 18),
                      label: const Text('Filter'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.text,
                        side: const BorderSide(color: AppColors.track),
                        backgroundColor: AppColors.surface,
                        textStyle: const TextStyle(
                          fontFamily: AppText.uiFont,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: PopupMenuButton<String>(
                      key: const ValueKey('collection-sort-button'),
                      initialValue: _sort,
                      onSelected: (value) {
                        setState(() {
                          _sort = value;
                          _shown = _pageSize;
                        });
                      },
                      color: AppColors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppRadii.featured,
                        ),
                      ),
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          border: Border.all(color: AppColors.track),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                _sortLabels[_sort]!,
                                style: AppText.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.keyboard_arrow_down,
                              size: 16,
                              color: AppColors.muted,
                            ),
                          ],
                        ),
                      ),
                      itemBuilder: (_) => _sortLabels.entries.map((entry) {
                        final selected = entry.key == _sort;
                        return PopupMenuItem<String>(
                          key: ValueKey('sort-${entry.key}'),
                          value: entry.key,
                          child: Text(
                            entry.value,
                            style: AppText.body.copyWith(
                              fontWeight: selected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: selected
                                  ? AppColors.strong
                                  : AppColors.text,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  if (filteredCount > 0) ...[
                    const SizedBox(width: 8),
                    Text(
                      '$filteredCount products',
                      key: const ValueKey('collection-count'),
                      style: AppText.small.copyWith(color: AppColors.muted),
                      maxLines: 1,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              if (scoped.isEmpty)
                // Scoped empty — web `collection.templ`:
                // `Nothing in <name> yet` / "Check back soon — new
                // items are added regularly."
                _emptyState(
                  title: 'Nothing in $_title yet',
                  message:
                      'Check back soon — new items are added regularly.',
                  onBrowseAll: _browseAll,
                )
              else if (filteredCount == 0)
                // Filtered empty — web `shop.templ`:
                // "Nothing here yet" / "No products match your
                // filters. Try a different category or search."
                // "Browse all" goes to unscoped `/shop` — it resets
                // the tab too (`_browseAll`), not just the category.
                _emptyState(
                  title: 'Nothing here yet',
                  message: 'No products match your filters. '
                      'Try a different category or search.',
                  onBrowseAll: _browseAll,
                )
              else ...[
                // Sort/filter change: grid cross-fades 150ms
                // (instant when accessible navigation is set).
                AnimatedSwitcher(
                  duration: MediaQuery.of(context).accessibleNavigation
                      ? Duration.zero
                      : const Duration(milliseconds: 150),
                  transitionBuilder: (child, animation) =>
                      FadeTransition(opacity: animation, child: child),
                  child: _grid(visible),
                ),
                if (_remaining > 0) ...[
                  const SizedBox(height: 24),
                  Center(
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton(
                        key: const ValueKey('collection-show-more'),
                        onPressed: () {
                          setState(() => _shown += _pageSize);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.strong,
                          side: const BorderSide(color: AppColors.track),
                          backgroundColor: AppColors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(23),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Show $_remaining more',
                              style: const TextStyle(
                                fontFamily: AppText.uiFont,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.keyboard_arrow_down,
                              size: 18,
                              color: AppColors.strong,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The filter bottom sheet — web `collection/filters.templ` mobile
/// drawer: full-width sheet from the bottom, max 80vh, rounded top,
/// "Filter" heading + close X, category list, full-width forest
/// "Apply" button. Selection is pending until Apply; dismissing
/// (scrim / X) discards it. Returns the picked category ('' = All)
/// or null when dismissed.
class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.categories, required this.selected});

  final List<String> categories;
  final String selected;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _pending;

  @override
  void initState() {
    super.initState();
    _pending = widget.selected;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.8,
          ),
          decoration: BoxDecoration(
            color: AppColors.canvas,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadii.featured),
            ),
            boxShadow: AppShadows.raised,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Filter',
                        style: AppText.section,
                      ),
                    ),
                    SizedBox(
                      width: 44,
                      height: 44,
                      child: IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close, size: 20),
                        color: AppColors.muted,
                        tooltip: 'Close filters',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text('Category', style: AppText.label),
                const SizedBox(height: 8),
                ..._rows(),
                const SizedBox(height: 16),
                SizedBox(
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(_pending),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.forest,
                      foregroundColor: Colors.white,
                      textStyle: const TextStyle(
                        fontFamily: AppText.uiFont,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      shape: const StadiumBorder(),
                    ),
                    child: const Text('Apply'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// "All" + one row per category — web `filterBody`: selected =
  /// lime/50 + semibold, otherwise plain on hover.
  List<Widget> _rows() {
    final names = <String>['', ...widget.categories];
    final rows = <Widget>[];
    for (var i = 0; i < names.length; i++) {
      final name = names[i];
      final selected = _pending == name;
      rows.add(
        InkWell(
          key: ValueKey(
            'filter-category-${name.isEmpty ? 'all' : name}',
          ),
          onTap: () => setState(() => _pending = name),
          borderRadius: BorderRadius.circular(AppRadii.small),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.lime.withValues(alpha: 0.5)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadii.small),
            ),
            child: Text(
              name.isEmpty ? 'All' : name,
              style: AppText.body.copyWith(
                fontWeight:
                    selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      );
      if (i < names.length - 1) rows.add(const SizedBox(height: 2));
    }
    return rows;
  }
}
