import 'dart:async';

import 'package:flutter/material.dart';

import '../data/cart.dart';
import '../data/mock_data.dart';
import '../theme.dart';
import '../widgets/product_card.dart';
import 'collection_screen.dart';
import 'product_screen.dart';
import 'search_screen.dart';
import 'store_screen.dart';
import 'stores_screen.dart';

/// Home — `GET /` (spec §1.1). All 10 sections top-to-bottom, phone-first.
///
/// [onOpenTab] fires for the bottom-nav tabs that are not built yet
/// (Cart / Saved / Account); main.dart answers with the temporary
/// ComingSoonScreen. Home itself stays on this screen.
///
/// The web templates govern where they conflict with the spec
/// (comparison pass 2026-12-03): category sections are tile grids,
/// the store card's third line is "Local delivery", and the campaign
/// banner is 260px tall on a phone (`app.css` `.banner`), not 16:9.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onOpenTab});

  final void Function(String tab) onOpenTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  final PageController _campaignController = PageController();

  String _selectedDept = 'All';
  final Set<String> _savedIds = {...savedProductIds};
  int _campaignPage = 0;
  int _discoverShown = 12;

  /// Search placeholder hints cycle every 4s (web `searchLaunch`).
  /// -1 = the default placeholder, then the department headlines.
  int _hintIndex = -1;
  Timer? _hintTimer;

  /// Campaign auto-advance every 6s (web `campaignDeck`).
  Timer? _campaignTimer;
  bool _timersStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_timersStarted) return;
    _timersStarted = true;
    _hintTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      setState(
        () => _hintIndex = (_hintIndex + 1) % departmentHeadlines.length,
      );
    });
    _startCampaignTimer();
  }

  void _startCampaignTimer() {
    _campaignTimer?.cancel();
    if (campaigns.length <= 1) return;
    if (MediaQuery.of(context).disableAnimations) return;
    _campaignTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (!mounted) return;
      final next = (_campaignPage + 1) % campaigns.length;
      _campaignController.animateToPage(
        next,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _campaignTimer?.cancel();
    _scrollController.dispose();
    _campaignController.dispose();
    super.dispose();
  }

  void _selectDept(String dept) {
    setState(() {
      _selectedDept = dept;
      _discoverShown = 12;
    });
  }

  void _toggleSaved(String id) {
    setState(() {
      if (_savedIds.contains(id)) {
        _savedIds.remove(id);
      } else {
        _savedIds.add(id);
      }
    });
  }

  void _openProduct(Product product, String heroTag) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ProductDetailScreen(product: product, heroTag: heroTag),
      ),
    );
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
    );
  }

  /// Open the Stores list (push 2), scoped to the department tab
  /// currently selected on Home — null (every store) on the All tab.
  void _openStores() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StoresScreen(
          tab: _selectedDept == 'All' ? null : _selectedDept,
          onOpenTab: widget.onOpenTab,
        ),
      ),
    );
  }

  void _openSearch() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
    );
  }

  void _openCampaign(Campaign campaign) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CollectionScreen(tab: campaign.targetTab),
      ),
    );
  }

  String get _searchHint =>
      _hintIndex < 0 ? searchPlaceholder : departmentHeadlines[_hintIndex];

  @override
  Widget build(BuildContext context) {
    final isAll = _selectedDept == 'All';
    final discoverProducts = productsInTab(_selectedDept);
    final shown = discoverProducts.take(_discoverShown).toList(growable: false);
    final remaining = discoverProducts.length - shown.length;
    final discoverHeading = isAll
        ? 'Discover local favourites'
        : 'Explore $_selectedDept';
    final discoverSubtitle = isAll
        ? 'Real products from nearby shops'
        : 'Everything in this department';
    // The web scopes Offers, Shops and Saved to the tab; a scoped shelf
    // only renders when it has items.
    final aroundYou = isAll
        ? aroundYouProducts
        : aroundYouProducts.where((p) => p.tab == _selectedDept).toList();
    final savedScoped = isAll
        ? savedProducts
        : savedProducts.where((p) => p.tab == _selectedDept).toList();
    final shopsScoped = isAll
        ? shops
        : shops.where((s) => s.tab == _selectedDept).toList();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _serviceHeader(),
              const SizedBox(height: 12),
              _searchLaunch(),
              const SizedBox(height: 16),
              _departmentStrip(),
              const SizedBox(height: 26),
              _campaignDeck(),
              if (aroundYou.isNotEmpty) ...[
                const SizedBox(height: 44),
                _shelfHeading('Around you', 'Fresh picks with a real saving'),
                const SizedBox(height: 20),
                _productRail(aroundYou, 'home-rail'),
              ],
              if (isAll) ...[
                for (final dept in homeDepartments) ...[
                  const SizedBox(height: 44),
                  _categorySection(dept),
                ],
              ],
              if (shopsScoped.isNotEmpty) ...[
                const SizedBox(height: 44),
                _sectionHeading(
                  'Stores near you',
                  'Local storefronts, one tap away',
                  seeAllLabel: 'See all',
                  onSeeAll: _openStores,
                  seeAllKey: const ValueKey('stores-see-all'),
                ),
                const SizedBox(height: 14),
                _storeRail(shopsScoped),
              ],
              if (savedScoped.isNotEmpty) ...[
                const SizedBox(height: 44),
                _shelfHeading('Saved for later', 'Your shortlist is waiting'),
                const SizedBox(height: 20),
                // Saved uses its own prefix: p3 appears in both the
                // Around-you rail and this one, and Hero tags must be
                // unique within a route subtree.
                _productRail(savedScoped, 'home-saved'),
              ],
              const SizedBox(height: 44),
              if (discoverProducts.isEmpty)
                _nothingHere(_selectedDept)
              else ...[
                _sectionHeading(
                  discoverHeading,
                  discoverSubtitle,
                  seeAllLabel: 'See all',
                ),
                const SizedBox(height: 14),
                _discoverGrid(shown),
                if (remaining > 0) ...[
                  const SizedBox(height: 20),
                  Center(
                    child: _ShowMoreButton(
                      label: 'Show $remaining more',
                      onPressed: () {
                        setState(
                          () => _discoverShown = discoverProducts.length,
                        );
                      },
                    ),
                  ),
                ],
              ],
              const SizedBox(height: 52),
              _closingPanel(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: ValueListenableBuilder<int>(
        valueListenable: cartStore.count,
        builder: (context, cartCount, _) {
          return UniminuteBottomNav(
            selected: 0,
            cartCount: cartCount,
            onSelect: (index) {
              if (index == 0) return;
              widget.onOpenTab(
                const ['Home', 'Cart', 'Saved', 'Account'][index],
              );
            },
          );
        },
      ),
    );
  }

  // 1. Service header — forest gradient card: logo + wordmark, and the
  // delivery-address row (guest state: "Choose delivery location").
  // Web `serviceHeader`: px-4, pt-4 + 4px, pb-15px; logo 28px in a
  // white rounded tile; wordmark 29px serif; pin 15px + chevron 16px
  // in the season accent (lime).
  Widget _serviceHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.featured),
        gradient: const LinearGradient(
          colors: [AppColors.forest, Color(0xFF0B2E25)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: AppShadows.raised,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                padding: const EdgeInsets.all(0.5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Image.asset(
                  'assets/images/logo.png',
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Uniminute',
                style: TextStyle(
                  fontFamily: AppText.displayFont,
                  fontFamilyFallback: ['Georgia', 'serif'],
                  fontSize: 29,
                  height: 1,
                  letterSpacing: -0.725,
                  fontWeight: FontWeight.w400,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              const Icon(Icons.location_pin, size: 15, color: AppColors.lime),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  'Choose delivery location',
                  style: AppText.headerAddr.copyWith(
                    color: Colors.white.withValues(alpha: 0.82),
                  ),
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down,
                size: 16,
                color: AppColors.lime,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 2. Search launch — raised surface pill, placeholder centred, icons
  // in strong. Web `searchLaunch`: rounded-featured (18px), px-4
  // py-3.5, search 21px, arrow-up-right 18px.
  Widget _searchLaunch() {
    return InkWell(
      onTap: _openSearch,
      borderRadius: BorderRadius.circular(AppRadii.featured),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.featured),
          boxShadow: AppShadows.raised,
        ),
        child: Row(
          children: [
            const Icon(Icons.search, size: 21, color: AppColors.strong),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _searchHint,
                style: AppText.searchLaunch,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 12),
            const Icon(Icons.arrow_outward, size: 18, color: AppColors.strong),
          ],
        ),
      ),
    );
  }

  // 3. Department strip — 74px tiles, 54px discs, 11px label, 11px gap.
  // Unselected disc = surface + shadow-surface (web `departmentTile`).
  Widget _departmentStrip() {
    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: departments.length,
        separatorBuilder: (_, _) => const SizedBox(width: 11),
        itemBuilder: (context, index) {
          final dept = departments[index];
          final selected = dept.name == _selectedDept;
          return GestureDetector(
            onTap: () => _selectDept(dept.name),
            child: SizedBox(
              width: 74,
              child: Column(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: selected ? AppColors.lime : AppColors.surface,
                      shape: BoxShape.circle,
                      boxShadow: selected
                          ? AppShadows.tactile
                          : AppShadows.surface,
                    ),
                    child: Icon(
                      dept.icon,
                      size: dept.name == 'All' ? 24 : 26,
                      color: selected ? AppColors.forest : AppColors.strong,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    dept.name,
                    style: AppText.stripLabel.copyWith(
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                      color: selected ? AppColors.strong : AppColors.text,
                    ),
                    maxLines: 2,
                    textAlign: TextAlign.center,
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

  // 4. Campaign deck — 260px banners (web `.banner`), auto-advance 6s,
  // 38px tactile arrows flanking the dots.
  Widget _campaignDeck() {
    return Column(
      children: [
        SizedBox(
          height: 260,
          child: PageView.builder(
            controller: _campaignController,
            itemCount: campaigns.length,
            onPageChanged: (page) {
              setState(() => _campaignPage = page);
              _startCampaignTimer();
            },
            itemBuilder: (context, index) {
              final campaign = campaigns[index];
              return GestureDetector(
                onTap: () => _openCampaign(campaign),
                child: _CampaignBanner(campaign: campaign),
              );
            },
          ),
        ),
        if (campaigns.length > 1) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _TactileArrowButton(
                icon: Icons.arrow_back,
                semanticsLabel: 'Previous banner',
                onPressed: () {
                  final prev =
                      (_campaignPage - 1 + campaigns.length) % campaigns.length;
                  _campaignController.animateToPage(
                    prev,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                  );
                },
              ),
              const SizedBox(width: 12),
              for (var i = 0; i < campaigns.length; i++)
                Container(
                  width: _campaignPage == i ? 22 : 7,
                  height: 7,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: _campaignPage == i
                        ? AppColors.strong
                        : AppColors.track,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              const SizedBox(width: 12),
              _TactileArrowButton(
                icon: Icons.arrow_forward,
                semanticsLabel: 'Next banner',
                onPressed: () {
                  final next = (_campaignPage + 1) % campaigns.length;
                  _campaignController.animateToPage(
                    next,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                  );
                },
              ),
            ],
          ),
        ],
      ],
    );
  }

  // Section heading — web `sectionHeading`: serif title, subtitle
  // mt-2, optional "See all" text link + arrow-right on the right.
  Widget _sectionHeading(
    String title,
    String subtitle, {
    String? seeAllLabel,
    VoidCallback? onSeeAll,
    Key? seeAllKey,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.display),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(subtitle, style: AppText.bodyMuted),
              ],
            ],
          ),
        ),
        if (seeAllLabel != null)
          _SeeAllLink(key: seeAllKey, label: seeAllLabel, onTap: onSeeAll),
      ],
    );
  }

  // Shelf heading — web `shelf`: same title + subtitle, but a 40px
  // arrow-right button on the right on a phone.
  Widget _shelfHeading(String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.display),
              const SizedBox(height: 8),
              Text(subtitle, style: AppText.bodyMuted),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _TactileArrowButton(
          icon: Icons.arrow_forward,
          semanticsLabel: 'Browse $title',
          size: 40,
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _productRail(List<Product> products, String tagPrefix) {
    return SizedBox(
      height: 306,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final product = products[index];
          return ProductCard(
            product: product,
            width: 166,
            isSaved: _savedIds.contains(product.id),
            onToggleSaved: () => _toggleSaved(product.id),
            onAdd: () => cartStore.add(product),
            onTap: () => _openProduct(product, '$tagPrefix-${product.id}'),
            heroTag: '$tagPrefix-${product.id}',
          );
        },
      ),
    );
  }

  // 6. Per-department category section — web `categorySection`: the
  // heading is the department name + "See all", then a `.cat-grid`
  // (3 columns on phone, tiles aspect 0.73) of category tiles —
  // artwork + name — the department's first 6 categories.
  Widget _categorySection(String dept) {
    final categories = categoriesInTab(dept).take(6).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(dept, '', seeAllLabel: 'See all'),
        const SizedBox(height: 20),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 14,
            crossAxisSpacing: 12,
            childAspectRatio: 0.73,
          ),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];
            final first = firstProductInCategory(category);
            return _CategoryTile(category: category, imageUrl: first?.imageUrl);
          },
        ),
      ],
    );
  }

  // 7. "Stores near you" rail — 260×116 cards (web `storeRail`):
  // 84×84 image (contain), name 16px semibold, tagline 12.5px muted
  // — or "Closed today · back tomorrow" when closed — then map-pin +
  // "Local delivery" 11.5px semibold strong.
  Widget _storeRail(List<Shop> stores) {
    return SizedBox(
      height: 116,
      child: ListView.separated(
        key: const ValueKey('store-rail'),
        scrollDirection: Axis.horizontal,
        itemCount: stores.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final shop = stores[index];
          return InkWell(
            // Web: each store card links to /store/{name} (push 3).
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => StoreScreen(shop: shop),
                ),
              );
            },
            borderRadius: BorderRadius.circular(AppRadii.small),
            child: Container(
              width: 260,
              height: 116,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadii.small),
                boxShadow: AppShadows.surface,
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.badge),
                    child: SizedBox(
                      width: 84,
                      height: 84,
                      child: NetworkPhoto(
                        imageUrl: shop.imageUrl,
                        icon: Icons.store_outlined,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          shop.name,
                          style: AppText.titleSmall.copyWith(fontSize: 16),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          shop.closed
                              ? 'Closed today · back tomorrow'
                              : shop.tagline,
                          style: AppText.bodyMuted.copyWith(
                            fontSize: 12.5,
                            height: 15 / 12.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        const Row(
                          children: [
                            Icon(
                              Icons.location_pin,
                              size: 13,
                              color: AppColors.strong,
                            ),
                            SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'Local delivery',
                                style: TextStyle(
                                  fontFamily: AppText.uiFont,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.strong,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // 9. "Discover local favourites" / "Explore <dept>" grid, 12 per page.
  Widget _discoverGrid(List<Product> products) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 12,
        childAspectRatio: 166 / 306,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductCard(
          product: product,
          isSaved: _savedIds.contains(product.id),
          onToggleSaved: () => _toggleSaved(product.id),
          onAdd: () => cartStore.add(product),
          onTap: () => _openProduct(product, 'home-grid-${product.id}'),
          heroTag: 'home-grid-${product.id}',
        );
      },
    );
  }

  // Empty scope — web `nothingHere`.
  Widget _nothingHere(String scope) {
    final title = scope.isEmpty ? 'No shops open yet' : 'Nothing in $scope yet';
    final message = scope.isEmpty
        ? 'The first local store to open will appear here.'
        : 'Try another department, or open a store here yourself.';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.featured),
        boxShadow: AppShadows.surface,
      ),
      child: Column(
        children: [
          const Icon(Icons.store, size: 38, color: AppColors.strong),
          const SizedBox(height: 16),
          Text(
            title,
            style: AppText.display.copyWith(fontSize: 32),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 7),
          Text(message, style: AppText.bodyMuted, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          SizedBox(
            height: 46,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.forest,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(23),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              child: const Text(
                'Open your store',
                style: TextStyle(
                  fontFamily: AppText.uiFont,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 10. Closing panel — web `homeClose`: horizontal row, 32px serif
  // text left, 44px lime circle with an arrow-up icon right
  // ("Back to top" is only the aria-label).
  Widget _closingPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.forest,
        borderRadius: BorderRadius.circular(AppRadii.featured),
        boxShadow: AppShadows.raised,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Local stores.\nGood things, close by.',
              style: AppText.displayWhite.copyWith(fontSize: 32),
            ),
          ),
          const SizedBox(width: 16),
          Semantics(
            label: 'Back to top',
            button: true,
            child: InkWell(
              key: const ValueKey('back-to-top'),
              onTap: _scrollToTop,
              customBorder: const CircleBorder(),
              child: Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.lime,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_upward,
                  size: 20,
                  color: AppColors.forest,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One campaign banner: asset image, contrast scrim, tag pill, serif
/// title, subtitle, 46px CTA pill. Web `campaignBanner` + `app.css`
/// `.banner-copy`: copy vertically centred, padding 24px top/bottom,
/// 36% right, 22px left; tag = white/14% pill; title clamp 31–42px
/// (31px on phone); CTA = gradient (white 36% into the action colour)
/// with an arrow-right icon.
class _CampaignBanner extends StatelessWidget {
  const _CampaignBanner({required this.campaign});

  final Campaign campaign;

  @override
  Widget build(BuildContext context) {
    // CTA gradient: white blended 36% into the action colour.
    final ctaStart = Color.lerp(Colors.white, campaign.action, 0.64)!;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.featured),
      child: Stack(
        fit: StackFit.expand,
        children: [
          NetworkPhoto(assetPath: campaign.imageAsset, fit: BoxFit.cover),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  campaign.background.withValues(alpha: 0.82),
                  campaign.background.withValues(alpha: 0.25),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.55, 0.9],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              return Padding(
                padding: EdgeInsets.fromLTRB(
                  22,
                  24,
                  constraints.maxWidth * 0.36,
                  24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        campaign.tag,
                        style: const TextStyle(
                          fontFamily: AppText.uiFont,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      campaign.title,
                      style: AppText.displayWhite.copyWith(
                        fontSize: 31,
                        height: 1.02,
                        letterSpacing: -0.775,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    // Web clamps the subtitle to 2 lines, but the
                    // banner's 260px budget only fits title (2 lines)
                    // + subtitle (1 line) at these sizes; both invented
                    // subtitles are one line in the real fonts. One line
                    // also keeps the Ahem test font (full-em wide) from
                    // overflowing the banner.
                    Text(
                      campaign.subtitle,
                      style: TextStyle(
                        fontFamily: AppText.uiFont,
                        fontSize: 15,
                        height: 22 / 15,
                        letterSpacing: 0.1,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 20),
                    Container(
                      height: 46,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [ctaStart, campaign.action],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(23),
                        boxShadow: AppShadows.tactile,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Flexible + ellipsis: the CTA hugs its text
                          // in the real fonts; the Ahem test font
                          // (full-em wide) truncates instead of
                          // overflowing the banner's narrow copy column.
                          Flexible(
                            child: Text(
                              campaign.cta,
                              style: TextStyle(
                                fontFamily: AppText.uiFont,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: campaign.actionForeground,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Icon(
                            Icons.arrow_forward,
                            size: 16,
                            color: campaign.actionForeground,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// "See all" text link + arrow-right — web `sectionHeading`.
class _SeeAllLink extends StatelessWidget {
  const _SeeAllLink({super.key, required this.label, this.onTap});

  final String label;

  /// Null leaves the link inert (the target screen is a later push).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontFamily: AppText.uiFont,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.strong,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_forward, size: 16, color: AppColors.strong),
          ],
        ),
      ),
    );
  }
}

/// Circular tactile arrow button — web `ui.TactileButton`.
class _TactileArrowButton extends StatelessWidget {
  const _TactileArrowButton({
    required this.icon,
    required this.semanticsLabel,
    required this.onPressed,
    this.size = 38,
  });

  final IconData icon;
  final String semanticsLabel;
  final VoidCallback onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel,
      button: true,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.surface,
            shape: BoxShape.circle,
            boxShadow: AppShadows.tactile,
          ),
          child: Icon(icon, size: 20, color: AppColors.text),
        ),
      ),
    );
  }
}

/// One category tile — web `categorySection` `.cat-grid` tile:
/// surface card, 7px padding, artwork above, 13px medium name below.
class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, this.imageUrl});

  final String category;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.small),
        boxShadow: AppShadows.surface,
      ),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.badge),
              child: NetworkPhoto(
                imageUrl: imageUrl,
                icon: Icons.restaurant_outlined,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            category,
            style: const TextStyle(
              fontFamily: AppText.uiFont,
              fontSize: 13,
              height: 17 / 13,
              fontWeight: FontWeight.w500,
              color: AppColors.text,
            ),
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Cart count badge (peach, 16px, 11px medium text — web
/// `bottomnav.templ`). Scale bounce 1.0 → 1.25 → 1.0 over 250ms
/// (125ms out + 125ms back) on every count change, so each add
/// pops the badge. Skipped entirely when
/// [MediaQuery.accessibleNavigation] is set (reduced motion).
class _CartBadge extends StatefulWidget {
  const _CartBadge({required this.count});

  final int count;

  @override
  State<_CartBadge> createState() => _CartBadgeState();
}

class _CartBadgeState extends State<_CartBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 125),
    );
    _scale = Tween<double>(begin: 1.0, end: 1.25).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) _controller.reverse();
    });
  }

  @override
  void didUpdateWidget(_CartBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.count != oldWidget.count &&
        widget.count > 0 &&
        !MediaQuery.of(context).accessibleNavigation) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
        decoration: const BoxDecoration(
          color: AppColors.peach,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          '${widget.count}',
          style: const TextStyle(
            fontFamily: AppText.uiFont,
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppColors.text,
          ),
        ),
      ),
    );
  }
}

class _ShowMoreButton extends StatelessWidget {
  const _ShowMoreButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.strong,
          side: const BorderSide(color: AppColors.track),
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(23),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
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
    );
  }
}

/// Floating bottom nav (spec §3): 72px tall, surface card, raised
/// shadow, 12px clear of edges. Destinations: Home / Cart (peach count
/// badge) / Saved / Account. Selected = 64×32 pill in lime at 74%.
/// Web `bottomnav.templ`: icons 24px in text colour, labels 12px in
/// text colour, cart badge 16px peach with 11px medium dark text.
class UniminuteBottomNav extends StatelessWidget {
  const UniminuteBottomNav({
    super.key,
    required this.selected,
    required this.cartCount,
    required this.onSelect,
  });

  final int selected;
  final int cartCount;
  final void Function(int index) onSelect;

  @override
  Widget build(BuildContext context) {
    const items = [
      ('Home', Icons.home_outlined, Icons.home),
      ('Cart', Icons.shopping_cart_outlined, Icons.shopping_cart),
      ('Saved', Icons.favorite_border, Icons.favorite),
      ('Account', Icons.person_outline, Icons.person),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.featured),
          boxShadow: AppShadows.raised,
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: GestureDetector(
                  onTap: () => onSelect(i),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 64,
                            height: 32,
                            decoration: BoxDecoration(
                              color: selected == i
                                  ? AppColors.lime74
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              selected == i ? items[i].$3 : items[i].$2,
                              size: 24,
                              color: AppColors.text,
                            ),
                          ),
                          if (i == 1 && cartCount > 0)
                            Positioned(
                              right: 0,
                              top: -4,
                              child: _CartBadge(count: cartCount),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        items[i].$1,
                        style: TextStyle(
                          fontFamily: AppText.uiFont,
                          fontSize: 12,
                          fontWeight: selected == i
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: AppColors.text,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
