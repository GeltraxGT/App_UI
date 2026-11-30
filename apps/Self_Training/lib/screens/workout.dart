import 'dart:async';

import 'package:flutter/material.dart';

import '../data.dart';
import '../main.dart';
import '../store.dart';

/// Workout player — steps through one session for the current week:
/// warm-up → exercises (sets, rest ring) → cool-down.
/// Every "Done set" goes through [Store.tickSet]; finishing the day
/// calls [Store.finishDay].
class WorkoutPlayerScreen extends StatefulWidget {
  const WorkoutPlayerScreen({
    super.key,
    required this.store,
    required this.day,
    required this.session,
    this.initialStep = 1,
  });

  final Store store;
  final int day;
  final Session session;

  /// 0 = warm-up, 1..N = session items, N+1 = cool-down.
  final int initialStep;

  @override
  State<WorkoutPlayerScreen> createState() => _WorkoutPlayerScreenState();
}

enum _Phase { idle, working, resting, warmup, finished }

class _WorkoutPlayerScreenState extends State<WorkoutPlayerScreen> {
  late int _step;
  int _set = 0;
  _Phase _phase = _Phase.idle;
  int _remaining = 0;
  int _total = 1;
  int _warmupIndex = 0;
  int _hiitRound = 1;
  int _hiitMove = 0;
  int _hiitRestSeconds = 30;
  String _hiitRestKind = 'move'; // 'move' = between moves, 'round' = 90 s
  bool _swapped = false;
  Timer? _timer;

  Session get session => widget.session;
  int get _itemCount => session.isHiit ? 1 : session.items.length;
  int get _totalSteps => _itemCount + 2; // warm-up + items + cool-down

  @override
  void initState() {
    super.initState();
    _step = widget.initialStep.clamp(0, _totalSteps - 1);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tick() {
    if (!mounted) return;
    if (_phase == _Phase.working ||
        _phase == _Phase.resting ||
        _phase == _Phase.warmup) {
      setState(() {
        _remaining--;
        if (_remaining <= 0) {
          if (_phase == _Phase.working) {
            _onWorkComplete();
          } else if (_phase == _Phase.resting) {
            _onRestComplete();
          } else {
            _onWarmupMoveComplete();
          }
        }
      });
    }
  }

  // ---- current item helpers ----

  SessionItem? get _currentItem {
    if (session.isHiit) {
      if (_step != 1) return null;
      return session.items[_hiitMove];
    }
    if (_step < 1 || _step > session.items.length) return null;
    return session.items[_step - 1];
  }

  Exercise get _currentExercise {
    final item = _currentItem!;
    if (_swapped) {
      final ex = exerciseById(item.exerciseId);
      if (ex.lowImpactId != null) return exerciseById(ex.lowImpactId!);
    }
    return exerciseById(item.exerciseId);
  }

  int get _week => widget.store.weekOf(widget.day);

  WeekPlan get _currentPlan => _currentItem!.forWeek(_week);

  /// Seconds for a timed target, or null for rep-based targets.
  int? _timedSeconds(String target) {
    if (target.contains('min')) return null;
    final m = RegExp(r'(\d+)\s*s\b').firstMatch(target);
    return m == null ? null : int.parse(m.group(1)!);
  }

  bool get _currentIsTimed => _timedSeconds(_currentPlan.target) != null;

  // ---- flow ----

  void _startWorkCountdown() {
    final seconds = _timedSeconds(_currentPlan.target);
    if (seconds == null) return;
    setState(() {
      _phase = _Phase.working;
      _remaining = seconds;
      _total = seconds;
    });
  }

  void _startRest({int? seconds}) {
    setState(() {
      _phase = _Phase.resting;
      _remaining = seconds ?? session.restForWeek(_week);
      _total = _remaining;
    });
  }

  void _onWorkComplete() {
    // A timed set finished: tick it, then rest or advance.
    final item = _currentItem!;
    final totalSets = session.isHiit
        ? session.hiitRounds[_week - 1]
        : _currentPlan.sets;
    final setIndex = session.isHiit ? _hiitRound - 1 : _set;
    widget.store.tickSet(widget.day, item.exerciseId, setIndex, totalSets);
    if (session.isHiit) {
      // Work interval done: rest, then the next move (or next round).
      if (_hiitMove >= session.items.length - 1) {
        if (_hiitRound >= session.hiitRounds[_week - 1]) {
          _nextStep(); // circuit done → cool-down
          return;
        }
        _hiitRestKind = 'round';
        _startRest(seconds: 90);
      } else {
        _hiitRestKind = 'move';
        _startRest(seconds: _hiitRestSeconds);
      }
      return;
    }
    if (_set >= _currentPlan.sets - 1) {
      _nextStep();
    } else {
      _startRest();
    }
  }

  void _onRestComplete() {
    if (session.isHiit) {
      if (_hiitRestKind == 'round') {
        // Round break over → next round.
        setState(() {
          _hiitRound++;
          _hiitMove = 0;
          _startHiitWork();
        });
      } else {
        // Per-move rest over → next move's work interval.
        setState(() {
          _hiitMove++;
          _startHiitWork();
        });
      }
      return;
    }
    setState(() {
      _set++;
      _phase = _Phase.idle;
    });
  }

  void _startHiitWork() {
    final work = session.hiitWorkRest[_week - 1][0];
    final rest = session.hiitWorkRest[_week - 1][1];
    // Work interval; the per-move rest that follows is _hiitRestSeconds.
    _hiitRestSeconds = rest;
    setState(() {
      _phase = _Phase.working;
      _remaining = work;
      _total = work;
    });
  }

  void _onDoneSet() {
    final item = _currentItem!;
    widget.store.tickSet(
      widget.day,
      item.exerciseId,
      _set,
      _currentPlan.sets,
    );
    if (_set >= _currentPlan.sets - 1) {
      _nextStep();
    } else {
      _startRest();
    }
  }

  void _nextStep() {
    setState(() {
      _step++;
      _set = 0;
      _swapped = false;
      _hiitRound = 1;
      _hiitMove = 0;
      _phase = _Phase.idle;
    });
    if (_step == _totalSteps - 1) {
      // Cool-down step reached — nothing to start.
      return;
    }
    if (session.isHiit && _step == 1) _startHiitWork();
  }

  void _onWarmupMoveComplete() {
    if (_warmupIndex >= warmUp.length - 1) {
      setState(() {
        _phase = _Phase.idle;
        _step = 1;
      });
      if (session.isHiit) _startHiitWork();
      return;
    }
    setState(() {
      _warmupIndex++;
      _remaining = warmUp[_warmupIndex].$2;
      _total = _remaining;
    });
  }

  void _startWarmup() {
    setState(() {
      _phase = _Phase.warmup;
      _warmupIndex = 0;
      _remaining = warmUp[0].$2;
      _total = _remaining;
    });
  }

  Future<void> _finishDay() async {
    await widget.store.finishDay(widget.day);
    if (!mounted) return;
    setState(() => _phase = _Phase.finished);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('Day ${widget.day} complete 🎉'),
        content: Text(
          session.id == 'R'
              ? 'Recovery done. Rest well — tomorrow is another training day.'
              : 'Nice work. ${widget.store.streak} day streak.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  // ---- build ----

  @override
  Widget build(BuildContext context) {
    final isWarmup = _step == 0;
    final isCooldown = _step == _totalSteps - 1;
    final hiitRounds = session.hiitRounds[_week - 1];
    final itemCount = session.items.length;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: T.ink),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Day ${widget.day} · ${session.name}',
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: T.ink,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: T.sidePadding,
              ),
              child: T.segmentedBar(total: _totalSteps, filled: _step + 1),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: T.sidePadding,
              ),
              child: Row(
                children: [
                  Text(
                    isWarmup
                        ? 'Warm-up'
                        : isCooldown
                        ? 'Cool-down'
                        : session.isHiit
                        ? 'Round $_hiitRound of $hiitRounds'
                        : 'Exercise $_step of $itemCount',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: T.muted,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Week $_week',
                    style: const TextStyle(fontSize: 13, color: T.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: T.sidePadding,
                ),
                child: isWarmup
                    ? _buildWarmup()
                    : isCooldown
                    ? _buildCooldown()
                    : _buildExerciseStep(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWarmup() {
    if (_phase == _Phase.warmup) {
      final move = warmUp[_warmupIndex];
      return Column(
        children: [
          const SizedBox(height: 16),
          Text(
            move.$1,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: T.ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Move ${_warmupIndex + 1} of ${warmUp.length}',
            style: T.body,
          ),
          const SizedBox(height: 24),
          _countdownRing(_remaining, _total),
          const SizedBox(height: 24),
          TextButton(
            onPressed: () {
              setState(() {
                _phase = _Phase.idle;
                _step = 1;
              });
              if (session.isHiit) _startHiitWork();
            },
            child: const Text('Skip warm-up'),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Warm-up · 6 min', style: T.sectionTitle),
        const SizedBox(height: 4),
        const Text(
          'Every session starts here. Move slowly, breathe easy.',
          style: T.body,
        ),
        const SizedBox(height: 16),
        ...warmUp.map(
          (move) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _borderedRow(move.$1, '${move.$2} s', T.blue),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: BlackButton(
            label: 'Start warm-up',
            icon: Icons.play_arrow,
            onTap: _startWarmup,
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton(
            onPressed: () {
              setState(() => _step = 1);
              if (session.isHiit) _startHiitWork();
            },
            child: const Text('Skip warm-up'),
          ),
        ),
      ],
    );
  }

  Widget _buildCooldown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Cool-down · 5 min', style: T.sectionTitle),
        const SizedBox(height: 4),
        const Text('Hold each stretch 30–40 s. Breathe out slowly.', style: T.body),
        const SizedBox(height: 16),
        ...coolDown.map(
          (move) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _borderedRow(move, '30–40 s', const Color(0xFF34D399)),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: BlackButton(
            label: widget.store.isFinished(widget.day)
                ? 'Day already finished'
                : 'Finish Day ${widget.day}',
            icon: Icons.check,
            onTap: _finishDay,
          ),
        ),
      ],
    );
  }

  Widget _borderedRow(String title, String meta, Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: T.neutral,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: accent, width: 3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(meta, style: const TextStyle(fontSize: 13, color: T.muted)),
        ],
      ),
    );
  }

  Widget _buildExerciseStep() {
    final item = _currentItem!;
    final ex = _currentExercise;
    final plan = _currentPlan;
    final setsDone = widget.store.setsFor(
      widget.day,
      item.exerciseId,
      session.isHiit ? session.hiitRounds[_week - 1] : plan.sets,
    );

    // Rest phase between sets / HIIT moves.
    if (_phase == _Phase.resting) {
      final isRoundBreak =
          session.isHiit && _hiitMove >= session.items.length - 1;
      return Column(
        children: [
          const SizedBox(height: 16),
          Text(
            isRoundBreak ? 'Rest between rounds' : 'Rest',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: T.ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            session.isHiit
                ? (isRoundBreak
                      ? 'Next: Round ${_hiitRound + 1}'
                      : 'Next: ${exerciseById(session.items[_hiitMove + 1].exerciseId).name}')
                : 'Next: Set ${_set + 2} of ${plan.sets} · ${plan.target}',
            style: T.body,
          ),
          const SizedBox(height: 24),
          _countdownRing(_remaining, _total),
          const SizedBox(height: 24),
          BlackButton(
            label: 'Skip rest',
            onTap: _onRestComplete,
          ),
        ],
      );
    }

    final isTimed = _currentIsTimed;
    final setLabel = session.isHiit
        ? 'Move ${_hiitMove + 1} of ${session.items.length} · '
            '${session.hiitWorkRest[_week - 1][0]} s work / '
            '${session.hiitWorkRest[_week - 1][1]} s rest'
        : 'Set ${_set + 1} of ${plan.sets} · ${plan.target}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(T.radiusCard),
          child: Image.asset(
            ex.image,
            width: double.infinity,
            height: 300,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Text(
                ex.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: T.ink,
                ),
              ),
            ),
            if (item.isFinisher)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: T.lime,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Finisher',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: T.limeDark,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(setLabel, style: const TextStyle(fontSize: 15, color: T.muted)),
        const SizedBox(height: 12),
        // Set dots.
        Row(
          children: List.generate(setsDone.length, (i) {
            final done = setsDone[i];
            return Container(
              width: 28,
              height: 8,
              margin: EdgeInsets.only(right: i == setsDone.length - 1 ? 0 : 6),
              decoration: BoxDecoration(
                color: done ? T.blue : const Color(0xFFE5E5E5),
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
        const SizedBox(height: 12),
        Text(ex.cue, style: const TextStyle(fontSize: 14, height: 1.5)),
        const SizedBox(height: 16),
        // Low-impact swap chip.
        if (exerciseById(item.exerciseId).lowImpact != null) ...[
          InkWell(
            onTap: () async {
              final original = exerciseById(item.exerciseId);
              final next = !_swapped;
              setState(() => _swapped = next);
              await widget.store.recordSwap(
                widget.day,
                item.exerciseId,
                next ? (original.lowImpactId ?? item.exerciseId) : item.exerciseId,
              );
            },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: _swapped ? T.lime : T.neutral,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE5E5E5)),
              ),
              child: Row(
                children: [
                  Icon(
                    _swapped ? Icons.check : Icons.swap_horiz,
                    size: 18,
                    color: T.limeDark,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _swapped
                          ? 'Using low-impact: ${exerciseById(item.exerciseId).lowImpact}'
                          : 'Low-impact: ${exerciseById(item.exerciseId).lowImpact}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (_phase == _Phase.working) ...[
          Center(child: _countdownRing(_remaining, _total)),
          const SizedBox(height: 16),
          Center(
            child: TextButton(
              onPressed: _onWorkComplete,
              child: const Text('Done early'),
            ),
          ),
        ] else if (session.isHiit) ...[
          Center(
            child: BlackButton(
              label: 'Start timer',
              icon: Icons.timer_outlined,
              onTap: _startHiitWork,
            ),
          ),
        ] else if (isTimed) ...[
          Center(
            child: BlackButton(
              label: 'Start ${plan.target} timer',
              icon: Icons.timer_outlined,
              onTap: _startWorkCountdown,
            ),
          ),
        ] else ...[
          Center(
            child: BlackButton(
              label: _set >= plan.sets - 1 ? 'Done — next exercise' : 'Done set',
              icon: Icons.check,
              onTap: _onDoneSet,
            ),
          ),
        ],
        const SizedBox(height: 16),
        // Next up.
        if (!session.isHiit && _step < session.items.length)
          Text(
            'Next: ${exerciseById(session.items[_step].exerciseId).name}',
            style: const TextStyle(fontSize: 13, color: T.muted),
          ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _countdownRing(int remaining, int total) {
    final value = total > 0 ? remaining / total : 0.0;
    return SizedBox(
      width: 160,
      height: 160,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 160,
            height: 160,
            child: CircularProgressIndicator(
              value: value,
              strokeWidth: 10,
              backgroundColor: const Color(0xFFE5E5E5),
              valueColor: const AlwaysStoppedAnimation<Color>(T.blue),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${remaining}s',
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: T.ink,
                ),
              ),
              const Text('remaining', style: T.body),
            ],
          ),
        ],
      ),
    );
  }
}
