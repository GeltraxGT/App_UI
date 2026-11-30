import 'package:flutter/material.dart';

import '../data.dart';
import '../main.dart';
import '../store.dart';

/// Diet — lime meal card for today (tap to mark eaten), protein /
/// calorie segmented bars, meal-ideas carousel, water schedule.
class DietScreen extends StatefulWidget {
  const DietScreen({super.key, required this.store});

  final Store store;

  @override
  State<DietScreen> createState() => _DietScreenState();
}

class _DietScreenState extends State<DietScreen> {
  bool _veg = true;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final eatenIds = store.mealsToday;
    final eatenKcal = eatenIds.fold<int>(
      0,
      (sum, id) => sum + meals.firstWhere((m) => m.id == id).kcal,
    );
    final eatenProtein = eatenIds.fold<int>(
      0,
      (sum, id) => sum + meals.firstWhere((m) => m.id == id).protein,
    );

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: T.sidePadding),
              child: Text('Diet', style: T.headline),
            ),
            const SizedBox(height: 4),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: T.sidePadding),
              child: Text(
                '~2,200 kcal · ~130 g protein · 4 meals + snack',
                style: T.body,
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: T.sidePadding),
              child: _vegToggle(),
            ),
            const SizedBox(height: 16),
            _buildMealCard(eatenIds),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: T.sidePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _macroBar(
                    'Protein',
                    eatenProtein,
                    proteinTarget,
                    'g',
                    T.blue,
                  ),
                  const SizedBox(height: 12),
                  _macroBar(
                    'Calories',
                    eatenKcal,
                    calorieTarget,
                    'kcal',
                    const Color(0xFF34D399),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _targetChip('Carbs', '~$carbsTarget g')),
                      const SizedBox(width: 8),
                      Expanded(child: _targetChip('Fat', '~$fatTarget g')),
                      const SizedBox(width: 8),
                      Expanded(child: _targetChip('Fibre', '30 g+')),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Carbs and fat targets are for the full day — protein and '
                    'calories above track what you ticked today.',
                    style: TextStyle(fontSize: 12, color: T.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: T.sidePadding),
              child: Text('Meal ideas', style: T.sectionTitle),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 180,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: T.sidePadding,
                ),
                itemCount: meals.length,
                separatorBuilder: (_, _) => const SizedBox(width: T.cardGap),
                itemBuilder: (context, i) {
                  final meal = meals[i];
                  return _MealIdeaCard(
                    meal: meal,
                    veg: _veg,
                    onTap: () => _showMealDialog(context, meal),
                  );
                },
              ),
            ),
            const SizedBox(height: 28),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: T.sidePadding),
              child: Text('Water schedule · 3.7 L', style: T.sectionTitle),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: T.sidePadding),
              child: Text(
                '${(store.waterToday / 1000).toStringAsFixed(1)} L drunk today',
                style: T.body,
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: T.sidePadding),
              child: Column(
                children: _waterSchedule
                    .map(
                      (slot) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: T.neutral,
                            borderRadius: BorderRadius.circular(12),
                            border: const Border(
                              left: BorderSide(color: T.blue, width: 3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  slot.$1,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                slot.$2,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: T.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _vegToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: T.neutral,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          for (final (label, value) in [('Veg', true), ('Non-veg', false)])
            Expanded(
              child: InkWell(
                onTap: () => setState(() => _veg = value),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: _veg == value ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: _veg == value
                        ? const [
                            BoxShadow(
                              color: Color(0x14000000),
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMealCard(List<String> eatenIds) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: T.sidePadding),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: T.lime,
          borderRadius: BorderRadius.circular(T.radiusBig),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Today\'s meals',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: T.limeDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${eatenIds.length} of ${meals.length} eaten',
              style: const TextStyle(fontSize: 13, color: T.limeMuted),
            ),
            const SizedBox(height: 12),
            ...meals.map(
              (meal) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _MealRow(
                  meal: meal,
                  veg: _veg,
                  eaten: eatenIds.contains(meal.id),
                  onTap: () => widget.store.toggleMeal(meal.id),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _macroBar(
    String label,
    int value,
    int target,
    String unit,
    Color color,
  ) {
    final filled = ((value / target) * 20).round().clamp(0, 20);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            Text(
              '$value / $target $unit',
              style: const TextStyle(fontSize: 13, color: T.muted),
            ),
          ],
        ),
        const SizedBox(height: 6),
        T.segmentedBar(total: 20, filled: filled, filledColor: color),
      ],
    );
  }

  Widget _targetChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: T.neutral,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$label $value',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }

  void _showMealDialog(BuildContext context, Meal meal) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${meal.name} · ${meal.time}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Veg',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(meal.veg),
            const SizedBox(height: 12),
            const Text(
              'Non-veg',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(meal.nonVeg),
            const SizedBox(height: 12),
            Text('~${meal.kcal} kcal · ${meal.protein} g protein'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

const List<(String, String)> _waterSchedule = [
  ('Wake up', '500 ml'),
  ('Mid-morning', '500 ml'),
  ('Before lunch', '250 ml'),
  ('Afternoon', '500 ml'),
  ('2 h before workout', '400 ml'),
  ('During workout', '~500 ml'),
  ('After workout', '500 ml'),
  ('Evening', '500 ml'),
];

class _MealRow extends StatelessWidget {
  const _MealRow({
    required this.meal,
    required this.veg,
    required this.eaten,
    required this.onTap,
  });

  final Meal meal;
  final bool veg;
  final bool eaten;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: const Border(
            left: BorderSide(color: Color(0xFFF472B6), width: 3),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          meal.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        meal.time,
                        style: const TextStyle(
                          fontSize: 12,
                          color: T.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    veg ? meal.veg : meal.nonVeg,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: T.muted),
                  ),
                  Text(
                    '~${meal.kcal} kcal · ${meal.protein} g protein',
                    style: const TextStyle(fontSize: 12, color: T.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              eaten ? Icons.check_circle : Icons.circle_outlined,
              size: 22,
              color: eaten ? const Color(0xFF4C9A52) : T.grey,
            ),
          ],
        ),
      ),
    );
  }
}

class _MealIdeaCard extends StatelessWidget {
  const _MealIdeaCard({
    required this.meal,
    required this.veg,
    required this.onTap,
  });

  final Meal meal;
  final bool veg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(T.radiusCard),
      child: SizedBox(
        width: MediaQuery.sizeOf(context).width * 0.72,
        height: 180,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(T.radiusCard),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                // One photo per meal now (fix.md #3), plate above the
                // text gradient.
                meal.image,
                fit: BoxFit.cover,
                alignment: const Alignment(0, -0.2),
              ),
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0x66000000)],
                    stops: [0.55, 1.0],
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${meal.name} · ${meal.time}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      veg ? meal.veg : meal.nonVeg,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
