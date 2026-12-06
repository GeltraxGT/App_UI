import 'dart:async';

import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../theme.dart';
import '../widgets/product_card.dart';
import '../widgets/screen_header.dart';
import 'product_screen.dart';

/// Search — spec §1.5 (`GET /search`, also `?q=`, `?tab=`), from
/// `templates/pages/search.templ` + `templates/fragments/search/`:
/// a back button and a rounded search field (floating label
/// "Search products, shops" or "Search in `tab`", clear X once
/// something is typed, autofocus when the query is empty), the
/// "In `tab`" chip that drops the department scope, then the results
/// body — live results 250ms after typing stops, the hint board
/// when nothing is typed, and the no-results empty state.
///
/// ProductCard has no onTap of its own (it is shared and unedited),
/// so cards are wrapped in an InkWell here that opens the product
/// detail screen with heroTag 'search-`id`'.
///
/// Micro animations (transform/opacity only, under 300ms; reduced to
/// fades/none when MediaQuery.accessibleNavigation is set):
/// 1. Floating label ride — 150ms.
/// 2. Live results fade in — 150ms (AnimatedSwitcher).
/// 3. Skeleton shimmer while loading — opacity pulse, ~600ms cycle,
///    skeletonA↔skeletonB.
/// 4. Staggered result entrances on first paint only — fade+rise
///    12px, 40ms stagger, 220ms.
/// 5. Sort change — results cross-fade 150ms (same AnimatedSwitcher).
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialQuery, this.tab});

  /// The `?q=` value the screen opens with, if any.
  final String? initialQuery;

  /// The `?tab=` department scope, if any.
  final String? tab;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

enum _SearchSort { bestMatch, priceLow, priceHigh, discount }

extension on _SearchSort {
  String get label {
    switch (this) {
      case _SearchSort.bestMatch:
        return 'Best match';
      case _SearchSort.priceLow:
        return 'Price: low to high';
      case _SearchSort.priceHigh:
        return 'Price: high to low';
      case _SearchSort.discount:
        return 'Biggest discount';
    }
  }
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  String? _tab;
  String _query = '';
  _SearchSort _sort = _SearchSort.bestMatch;
  List<Product> _results = const [];
  bool _loading = false;
  Timer? _debounceTimer;
  Timer? _mockDelayTimer;

  /// Staggered entrances run on the first results paint only.
  bool _staggerArmed = true;

  @override
  void initState() {
    super.initState();
    _tab = widget.tab;
    _controller = TextEditingController(text: widget.initialQuery ?? '');
    _focusNode = FocusNode();
    if (_controller.text.isNotEmpty) {
      _query = _controller.text;
      _scheduleSearch();
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _mockDelayTimer?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String get _label =>
      _tab != null && _tab!.isNotEmpty ? 'Search in $_tab' : 'Search products, shops';

  bool get _inScope =>
      _tab != null && _tab!.isNotEmpty && _tab != 'All';

  /// Search matches product name, store, and category
  /// (case-insensitive, substring). Scoped to the tab when set.
  List<Product> _match(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    final pool = _inScope
        ? allProducts.where((p) => p.tab == _tab)
        : allProducts;
    return pool
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.store.toLowerCase().contains(q) ||
              p.category.toLowerCase().contains(q),
        )
        .toList();
  }

  List<Product> _sorted(List<Product> results) {
    final sorted = List<Product>.of(results);
    switch (_sort) {
      case _SearchSort.bestMatch:
        break;
      case _SearchSort.priceLow:
        sorted.sort((a, b) => a.price.compareTo(b.price));
      case _SearchSort.priceHigh:
        sorted.sort((a, b) => b.price.compareTo(a.price));
      case _SearchSort.discount:
        sorted.sort(
          (a, b) => (b.discountPercent ?? -1).compareTo(
            a.discountPercent ?? -1,
          ),
        );
    }
    return sorted;
  }

  void _onTextChanged() {
    _debounceTimer?.cancel();
    _mockDelayTimer?.cancel();
    final text = _controller.text;
    if (text.trim().isEmpty) {
      // Back to the hint board at once — no loading state.
      setState(() {
        _query = '';
        _results = const [];
        _loading = false;
      });
      return;
    }
    _scheduleSearch();
  }

  void _scheduleSearch() {
    // Live results 250ms after typing stops (web `hx-trigger`
    // "input changed delay:250ms").
    _debounceTimer = Timer(const Duration(milliseconds: 250), _executeSearch);
  }

  void _executeSearch() {
    // Mock 250ms fetch delay, shown as a skeleton shimmer.
    setState(() => _loading = true);
    _mockDelayTimer = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      setState(() {
        _query = _controller.text;
        _results = _sorted(_match(_query));
        _loading = false;
      });
    });
  }

  void _clearQuery() {
    _debounceTimer?.cancel();
    _mockDelayTimer?.cancel();
    _controller.clear();
    _focusNode.requestFocus();
    setState(() {
      _query = '';
      _results = const [];
      _loading = false;
    });
  }

  void _dropScope() {
    _debounceTimer?.cancel();
    _mockDelayTimer?.cancel();
    setState(() {
      _tab = null;
      _results = _sorted(_match(_query));
    });
  }

  /// "Browse all products" (no-results button): clears the query AND
  /// drops the tab scope, landing on the unscoped hint board (spec
  /// §1.5 — the button goes to `/search`). Unlike `_clearQuery`,
  /// which the field's clear-X uses and which correctly keeps the
  /// scope, this one resets `_tab` too.
  void _browseAllProducts() {
    _debounceTimer?.cancel();
    _mockDelayTimer?.cancel();
    _controller.clear();
    setState(() {
      _tab = null;
      _query = '';
      _results = const [];
      _loading = false;
    });
  }

  void _scopeToTab(String tab) {
    _debounceTimer?.cancel();
    _mockDelayTimer?.cancel();
    _controller.clear();
    setState(() {
      _tab = tab;
      _query = '';
      _results = const [];
      _loading = false;
    });
  }

  void _searchCategory(String category) {
    _debounceTimer?.cancel();
    _mockDelayTimer?.cancel();
    _controller.text = category;
    _executeSearch();
  }

  void _openProduct(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailScreen(
          product: product,
          heroTag: 'search-${product.id}',
        ),
      ),
    );
  }

  /// "Popular right now" picks — spec §5: p3, p6, p1 (INVENTED pick).
  /// Scoped to the tab when one is set.
  List<Product> get _picks {
    const pickIds = ['p3', 'p6', 'p1']; // (INVENTED)
    final picks = pickIds
        .map((id) => allProducts.firstWhere((p) => p.id == id))
        .where((p) => !_inScope || p.tab == _tab)
        .toList();
    return picks;
  }

  String get _countText {
    if (_results.length == 1) {
      return '1 result for "$_query"';
    }
    return '${_results.length} results for "$_query"';
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).accessibleNavigation;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSearchRow(reduceMotion),
                if (_inScope) ...[
                  const SizedBox(height: 12),
                  _buildScopeChip(),
                ],
                const SizedBox(height: 4),
                _buildBody(reduceMotion),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchRow(bool reduceMotion) {
    return Row(
      children: [
        const BackDisc(),
        const SizedBox(width: 12),
        Expanded(child: _buildSearchField(reduceMotion)),
      ],
    );
  }

  /// Rounded search field (web: h-14, rounded-[24px], surface).
  /// The label sits in the field until it is focused or filled, then
  /// rides above the value (150ms, web `transition-all duration-150`;
  /// instant when reduced motion is requested).
  Widget _buildSearchField(bool reduceMotion) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppShadows.tactile,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const Icon(Icons.search, size: 18, color: AppColors.muted),
          const SizedBox(width: 10),
          Expanded(
            child: Stack(
              children: [
                TextField(
                  key: const ValueKey('search-field'),
                  controller: _controller,
                  focusNode: _focusNode,
                  autofocus:
                      widget.initialQuery == null ||
                      widget.initialQuery!.isEmpty,
                  onChanged: (_) => _onTextChanged(),
                  style: const TextStyle(
                    fontFamily: AppText.uiFont,
                    fontSize: 16,
                    color: AppColors.text,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.only(top: 20),
                  ),
                  textInputAction: TextInputAction.search,
                ),
                // Floating label — pointer-transparent so taps land
                // on the field.
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedBuilder(
                      animation: Listenable.merge([
                        _controller,
                        _focusNode,
                      ]),
                      builder: (context, _) {
                        final floated =
                            _focusNode.hasFocus ||
                            _controller.text.isNotEmpty;
                        return AnimatedAlign(
                          duration: reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 150),
                          curve: Curves.easeOut,
                          alignment: floated
                              ? Alignment.topLeft
                              : Alignment.centerLeft,
                          child: Padding(
                            padding: EdgeInsets.only(
                              top: floated ? 8 : 0,
                            ),
                            child: AnimatedDefaultTextStyle(
                              duration: reduceMotion
                                  ? Duration.zero
                                  : const Duration(milliseconds: 150),
                              style: TextStyle(
                                fontFamily: AppText.uiFont,
                                fontSize: floated ? 12 : 16,
                                color: AppColors.muted,
                              ),
                              child: Text(_label),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              if (_controller.text.isEmpty) return const SizedBox.shrink();
              return InkWell(
                onTap: _clearQuery,
                customBorder: const CircleBorder(),
                child: const SizedBox(
                  width: 36,
                  height: 36,
                  child: Icon(
                    Icons.close,
                    size: 18,
                    color: AppColors.muted,
                    semanticLabel: 'Clear search',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// "In `tab`" chip with X to drop the scope (web: 34px, surface,
  /// track border, 13px semibold).
  Widget _buildScopeChip() {
    return InkWell(
      key: const ValueKey('search-scope-chip'),
      onTap: _dropScope,
      borderRadius: BorderRadius.circular(AppRadii.small),
      child: Container(
        height: 34,
        padding: const EdgeInsets.only(left: 16, right: 7),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.track),
          borderRadius: BorderRadius.circular(AppRadii.small),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'In $_tab',
              style: AppText.small.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.close, size: 18, color: AppColors.muted),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(bool reduceMotion) {
    if (_loading) return _buildSkeletonGrid(reduceMotion);
    if (_query.isEmpty) return _buildHintBoard();
    if (_results.isEmpty) return _buildNoResults();
    return _buildResults(reduceMotion);
  }

  Widget _buildResults(bool reduceMotion) {
    final gridKey = ValueKey(
      'results-$_query-$_sort-${_results.map((p) => p.id).join(',')}',
    );
    final grid = GridView.builder(
      key: gridKey,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1 / 2,
      ),
      itemCount: _results.length,
      itemBuilder: (context, index) {
        final product = _results[index];
        final card = InkWell(
          onTap: () => _openProduct(product),
          borderRadius: BorderRadius.circular(AppRadii.def),
          child: ProductCard(product: product),
        );
        if (!_staggerArmed || reduceMotion) return card;
        return _StaggeredEntrance(
          index: index,
          child: card,
        );
      },
    );
    if (_staggerArmed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _staggerArmed = false);
      });
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _countText,
                style: AppText.bodyMuted,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(
              width: 170,
              child: DropdownButtonHideUnderline(
                child: Semantics(
                  label: 'Sort results',
                  child: DropdownButton<_SearchSort>(
                  key: const ValueKey('search-sort'),
                  value: _sort,
                  isExpanded: true,
                  style: AppText.bodyMuted,
                  icon: const Icon(
                    Icons.arrow_drop_down,
                    size: 24,
                    color: Color(0xFF49454F),
                  ),
                  items: _SearchSort.values
                      .map(
                        (s) => DropdownMenuItem<_SearchSort>(
                          value: s,
                          child: Text(
                            s.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (sort) {
                    if (sort == null) return;
                    setState(() {
                      _sort = sort;
                      _results = _sorted(_results);
                    });
                  },
                ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Live results fade in 150ms when a new result set arrives;
        // a sort change cross-fades the same way (the key changes).
        AnimatedSwitcher(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 150),
          child: grid,
        ),
      ],
    );
  }

  /// Skeleton shimmer while loading: 4 cards, opacity pulsing
  /// between skeletonA and skeletonB on a ~600ms cycle.
  Widget _buildSkeletonGrid(bool reduceMotion) {
    return GridView.builder(
      key: const ValueKey('search-skeleton'),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1 / 2,
      ),
      itemCount: 4,
      itemBuilder: (context, index) =>
          _SkeletonCard(reduceMotion: reduceMotion),
    );
  }

  Widget _buildNoResults() {
    return SizedBox(
      height: 480,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_off_outlined,
              size: 40,
              color: AppColors.muted,
            ),
            const SizedBox(height: 12),
            const Text('No products found', style: AppText.titleSmall),
            const SizedBox(height: 6),
            const Text(
              'Try a different name or browse all departments.',
              style: AppText.bodyMuted,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _browseAllProducts,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.forest,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 46),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontFamily: AppText.uiFont,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: const Text('Browse all products'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHintBoard() {
    final faces = _inScope
        ? categoriesInTab(_tab!)
        : categoriesInTab('All');
    final picks = _picks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!_inScope) ...[
          _buildHintHeading('Shop by department'),
          _buildDepartmentGrid(),
          const SizedBox(height: 24),
        ],
        if (faces.isNotEmpty) ...[
          _buildHintHeading(
            _inScope ? 'Browse $_tab' : 'Shop by category',
          ),
          _buildFaceRail(faces),
          const SizedBox(height: 24),
        ],
        if (picks.isNotEmpty) ...[
          // Web rule: the heading is "On offer right now" when the
          // first pick is discounted, else "Popular right now".
          _buildHintHeading(
            picks.first.discountPercent != null
                ? 'On offer right now'
                : 'Popular right now',
          ),
          _buildProductGrid(picks),
        ],
        if (faces.isEmpty && picks.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 60),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.search, size: 40, color: AppColors.muted),
                  SizedBox(height: 12),
                  Text(
                    'Search across all shops and products',
                    style: AppText.bodyMuted,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHintHeading(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: AppText.uiFont,
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: AppColors.text,
        ),
      ),
    );
  }

  /// Department rows with icon discs (web `.dept-grid`: 2 columns
  /// on a phone, 10px gap, row aspect 3.6).
  Widget _buildDepartmentGrid() {
    final depts =
        departments.where((d) => d.name != 'All').toList();
    return GridView.builder(
      key: const ValueKey('search-departments'),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 3.6,
      ),
      itemCount: depts.length,
      itemBuilder: (context, index) {
        final dept = depts[index];
        return InkWell(
          key: ValueKey('search-department-${dept.name}'),
          onTap: () => _scopeToTab(dept.name),
          borderRadius: BorderRadius.circular(AppRadii.featured),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.track),
              borderRadius: BorderRadius.circular(AppRadii.featured),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.strong.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    dept.icon,
                    size: 17,
                    color: AppColors.strong,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    dept.name,
                    style: const TextStyle(
                      fontFamily: AppText.uiFont,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                      color: AppColors.text,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 78px circular faces (web: 74px photo in a white ring + label).
  Widget _buildFaceRail(List<String> categories) {
    return SizedBox(
      height: 118,
      child: ListView.builder(
        key: const ValueKey('search-face-rail'),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final first = firstProductInCategory(category);
          return SizedBox(
            width: 78,
            child: InkWell(
              key: ValueKey('search-face-$category'),
              onTap: () => _searchCategory(category),
              borderRadius: BorderRadius.circular(AppRadii.tile),
              child: Column(
                children: [
                  Container(
                    width: 74,
                    height: 74,
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child: NetworkPhoto(
                        imageUrl: first?.imageUrl,
                        icon: Icons.category_outlined,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    category,
                    style: const TextStyle(
                      fontFamily: AppText.uiFont,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      height: 1.25,
                      color: AppColors.text,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductGrid(List<Product> products) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1 / 2,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return InkWell(
          onTap: () => _openProduct(product),
          borderRadius: BorderRadius.circular(AppRadii.def),
          child: ProductCard(product: product),
        );
      },
    );
  }
}

/// Skeleton card: image block + two text lines, pulsing between
/// skeletonA and skeletonB on a ~600ms cycle (static when reduced
/// motion is requested).
class _SkeletonCard extends StatefulWidget {
  const _SkeletonCard({required this.reduceMotion});

  final bool reduceMotion;

  @override
  State<_SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<_SkeletonCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    if (!widget.reduceMotion) _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final color = Color.lerp(
          AppColors.skeletonA,
          AppColors.skeletonB,
          _controller.value,
        )!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(AppRadii.def),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              height: 12,
              width: double.infinity,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              height: 12,
              width: 64,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// First-paint-only entrance: fade + rise 12px over 220ms, starting
/// after a 40ms stagger per index. Skipped entirely when reduced
/// motion is requested (the caller renders the plain card instead).
class _StaggeredEntrance extends StatefulWidget {
  const _StaggeredEntrance({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<_StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<_StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    Future.delayed(
      Duration(milliseconds: 40 * widget.index),
      () {
        if (mounted) _controller.forward();
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - t)),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
