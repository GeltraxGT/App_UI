// Static plan data for Self_Training — from exercise.md sections 2, 3, 4.
// Everything here is const: the plan never changes, only the user's ticks
// (stored in [Store]) do.

class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.muscles,
    required this.cue,
    required this.group,
    this.lowImpact,
    this.lowImpactId,
    this.inLibrary = true,
    this.imagePath,
  });

  final String id;
  final String name;

  /// Muscles shown as chips on the detail screen.
  final List<String> muscles;

  /// How-to cue shown in the app.
  final String cue;

  /// Carousel group on the Plan screen: Chest, Legs, Core, Back, Cardio.
  final String group;

  /// Easier version, shown as a "Low-impact" chip in the player.
  final String? lowImpact;

  /// If the easier version is another exercise in the library, its id.
  final String? lowImpactId;

  /// False for walk / stretch, which are recovery-only, not library moves.
  final bool inLibrary;

  /// Override the default `assets/images/exercises/<id>.png` path.
  final String? imagePath;

  String get image => imagePath ?? 'assets/images/exercises/$id.png';
}

/// The 31 exercise-library moves from exercise.md section 3.
const List<Exercise> exercises = [
  Exercise(
    id: 'pushup',
    name: 'Push-up',
    muscles: ['Chest', 'Shoulders', 'Triceps', 'Core'],
    cue:
        'Hands under shoulders, body in one straight line, lower chest to 2 fingers above floor, push away. Knees or hands-on-a-bed for easier.',
    group: 'Chest',
    lowImpact: 'Incline push-up',
    lowImpactId: 'incline_pushup',
  ),
  Exercise(
    id: 'incline_pushup',
    name: 'Incline push-up',
    muscles: ['Chest', 'Triceps'],
    cue: 'Hands on a bed/sofa edge, same straight body.',
    group: 'Chest',
  ),
  Exercise(
    id: 'pike_pushup',
    name: 'Pike push-up',
    muscles: ['Shoulders', 'Triceps'],
    cue:
        'Hips high in an upside-down V, bend elbows to lower the head toward the floor between hands.',
    group: 'Chest',
  ),
  Exercise(
    id: 'chair_dip',
    name: 'Chair dip',
    muscles: ['Triceps', 'Chest'],
    cue:
        'Hands on a sturdy chair edge behind you, bend elbows to 90°, push up. Keep back close to chair.',
    group: 'Chest',
  ),
  Exercise(
    id: 'plank',
    name: 'Plank',
    muscles: ['Core', 'Shoulders'],
    cue:
        'Forearms down, elbows under shoulders, squeeze glutes, don\'t let hips sag.',
    group: 'Core',
  ),
  Exercise(
    id: 'shoulder_tap',
    name: 'Shoulder-tap plank',
    muscles: ['Core', 'Shoulders'],
    cue:
        'High plank, feet wide, tap opposite shoulder without rocking hips.',
    group: 'Core',
  ),
  Exercise(
    id: 'dead_bug',
    name: 'Dead bug',
    muscles: ['Deep core'],
    cue:
        'Lie on back, arms up, knees at 90°; lower opposite arm and leg slowly, lower back stays on floor.',
    group: 'Core',
  ),
  Exercise(
    id: 'bicycle_crunch',
    name: 'Bicycle crunch',
    muscles: ['Abs', 'Obliques'],
    cue:
        'Hands by ears, bring elbow toward opposite knee, other leg straight. Slow, no neck pulling.',
    group: 'Core',
  ),
  Exercise(
    id: 'squat',
    name: 'Air squat',
    muscles: ['Quads', 'Glutes'],
    cue:
        'Feet shoulder-width, sit hips back and down until thighs are parallel, knees follow toes, chest up.',
    group: 'Legs',
  ),
  Exercise(
    id: 'jump_squat',
    name: 'Jump squat',
    muscles: ['Legs', 'Power'],
    cue:
        'Squat, then jump up; land soft on mid-foot straight back into the squat.',
    group: 'Legs',
    lowImpact: 'Air squat',
    lowImpactId: 'squat',
  ),
  Exercise(
    id: 'reverse_lunge',
    name: 'Reverse lunge',
    muscles: ['Quads', 'Glutes'],
    cue:
        'Step back, both knees to 90°, back knee just above floor, push through front heel.',
    group: 'Legs',
  ),
  Exercise(
    id: 'glute_bridge',
    name: 'Glute bridge',
    muscles: ['Glutes', 'Hamstrings'],
    cue:
        'On back, feet flat, push through heels to lift hips into a straight line, squeeze 1 s at top.',
    group: 'Legs',
  ),
  Exercise(
    id: 'single_leg_bridge',
    name: 'Single-leg bridge',
    muscles: ['Glutes'],
    cue: 'Same as bridge with one leg straight in the air.',
    group: 'Legs',
  ),
  Exercise(
    id: 'wall_sit',
    name: 'Wall sit',
    muscles: ['Quads'],
    cue: 'Back flat on wall, thighs parallel, knees at 90°, hold.',
    group: 'Legs',
  ),
  Exercise(
    id: 'calf_raise',
    name: 'Calf raise',
    muscles: ['Calves'],
    cue:
        'Rise onto the balls of the feet, pause, lower slowly. Hold a wall for balance.',
    group: 'Legs',
  ),
  Exercise(
    id: 'side_leg_raise',
    name: 'Side-lying leg raise',
    muscles: ['Outer hip'],
    cue:
        'Lie on side, top leg straight, lift to 45°, lower slowly.',
    group: 'Legs',
  ),
  Exercise(
    id: 'jumping_jack',
    name: 'Jumping jack',
    muscles: ['Full body', 'Cardio'],
    cue:
        'Jump feet wide while arms go overhead. Low-impact: step one foot out at a time.',
    group: 'Cardio',
    lowImpact: 'Step jacks',
    lowImpactId: 'step_jack',
  ),
  Exercise(
    id: 'mountain_climber',
    name: 'Mountain climber',
    muscles: ['Core', 'Cardio'],
    cue: 'High plank, drive knees to chest one at a time, hips low.',
    group: 'Cardio',
    lowImpact: 'Slow mountain climbers',
    lowImpactId: 'slow_mountain_climber',
  ),
  Exercise(
    id: 'high_knees',
    name: 'High knees',
    muscles: ['Cardio', 'Hip flexors'],
    cue: 'Run in place, knees to hip height, pump arms. Low-impact: march.',
    group: 'Cardio',
    lowImpact: 'March with high knees',
    lowImpactId: 'march',
  ),
  Exercise(
    id: 'burpee',
    name: 'Burpee',
    muscles: ['Full body'],
    cue:
        'Squat, hands down, step/jump back to plank, (push-up), step/jump in, stand (jump).',
    group: 'Cardio',
    lowImpact: 'Step-back burpee (no jump, no push-up)',
    lowImpactId: 'step_back_burpee',
  ),
  Exercise(
    id: 'plank_jack',
    name: 'Plank jack',
    muscles: ['Core', 'Cardio'],
    cue:
        'High plank, jump feet wide and back. Low-impact: step one foot out at a time.',
    group: 'Cardio',
    lowImpact: 'Plank step-outs',
    lowImpactId: 'plank_step_out',
  ),
  Exercise(
    id: 'skater',
    name: 'Skater',
    muscles: ['Legs', 'Balance', 'Cardio'],
    cue:
        'Leap/step sideways onto one leg, other leg sweeps behind, swing arms.',
    group: 'Cardio',
    lowImpact: 'Skater step',
    lowImpactId: 'skater_step',
  ),
  Exercise(
    id: 'superman',
    name: 'Superman',
    muscles: ['Lower back', 'Glutes'],
    cue:
        'Lie face down, lift arms, chest and legs together, hold, look at the floor.',
    group: 'Back',
  ),
  Exercise(
    id: 'ytw_raise',
    name: 'Prone Y-T-W',
    muscles: ['Upper back', 'Rear shoulders'],
    cue:
        'Face down, lift arms in a Y, then T, then W shape, squeeze shoulder blades.',
    group: 'Back',
  ),
  Exercise(
    id: 'table_row',
    name: 'Table row',
    muscles: ['Lats', 'Upper back', 'Biceps'],
    cue:
        'Lie under a sturdy table, grip edge, body straight, pull chest to table. Only a sturdy table — or swap for door-frame rows.',
    group: 'Back',
  ),
  Exercise(
    id: 'reverse_snow_angel',
    name: 'Reverse snow angel',
    muscles: ['Upper back'],
    cue:
        'Face down, arms by hips, sweep arms overhead along the floor and back, hands hovering.',
    group: 'Back',
  ),
  Exercise(
    id: 'side_plank',
    name: 'Side plank',
    muscles: ['Obliques'],
    cue:
        'Elbow under shoulder, body straight sideways, hips up. Knees down for easier.',
    group: 'Core',
  ),
  Exercise(
    id: 'bird_dog',
    name: 'Bird dog',
    muscles: ['Core', 'Lower back'],
    cue:
        'On hands and knees, reach opposite arm and leg straight, hold 1 s, hips level.',
    group: 'Core',
  ),
  Exercise(
    id: 'hollow_hold',
    name: 'Hollow hold',
    muscles: ['Abs'],
    cue:
        'On back, press lower back down, lift shoulders and legs, arms by ears. Knees bent for easier.',
    group: 'Core',
  ),
  Exercise(
    id: 'inchworm',
    name: 'Inchworm',
    muscles: ['Hamstrings', 'Warm-up'],
    cue: 'Fold forward, walk hands out to plank, walk feet to hands.',
    group: 'Cardio',
  ),
  // Warm-up moves (not in the library carousels).
  Exercise(
    id: 'arm_circles',
    name: 'Arm circles',
    muscles: ['Shoulders'],
    cue:
        'Arms out to the sides, small circles forward, then back. Loose shoulders.',
    group: 'Cardio',
    inLibrary: false,
  ),
  Exercise(
    id: 'good_morning',
    name: 'Good morning',
    muscles: ['Hamstrings', 'Lower back'],
    cue:
        'Hands behind head, knees soft, hinge at the hips with a flat back, stand tall.',
    group: 'Cardio',
    inLibrary: false,
  ),
  Exercise(
    id: 'step_jack',
    name: 'Step jacks',
    muscles: ['Full body', 'Cardio'],
    cue:
        'Step one foot out at a time, arms rise halfway. No jump — the easy version of a jumping jack.',
    group: 'Cardio',
    inLibrary: false,
  ),
  Exercise(
    id: 'hip_circles',
    name: 'Hip circles',
    muscles: ['Hips'],
    cue:
        'One hand on a wall, swing one leg in slow circles, then the other way. Swap legs.',
    group: 'Cardio',
    inLibrary: false,
  ),
  // Cool-down stretches (not in the library carousels).
  Exercise(
    id: 'stretch_chest_opener',
    name: 'Chest-opener stretch',
    muscles: ['Chest', 'Shoulders'],
    cue:
        'Hands clasped behind back, lift arms gently, chest open. Breathe out slowly.',
    group: 'Cardio',
    inLibrary: false,
  ),
  Exercise(
    id: 'stretch_quad',
    name: 'Quad stretch',
    muscles: ['Quads'],
    cue:
        'Hold one foot behind you, knee pointing down. Hold a wall for balance.',
    group: 'Cardio',
    inLibrary: false,
  ),
  Exercise(
    id: 'stretch_hamstring',
    name: 'Hamstring fold',
    muscles: ['Hamstrings'],
    cue:
        'One heel forward, toe up, hinge over the straight leg. Feel the back of the thigh.',
    group: 'Cardio',
    inLibrary: false,
  ),
  Exercise(
    id: 'stretch_childs_pose',
    name: 'Child\'s pose',
    muscles: ['Back'],
    cue:
        'Knees wide, sit back on heels, arms forward, forehead to the mat.',
    group: 'Cardio',
    inLibrary: false,
  ),
  Exercise(
    id: 'stretch_cobra',
    name: 'Cobra',
    muscles: ['Abs', 'Lower back'],
    cue:
        'Hands under shoulders, lift the chest, hips stay on the floor.',
    group: 'Cardio',
    inLibrary: false,
  ),
  Exercise(
    id: 'stretch_figure4',
    name: 'Figure-4 glute stretch',
    muscles: ['Glutes'],
    cue:
        'One ankle over the opposite knee, pull the bottom thigh toward you.',
    group: 'Cardio',
    inLibrary: false,
  ),
  // Low-impact swaps (not in the library carousels).
  Exercise(
    id: 'step_back_burpee',
    name: 'Step-back burpee',
    muscles: ['Full body'],
    cue:
        'Squat, hands down, step back to plank, step in, stand. No jump, no push-up.',
    group: 'Cardio',
    inLibrary: false,
  ),
  Exercise(
    id: 'plank_step_out',
    name: 'Plank step-out',
    muscles: ['Core', 'Cardio'],
    cue:
        'High plank, step one foot out at a time, then back. Hips level.',
    group: 'Cardio',
    inLibrary: false,
  ),
  Exercise(
    id: 'skater_step',
    name: 'Skater step',
    muscles: ['Legs', 'Balance'],
    cue:
        'Step sideways onto one leg, other leg sweeps behind. No jump.',
    group: 'Cardio',
    inLibrary: false,
  ),
  Exercise(
    id: 'march',
    name: 'March',
    muscles: ['Cardio', 'Hip flexors'],
    cue:
        'March in place, knees to hip height, pump arms. The easy version of high knees.',
    group: 'Cardio',
    inLibrary: false,
  ),
  Exercise(
    id: 'slow_mountain_climber',
    name: 'Slow mountain climber',
    muscles: ['Core', 'Cardio'],
    cue:
        'High plank, drive one knee to chest slowly, hips level. No bounce.',
    group: 'Cardio',
    inLibrary: false,
  ),
  // Recovery-only moves (not in the library carousels).
  Exercise(
    id: 'walk',
    name: 'Brisk walk',
    muscles: ['Cardio'],
    cue:
        '30–45 min brisk walk outdoors or around the house. Easy pace you can talk through.',
    group: 'Cardio',
    inLibrary: false,
    imagePath: 'assets/images/covers/cover_recovery.png',
  ),
  Exercise(
    id: 'stretch',
    name: 'Stretch',
    muscles: ['Flexibility'],
    cue:
        '10 min easy stretch: chest opener, quad stretch, hamstring fold, child\'s pose, cobra, figure-4. Hold each 30–40 s.',
    group: 'Cardio',
    inLibrary: false,
    imagePath: 'assets/images/covers/cover_recovery.png',
  ),
];

Exercise exerciseById(String id) =>
    exercises.firstWhere((e) => e.id == id, orElse: () => exercises.first);

/// One week of sets/reps for one exercise inside a session.
class WeekPlan {
  const WeekPlan(this.sets, this.target);
  final int sets;
  final String target;
}

class SessionItem {
  const SessionItem(
    this.exerciseId,
    this.weeks, {
    this.isFinisher = false,
    this.weekVariants,
  });
  final String exerciseId;
  final List<WeekPlan> weeks; // index 0 = week 1 … 3 = week 4
  final bool isFinisher;

  /// Week number → exercise id whose image shows that week's variation
  /// (fix.md #4). E.g. push-up week 1 is an incline push-up; the base
  /// name and cue still apply, only the picture changes.
  final Map<int, String>? weekVariants;

  WeekPlan forWeek(int week) => weeks[(week - 1).clamp(0, 3)];

  String? variantForWeek(int week) => weekVariants?[week];
}

class Session {
  const Session({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.cover,
    required this.items,
    this.restSeconds = const [60, 45, 45, 35],
    this.isHiit = false,
    this.hiitWorkRest = const [
      [30, 30],
      [35, 25],
      [40, 20],
      [45, 15],
    ],
    this.hiitRounds = const [3, 4, 4, 5],
    this.minutes = '35–45 min',
  });

  final String id; // A, B, C, D, R (recovery), T (test)
  final String name;
  final String subtitle;
  final String cover; // assets/images/covers/<file>
  final List<SessionItem> items;
  final List<int> restSeconds; // between sets, per week
  final bool isHiit;
  final List<List<int>> hiitWorkRest; // [work, rest] seconds per week
  final List<int> hiitRounds; // rounds per week
  final String minutes;

  int restForWeek(int week) => restSeconds[(week - 1).clamp(0, 3)];
}

/// Session A — Push + Core.
const Session sessionA = Session(
  id: 'A',
  name: 'Push + Core',
  subtitle: 'Chest, shoulders, triceps, abs',
  cover: 'assets/images/covers/cover_push.png',
  items: [
    SessionItem(
      'pushup',
      [
        WeekPlan(3, '8 incline'),
        WeekPlan(3, '10 knee / incline'),
        WeekPlan(4, '8–10 full or knee'),
        WeekPlan(4, 'max (stop 1 before failure)'),
      ],
      weekVariants: {1: 'incline_pushup', 2: 'incline_pushup'},
    ),
    SessionItem('pike_pushup', [
      WeekPlan(3, '6'),
      WeekPlan(3, '8'),
      WeekPlan(4, '8'),
      WeekPlan(4, '10'),
    ]),
    SessionItem('chair_dip', [
      WeekPlan(3, '8'),
      WeekPlan(3, '10'),
      WeekPlan(4, '12'),
      WeekPlan(4, '15'),
    ]),
    SessionItem('plank', [
      WeekPlan(3, '20 s'),
      WeekPlan(3, '30 s'),
      WeekPlan(4, '40 s'),
      WeekPlan(4, '50 s'),
    ]),
    SessionItem('dead_bug', [
      WeekPlan(3, '8 / side'),
      WeekPlan(3, '10 / side'),
      WeekPlan(4, '12 / side'),
      WeekPlan(4, '12 / side slow'),
    ]),
    SessionItem('bicycle_crunch', [
      WeekPlan(3, '12 / side'),
      WeekPlan(3, '15 / side'),
      WeekPlan(4, '15 / side'),
      WeekPlan(4, '20 / side'),
    ]),
    SessionItem(
      'shoulder_tap',
      [
        WeekPlan(1, '30 s'),
        WeekPlan(1, '40 s'),
        WeekPlan(2, '40 s'),
        WeekPlan(2, '45 s'),
      ],
      isFinisher: true,
    ),
  ],
);

/// Session B — Legs + Glutes.
const Session sessionB = Session(
  id: 'B',
  name: 'Legs + Glutes',
  subtitle: 'Quads, glutes, hamstrings',
  cover: 'assets/images/covers/cover_legs.png',
  items: [
    SessionItem('squat', [
      WeekPlan(3, '12'),
      WeekPlan(3, '15'),
      WeekPlan(4, '15 pause'),
      WeekPlan(4, '20 pause'),
    ]),
    SessionItem('reverse_lunge', [
      WeekPlan(3, '8 / leg'),
      WeekPlan(3, '10 / leg'),
      WeekPlan(4, '12 / leg'),
      WeekPlan(4, '12 / leg + 2 s hold'),
    ]),
    SessionItem(
      'glute_bridge',
      [
        WeekPlan(3, '15'),
        WeekPlan(3, '20'),
        WeekPlan(4, '10 / leg single'),
        WeekPlan(4, '12 / leg single'),
      ],
      weekVariants: {3: 'single_leg_bridge', 4: 'single_leg_bridge'},
    ),
    SessionItem('wall_sit', [
      WeekPlan(3, '20 s'),
      WeekPlan(3, '30 s'),
      WeekPlan(4, '40 s'),
      WeekPlan(4, '60 s'),
    ]),
    SessionItem('calf_raise', [
      WeekPlan(3, '15'),
      WeekPlan(3, '20'),
      WeekPlan(4, '20'),
      WeekPlan(4, '25 slow'),
    ]),
    SessionItem('side_leg_raise', [
      WeekPlan(3, '12 / side'),
      WeekPlan(3, '15 / side'),
      WeekPlan(4, '15 / side'),
      WeekPlan(4, '20 / side'),
    ]),
    SessionItem(
      'jump_squat',
      [
        WeekPlan(1, '30 s squat pulses'),
        WeekPlan(1, '40 s squat pulses'),
        WeekPlan(3, '10 jump'),
        WeekPlan(3, '12 jump'),
      ],
      isFinisher: true,
      // Weeks 1–2 are squat pulses, not jumps — show the squat picture.
      weekVariants: {1: 'squat', 2: 'squat'},
    ),
  ],
);

/// Session C — HIIT Burn (circuit, work/rest per week, 90 s between rounds).
const Session sessionC = Session(
  id: 'C',
  name: 'HIIT Burn',
  subtitle: 'Fat loss, heart, full body',
  cover: 'assets/images/covers/cover_hiit.png',
  minutes: '25–30 min',
  isHiit: true,
  items: [
    SessionItem('jumping_jack', [
      WeekPlan(1, '30 s'),
      WeekPlan(1, '35 s'),
      WeekPlan(1, '40 s'),
      WeekPlan(1, '45 s'),
    ]),
    SessionItem('mountain_climber', [
      WeekPlan(1, '30 s'),
      WeekPlan(1, '35 s'),
      WeekPlan(1, '40 s'),
      WeekPlan(1, '45 s'),
    ]),
    SessionItem('squat', [
      WeekPlan(1, '30 s'),
      WeekPlan(1, '35 s'),
      WeekPlan(1, '40 s'),
      WeekPlan(1, '45 s'),
    ]),
    SessionItem('high_knees', [
      WeekPlan(1, '30 s'),
      WeekPlan(1, '35 s'),
      WeekPlan(1, '40 s'),
      WeekPlan(1, '45 s'),
    ]),
    SessionItem('burpee', [
      WeekPlan(1, '30 s'),
      WeekPlan(1, '35 s'),
      WeekPlan(1, '40 s'),
      WeekPlan(1, '45 s'),
    ]),
    SessionItem('plank_jack', [
      WeekPlan(1, '30 s'),
      WeekPlan(1, '35 s'),
      WeekPlan(1, '40 s'),
      WeekPlan(1, '45 s'),
    ]),
    SessionItem('skater', [
      WeekPlan(1, '30 s'),
      WeekPlan(1, '35 s'),
      WeekPlan(1, '40 s'),
      WeekPlan(1, '45 s'),
    ]),
  ],
);

/// Session D — Pull + Back + Core.
const Session sessionD = Session(
  id: 'D',
  name: 'Pull + Back + Core',
  subtitle: 'Back, posture, abs',
  cover: 'assets/images/covers/cover_back.png',
  minutes: '35–40 min',
  items: [
    SessionItem('superman', [
      WeekPlan(3, '20 s'),
      WeekPlan(3, '25 s'),
      WeekPlan(4, '30 s'),
      WeekPlan(4, '40 s'),
    ]),
    SessionItem('ytw_raise', [
      WeekPlan(3, '6 each'),
      WeekPlan(3, '8 each'),
      WeekPlan(4, '8 each'),
      WeekPlan(4, '10 each'),
    ]),
    SessionItem('table_row', [
      WeekPlan(3, '6'),
      WeekPlan(3, '8'),
      WeekPlan(4, '8'),
      WeekPlan(4, '10'),
    ]),
    SessionItem('reverse_snow_angel', [
      WeekPlan(3, '10'),
      WeekPlan(3, '12'),
      WeekPlan(4, '12'),
      WeekPlan(4, '15'),
    ]),
    SessionItem('side_plank', [
      WeekPlan(3, '15 s / side'),
      WeekPlan(3, '20 s / side'),
      WeekPlan(4, '30 s / side'),
      WeekPlan(4, '40 s / side'),
    ]),
    SessionItem('bird_dog', [
      WeekPlan(3, '8 / side'),
      WeekPlan(3, '10 / side'),
      WeekPlan(4, '12 / side'),
      WeekPlan(4, '12 / side + 2 s hold'),
    ]),
    SessionItem('hollow_hold', [
      WeekPlan(3, '15 s'),
      WeekPlan(3, '20 s'),
      WeekPlan(4, '25 s'),
      WeekPlan(4, '30 s'),
    ]),
  ],
);

/// Recovery — 30–45 min brisk walk + 10 min stretch.
const Session sessionRecovery = Session(
  id: 'R',
  name: 'Recovery',
  subtitle: 'Brisk walk + stretch',
  cover: 'assets/images/covers/cover_recovery.png',
  minutes: '45 min',
  items: [
    SessionItem('walk', [WeekPlan(1, '30–45 min')]),
    SessionItem('stretch', [WeekPlan(1, '10 min')]),
  ],
);

/// Day 29 — retest: max push-ups, max squats in 60 s, plank hold.
const Session sessionTest = Session(
  id: 'T',
  name: 'Test Day',
  subtitle: 'Retest: push-ups, squats, plank',
  cover: 'assets/images/covers/cover_push.png',
  minutes: '15 min',
  items: [
    SessionItem('pushup', [WeekPlan(1, 'max in 1 set')]),
    SessionItem('squat', [WeekPlan(1, 'max in 60 s')]),
    SessionItem('plank', [WeekPlan(1, 'hold as long as you can')]),
  ],
);

/// Weekly layout: Mon A, Tue B, Wed C, Thu D, Fri B, Sat C, Sun Recovery.
/// [weekday] is DateTime.weekday (1 = Mon … 7 = Sun).
Session sessionForWeekday(int weekday) {
  switch (weekday) {
    case 1:
      return sessionA;
    case 2:
      return sessionB;
    case 3:
      return sessionC;
    case 4:
      return sessionD;
    case 5:
      return sessionB;
    case 6:
      return sessionC;
    default:
      return sessionRecovery;
  }
}

/// Session for program day [day] (1–30), given the program [startDate].
/// Day 29 is the retest, Day 30 is recovery + photos.
Session sessionForDay(int day, DateTime startDate) {
  if (day == 29) return sessionTest;
  if (day == 30) return sessionRecovery;
  final date = startDate.add(Duration(days: day - 1));
  return sessionForWeekday(date.weekday);
}

/// Warm-up (every training day, ~6 min): exercise id + seconds.
/// Each move has its own picture and cue (fix.md #20).
class WarmupMove {
  const WarmupMove(this.exerciseId, this.seconds);
  final String exerciseId;
  final int seconds;
}

const List<WarmupMove> warmUp = [
  WarmupMove('arm_circles', 60),
  WarmupMove('good_morning', 45),
  WarmupMove('squat', 45),
  WarmupMove('inchworm', 45),
  WarmupMove('step_jack', 60),
  WarmupMove('hip_circles', 60),
];

/// Cool-down (every training day, ~5 min): stretch exercise ids.
/// Hold each 35 s, one at a time, like the warm-up (fix.md #21).
const List<String> coolDown = [
  'stretch_chest_opener',
  'stretch_quad',
  'stretch_hamstring',
  'stretch_childs_pose',
  'stretch_cobra',
  'stretch_figure4',
];

/// "This week" carousel on the Plan screen.
const List<Session> weekSessions = [
  sessionA,
  sessionB,
  sessionC,
  sessionD,
  sessionRecovery,
];

/// Muscle groups for the Plan screen carousels, in order.
const List<String> muscleGroups = ['Chest', 'Legs', 'Core', 'Back', 'Cardio'];

List<Exercise> exercisesForGroup(String group) =>
    exercises.where((e) => e.inLibrary && e.group == group).toList();

// ---------------------------------------------------------------------------
// Diet — exercise.md section 4 (~2,200 kcal, ~130 g protein, 4 meals + snack)
// ---------------------------------------------------------------------------

class Meal {
  const Meal({
    required this.id,
    required this.name,
    required this.time,
    required this.veg,
    required this.nonVeg,
    required this.kcal,
    required this.protein,
  });

  final String id;
  final String name;
  final String time;
  final String veg;
  final String nonVeg;
  final int kcal;
  final int protein;

  /// Meal-idea photo (fix.md #3): one flat-lay per meal.
  String get image => 'assets/images/meals/meal_$id.png';
}

const List<Meal> meals = [
  Meal(
    id: 'wakeup',
    name: 'Wake-up',
    time: '6:30',
    veg: '500 ml water + 5 soaked almonds',
    nonVeg: '500 ml water + 5 soaked almonds',
    kcal: 40,
    protein: 1,
  ),
  Meal(
    id: 'breakfast',
    name: 'Breakfast',
    time: '8:00',
    veg: 'Moong-dal chilla ×2 with 50 g paneer filling + green chutney, 1 cup tea no sugar',
    nonVeg: '3 eggs (2 whole + 1 white) bhurji, 2 multigrain toast',
    kcal: 450,
    protein: 28,
  ),
  Meal(
    id: 'lunch',
    name: 'Lunch',
    time: '13:00',
    veg: '1 cup dal, 100 g paneer/soya sabzi, 2 roti, salad, 1 cup curd',
    nonVeg: '150 g chicken curry (less oil), 2 roti or ¾ cup rice, salad, curd',
    kcal: 650,
    protein: 40,
  ),
  Meal(
    id: 'preworkout',
    name: 'Pre-workout',
    time: '17:00',
    veg: '1 banana + black coffee or tea',
    nonVeg: '1 banana + black coffee or tea',
    kcal: 120,
    protein: 1,
  ),
  Meal(
    id: 'postworkout',
    name: 'Post-workout',
    time: '18:30',
    veg: '200 g Greek yogurt / hung curd + fruit, or 1 scoop whey in water',
    nonVeg: '1 scoop whey or 4 egg whites',
    kcal: 200,
    protein: 25,
  ),
  Meal(
    id: 'dinner',
    name: 'Dinner',
    time: '20:30',
    veg: 'Soya chunks / tofu / chana stir-fry with veg, 1–2 roti, salad',
    nonVeg: '150 g fish/chicken grilled, veg, 1–2 roti',
    kcal: 600,
    protein: 38,
  ),
  Meal(
    id: 'snack',
    name: 'Evening snack (optional)',
    time: '22:00',
    veg: 'Roasted chana handful or 1 cup milk',
    nonVeg: 'Roasted chana handful or 1 cup milk',
    kcal: 150,
    protein: 8,
  ),
];

/// Daily targets from exercise.md section 1 (male defaults).
const int calorieTarget = 2200;
const int proteinTarget = 130;
const int carbsTarget = 245;
const int fatTarget = 65;
const int waterTargetMl = 3700;
const double startWeightKg = 90;
const double goalWeightKg = 70;
