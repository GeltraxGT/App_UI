import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../theme.dart';
import '../widgets/product_card.dart';
import '../widgets/screen_header.dart';
import 'home_screen.dart';
import 'store_screen.dart';

/// Stores list — `GET /stores` (also `?tab=<dept>`), spec §1.2.
/// Web `stores.templ` governs: ScreenHeader "Stores near you" (or
/// "`<tab>` stores"), one surface row per store, empty state
/// "No stores in this category yet."
///
/// [tab] is null (or 'All') for every store; otherwise the list is
/// filtered to that department. [onOpenTab] fires for the bottom-nav
/// tabs (Cart / Saved / Account), which are not built yet.
///
/// Tapping a store row opens the Store detail screen (push 3).
class StoresScreen extends StatelessWidget {
  const StoresScreen({super.key, this.tab, required this.onOpenTab});

  final String? tab;
  final void Function(String tab) onOpenTab;

  String get _title {
    if (tab == null || tab == 'All') return 'Stores near you';
    return '$tab stores';
  }

  @override
  Widget build(BuildContext context) {
    final stores = shopsInTab(tab);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(title: _title),
            Expanded(
              child: stores.isEmpty
                  ? const _EmptyStores()
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
                      itemCount: stores.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) =>
                          _StoreRow(shop: stores[index]),
                    ),
            ),
          ],
        ),
      ),
      // The web renders the bottom nav on this page too; non-tab
      // screens light Home (spec §3).
      bottomNavigationBar: UniminuteBottomNav(
        selected: 0,
        cartCount: 0,
        onSelect: (index) {
          if (index == 0) {
            Navigator.of(context).maybePop();
            return;
          }
          onOpenTab(const ['Home', 'Cart', 'Saved', 'Account'][index]);
        },
      ),
    );
  }
}

/// Web `stores.templ` empty state: centred, 14.5px muted, p-8 pt-24.
class _EmptyStores extends StatelessWidget {
  const _EmptyStores();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(32, 96, 32, 32),
      child: Text(
        'No stores in this category yet.',
        style: AppText.bodyMuted,
        textAlign: TextAlign.center,
      ),
    );
  }
}

/// One store row — web `stores.templ`: surface row, 18px radius,
/// 10px padding; 76×76 image (contain, rounded-small); name 15px
/// bold; tagline 12px/1.3 muted, 2 lines; timer icon + 11.5px muted
/// "12 mins" or "Closed today · back tomorrow"; chevron-right 18px
/// muted.
class _StoreRow extends StatelessWidget {
  const _StoreRow({required this.shop});

  final Shop shop;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      // Web: each store row links to /store/{name} (push 3).
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => StoreScreen(shop: shop),
          ),
        );
      },
      borderRadius: BorderRadius.circular(AppRadii.featured),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.featured),
        ),
        child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.small),
            child: SizedBox(
              width: 76,
              height: 76,
              child: NetworkPhoto(
                imageUrl: shop.imageUrl,
                icon: Icons.broken_image_outlined,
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
                  style: const TextStyle(
                    fontFamily: AppText.uiFont,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  shop.tagline,
                  style: AppText.small.copyWith(
                    fontSize: 12,
                    height: 1.3,
                    color: AppColors.muted,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.timer_outlined,
                      size: 12,
                      color: AppColors.muted,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        shop.closed
                            ? 'Closed today · back tomorrow'
                            : deliveryEta,
                        style: AppText.small.copyWith(
                          fontSize: 11.5,
                          height: 15 / 11.5,
                          color: AppColors.muted,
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
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
        ],
      ),
      ),
    );
  }
}
