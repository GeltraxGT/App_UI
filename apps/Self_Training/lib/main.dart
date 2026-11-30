import 'package:flutter/material.dart';

import 'screens/diet.dart';
import 'screens/plan.dart';
import 'screens/progress.dart';
import 'screens/today.dart';
import 'store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = Store();
  await store.load();
  runApp(SelfTrainingApp(store: store));
}

/// Design tokens — exercise.md section 6 (Gallery_UI + Learning_UI).
class T {
  static const double sidePadding = 20;
  static const double cardGap = 12;
  static const double radiusBig = 24;
  static const double radiusCard = 20;
  static const double radiusThumb = 16;

  static const Color ink = Color(0xFF111111);
  static const Color muted = Color(0xFF6E6E6E);
  static const Color grey = Color(0xFF8A8A8A);
  static const Color neutral = Color(0xFFF7F7F7);
  static const Color neutral2 = Color(0xFFF5F5F5);
  static const Color lime = Color(0xFFCDE8A0);
  static const Color limeDark = Color(0xFF2E3A1F);
  static const Color limeMuted = Color(0xFF5A6B3F);
  static const Color pink = Color(0xFFFDE8F0);
  static const Color blue = Color(0xFF2563EB);
  static const Color blueLight = Color(0xFFB9D2F5);
  static const Color blueMid = Color(0xFF7FB0E8);
  static const Color selectedPill = Color(0xFFEDEDED);
  static const Color navShadow = Color(0x1F000000);

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w800,
    color: ink,
  );
  static const TextStyle headline = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    color: ink,
  );
  static const TextStyle body = TextStyle(fontSize: 14, color: muted);
  static const TextStyle smallCaps = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    color: grey,
  );

  /// Section title row with an optional grey "View all ›" pill.
  static Widget sectionHeader(
    String title, {
    VoidCallback? onViewAll,
    String viewAllLabel = 'View all',
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: sectionTitle,
          ),
        ),
        if (onViewAll != null)
          InkWell(
            onTap: onViewAll,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF2F2F2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Text(
                    viewAllLabel,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(Icons.chevron_right, size: 16),
                ],
              ),
            ),
          ),
      ],
    );
  }

  /// Segmented progress bar (Learning_UI style): [total] rounded
  /// segments, [filled] of them blue, the rest light grey.
  static Widget segmentedBar({
    required int total,
    required int filled,
    double height = 8,
    Color filledColor = blue,
  }) {
    return Row(
      children: List.generate(total, (i) {
        final isFilled = i < filled;
        return Expanded(
          child: Container(
            height: height,
            margin: EdgeInsets.only(right: i == total - 1 ? 0 : 3),
            decoration: BoxDecoration(
              color: isFilled ? filledColor : const Color(0xFFE5E5E5),
              borderRadius: BorderRadius.circular(height / 2),
            ),
          ),
        );
      }),
    );
  }

  /// Circular progress ring with a white-centred icon (Learning_UI style).
  static Widget progressRing({
    required double value,
    required IconData icon,
    double size = 72,
  }) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: value.clamp(0.0, 1.0),
              strokeWidth: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.4),
              valueColor: const AlwaysStoppedAnimation<Color>(blue),
            ),
          ),
          Container(
            width: size * 0.61,
            height: size * 0.61,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: Icon(icon, size: size * 0.33, color: blue),
          ),
        ],
      ),
    );
  }
}

class SelfTrainingApp extends StatelessWidget {
  const SelfTrainingApp({super.key, required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Self Training',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.black),
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
      ),
      home: Shell(store: store),
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key, required this.store});

  final Store store;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// The day number comes from the date, so refresh after midnight
  /// (or any return to the foreground).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) setState(() {});
  }

  void _goTo(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: IndexedStack(
            index: _index,
            children: [
              TodayScreen(store: store, onSearch: () => _goTo(1)),
              PlanScreen(store: store),
              DietScreen(store: store),
              ProgressScreen(store: store),
            ],
          ),
          bottomNavigationBar: _buildBottomNav(),
        );
      },
    );
  }

  Widget _buildBottomNav() {
    const icons = [
      Icons.today_outlined,
      Icons.fitness_center_outlined,
      Icons.restaurant_outlined,
      Icons.trending_up_outlined,
    ];
    const labels = ['Today', 'Plan', 'Diet', 'Progress'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
          boxShadow: const [
            BoxShadow(
              color: T.navShadow,
              blurRadius: 20,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: List.generate(icons.length, (index) {
            final selected = _index == index;
            return Expanded(
              child: InkWell(
                onTap: () => _goTo(index),
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: selected ? T.selectedPill : Colors.transparent,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icons[index], size: 20, color: Colors.black87),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          labels[index],
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

/// 48 px white circle icon button (Learning_UI top bar).
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({super.key, required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(color: const Color(0xFFEDEDED)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 22, color: Colors.black87),
      ),
    );
  }
}

/// Black pill CTA button (Learning_UI "Start chat" style).
class BlackButton extends StatelessWidget {
  const BlackButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
