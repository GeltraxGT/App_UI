import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../data.dart';
import '../main.dart';
import '../store.dart';

/// Workout player — steps through one session for the current week:
/// warm-up → exercises (sets, rest ring) → cool-down.
/// Every "Done set" goes through [Store.setDone] (never a toggle, so
/// re-opening a workout can't un-tick a finished set — fix.md #16).
///
/// Follow-along design (fix.md #17–#28): timers are end-time based so
/// they stay right if the app is backgrounded, the screen stays awake
/// (wakelock), every timer beeps + vibrates at 3-2-1 and at 0, timed
/// holds get a 5 s "Get ready" countdown, rep moves can run a 1 ⇄ 2
/// tempo animation with a rep counter, and per-side moves run one side
/// at a time.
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

enum _Phase { idle, ready, working, resting, warmup, cooldown, grace, finished }

class _WorkoutPlayerScreenState extends State<WorkoutPlayerScreen> {
  late int _step;
  int _set = 0;
  int _side = 0; // 0 = left, 1 = right (per-side moves, fix.md #24)
  _Phase _phase = _Phase.idle;

  /// End-time based timers (fix.md #18): the remaining time is derived
  /// from [_endTime], so a lock/background pause can't stall the flow.
  DateTime? _endTime;
  int _remaining = 0;
  int _total = 1;
  bool _paused = false;
  int _pausedRemaining = 0;
  int _lastBeepSecond = -1;

  int _warmupIndex = 0;
  int _cooldownIndex = 0;
  bool _cooldownDone = false;
  int _hiitRound = 1;
  int _hiitMove = 0;
  int _hiitRestSeconds = 30;
  String _hiitRestKind = 'move'; // 'move' = between moves, 'round' = 90 s
  bool _swapped = false;

  // "Get ready" countdown (fix.md #26).
  VoidCallback? _afterReady;
  String _readyLabel = 'Get ready';

  // Tempo animation + rep counter (fix.md #19, #22). Opt-in: a periodic
  // timer that always calls setState would stop pumpAndSettle in tests,
  // so the animation only runs while [_animating] is true.
  bool _animating = false;
  bool _animShowSecond = false;
  int _repCount = 0;
  bool _autoRestDone = false;

  bool _showCue = false;

  Timer? _timer; // 1 s countdown ticks
  Timer? _animTimer; // 1.5 s tempo toggles

  Session get session => widget.session;
  int get _itemCount => session.isHiit ? 1 : session.items.length;
  int get _totalSteps => _itemCount + 2; // warm-up + items + cool-down
  int get _week => widget.store.weekOf(widget.day);

  @override
  void initState() {
    super.initState();
    _step = widget.initialStep.clamp(0, _totalSteps - 1);
    // Resume where the day was left (fix.md #16) — but only for the
    // default entry (initialStep 1). An explicit warm-up / cool-down
    // tap from the Today card goes exactly where it was asked to.
    if (widget.initialStep == 1) _resumeProgress();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _animTimer = Timer.periodic(
      const Duration(milliseconds: 1500),
      (_) => _animTick(),
    );
    _setWakelock(true);
  }

  /// Start at the first not-done set of the first not-done exercise.
  /// All done → the cool-down step.
  void _resumeProgress() {
    final day = widget.day;
    if (session.isHiit) {
      final rounds = session.hiitRounds[_week - 1];
      for (var m = 0; m < session.items.length; m++) {
        final sets = widget.store.setsFor(
          day,
          session.items[m].exerciseId,
          rounds,
        );
        final firstUndone = sets.indexWhere((s) => !s);
        if (firstUndone != -1) {
          _hiitMove = m;
          _hiitRound = firstUndone + 1;
          _step = 1;
          return;
        }
      }
      _step = _totalSteps - 1;
      return;
    }
    for (var i = 0; i < session.items.length; i++) {
      final item = session.items[i];
      final sets = widget.store.setsFor(
        day,
        item.exerciseId,
        item.forWeek(_week).sets,
      );
      final firstUndone = sets.indexWhere((s) => !s);
      if (firstUndone != -1) {
        _step = i + 1;
        _set = firstUndone;
        return;
      }
    }
    _step = _totalSteps - 1;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animTimer?.cancel();
    _player?.dispose();
    _setWakelock(false);
    super.dispose();
  }

  Future<void> _setWakelock(bool enable) async {
    try {
      if (enable) {
        await WakelockPlus.enable();
      } else {
        await WakelockPlus.disable();
      }
    } catch (_) {
      // Web / tests: no wakelock available. The end-time timers still
      // keep the flow right if the app is backgrounded.
    }
  }

  /// Beep + vibration (fix.md #17, A). SystemSoundType.alert is ignored
  /// on iOS/Android, so real sound files are played. The audio session is
  /// "playback + mixWithOthers": plays with the silent switch on and
  /// doesn't stop the user's music. Guarded: no plugin in widget tests.
  AudioPlayer? _player;

  Future<void> _feedback({required bool done}) async {
    try {
      done ? HapticFeedback.heavyImpact() : HapticFeedback.lightImpact();
      if (_player == null) {
        await AudioPlayer.global.setAudioContext(
          AudioContext(
            iOS: AudioContextIOS(
              category: AVAudioSessionCategory.playback,
              options: const {AVAudioSessionOptions.mixWithOthers},
            ),
          ),
        );
        _player = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
      }
      await _player!.stop();
      await _player!.play(
        AssetSource(done ? 'sounds/beep_long.wav' : 'sounds/beep_short.wav'),
      );
    } catch (_) {}
  }

  void _tick() {
    if (!mounted || _paused || _endTime == null) return;
    final remaining = _endTime!.difference(DateTime.now()).inSeconds;
    final clamped = remaining < 0 ? 0 : remaining;
    final done = clamped <= 0;
    final beepAt = !done && clamped <= 3 && clamped != _lastBeepSecond;
    if (clamped == _remaining && !done) return;
    _remaining = clamped;
    if (beepAt) _lastBeepSecond = clamped;
    setState(() {});
    if (beepAt) _feedback(done: false);
    if (done) {
      _endTime = null;
      _feedback(done: true);
      _completePhase();
    }
  }

  void _completePhase() {
    switch (_phase) {
      case _Phase.working:
        _onWorkComplete();
      case _Phase.resting:
        _onRestComplete();
      case _Phase.warmup:
        _onWarmupMoveComplete();
      case _Phase.cooldown:
        _onCooldownStretchComplete();
      case _Phase.ready:
        _completeReady();
      case _Phase.grace:
        _onDoneSet(); // auto-rest after the grace countdown
      default:
        break;
    }
  }

  void _startCountdown({required int seconds, required _Phase phase}) {
    _lastBeepSecond = -1;
    _phase = phase;
    _total = seconds;
    _remaining = seconds;
    _endTime = DateTime.now().add(Duration(seconds: seconds));
    setState(() {});
  }

  /// 5 s "Get ready" ring with beeps (fix.md #26), then [onDone].
  void _startReady({required String label, required VoidCallback onDone}) {
    _readyLabel = label;
    _afterReady = onDone;
    _startCountdown(seconds: 5, phase: _Phase.ready);
  }

  void _completeReady() {
    final next = _afterReady;
    _afterReady = null;
    _phase = _Phase.idle;
    _endTime = null;
    next?.call();
  }

  void _pause() {
    if (_endTime == null) return;
    setState(() {
      _pausedRemaining = _remaining;
      _endTime = null;
      _paused = true;
    });
  }

  void _resume() {
    setState(() {
      _paused = false;
      _remaining = _pausedRemaining;
      _endTime = DateTime.now().add(Duration(seconds: _pausedRemaining));
    });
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

  /// Picture for the current step (fix.md #4): the week's variation
  /// when one is listed (e.g. incline push-up in week 1), the swapped
  /// low-impact picture when swapped, otherwise the base picture.
  /// The name and cue always stay the base exercise's.
  String get _displayImage {
    if (_swapped) return _currentExercise.image;
    final variant = _currentItem!.variantForWeek(_week);
    if (variant != null) return exerciseById(variant).image;
    return _currentExercise.image;
  }

  String _imageForItem(SessionItem item) {
    final variant = item.variantForWeek(_week);
    if (variant != null) return exerciseById(variant).image;
    return exerciseById(item.exerciseId).image;
  }

  WeekPlan get _currentPlan => _currentItem!.forWeek(_week);

  /// Seconds for a timed target, or null for rep-based targets.
  int? _timedSeconds(String target) {
    if (target.contains('min')) return null;
    final m = RegExp(r'(\d+)\s*s\b').firstMatch(target);
    return m == null ? null : int.parse(m.group(1)!);
  }

  bool get _currentIsTimed => _timedSeconds(_currentPlan.target) != null;

  /// True when the target is per side / per leg (fix.md #24).
  bool get _isPerSide {
    final t = _currentPlan.target;
    return t.contains('/ side') || t.contains('/ leg');
  }

  String get _sideLabel => _side == 0 ? 'Left side' : 'Right side';

  /// Rep target for the tempo counter (fix.md #22): first number in a
  /// rep target, null for timed holds, HIIT and 'max' targets.
  int? get _repTarget {
    if (_currentIsTimed || session.isHiit) return null;
    final t = _currentPlan.target;
    if (t.contains('max')) return null;
    final m = RegExp(r'(\d+)').firstMatch(t);
    return m == null ? null : int.parse(m.group(1)!);
  }

  // ---- tempo animation (fix.md #19, #22) ----

  void _animTick() {
    if (!mounted || !_animating) return;
    if (_phase != _Phase.idle) return;
    if (session.isHiit || _currentIsTimed) return;
    if (_currentItem == null) return;
    setState(() {
      final wasSecond = _animShowSecond;
      _animShowSecond = !_animShowSecond;
      if (wasSecond && !_animShowSecond) {
        // One full down+up cycle = one rep.
        _repCount++;
        if (_repTarget != null && _repCount >= _repTarget! && !_autoRestDone) {
          _autoRestDone = true;
          _onRepTargetReached();
        }
      }
    });
  }

  void _onRepTargetReached() {
    if (_isPerSide && _side == 0) {
      // Left side done at tempo — switch to the right side.
      _feedback(done: false);
      _side = 1;
      _repCount = 0;
      _autoRestDone = false;
      setState(() {});
      return;
    }
    // Target reached: 3 s grace, then rest (fix.md #22). "Keep going"
    // cancels it.
    _startCountdown(seconds: 3, phase: _Phase.grace);
  }

  void _keepGoing() {
    setState(() {
      _phase = _Phase.idle;
      _endTime = null;
    });
  }

  // ---- flow ----

  void _startWorkCountdown() {
    _startReady(label: 'Get ready', onDone: _beginWorkCountdown);
  }

  void _beginWorkCountdown() {
    final seconds = _timedSeconds(_currentPlan.target);
    if (seconds == null) return;
    _phase = _Phase.working;
    _total = seconds;
    _remaining = seconds;
    _lastBeepSecond = -1;
    _endTime = DateTime.now().add(Duration(seconds: seconds));
    setState(() {});
  }

  void _startRest({int? seconds}) {
    _startCountdown(
      seconds: seconds ?? session.restForWeek(_week),
      phase: _Phase.resting,
    );
  }

  /// "+15 s" on the rest screen (fix.md #9).
  void _addRestTime(int seconds) {
    if (_endTime == null) return;
    setState(() {
      _endTime = _endTime!.add(Duration(seconds: seconds));
      _total += seconds;
      _remaining += seconds;
    });
  }

  void _onWorkComplete() {
    final item = _currentItem!;
    final totalSets = session.isHiit
        ? session.hiitRounds[_week - 1]
        : _currentPlan.sets;
    final setIndex = session.isHiit ? _hiitRound - 1 : _set;
    if (session.isHiit) {
      // Work interval done: rest, then the next move (or next round).
      widget.store.setDone(widget.day, item.exerciseId, setIndex, totalSets);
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
    // Timed per-side hold: left side done → switch to the right side.
    if (_isPerSide && _side == 0) {
      _side = 1;
      _startReady(label: 'Switch sides', onDone: _beginWorkCountdown);
      return;
    }
    widget.store.setDone(widget.day, item.exerciseId, setIndex, totalSets);
    _side = 0;
    _repCount = 0;
    _autoRestDone = false;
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
        _hiitRound++;
        _hiitMove = 0;
        _startHiitWork(withReady: true);
      } else {
        // Per-move rest over → next move's work interval.
        _hiitMove++;
        _startHiitWork();
      }
      return;
    }
    setState(() {
      _set++;
      _side = 0;
      _repCount = 0;
      _autoRestDone = false;
      _phase = _Phase.idle;
      _endTime = null;
    });
  }

  void _startHiitWork({bool withReady = false}) {
    if (withReady) {
      _startReady(label: 'Get ready', onDone: _beginHiitWork);
    } else {
      _beginHiitWork();
    }
  }

  void _beginHiitWork() {
    final work = session.hiitWorkRest[_week - 1][0];
    final rest = session.hiitWorkRest[_week - 1][1];
    // Work interval; the per-move rest that follows is _hiitRestSeconds.
    _hiitRestSeconds = rest;
    _phase = _Phase.working;
    _remaining = work;
    _total = work;
    _lastBeepSecond = -1;
    _endTime = DateTime.now().add(Duration(seconds: work));
    setState(() {});
  }

  void _onDoneSet() {
    final item = _currentItem!;
    // Rep-based per-side move: first tap finishes the left side.
    if (_isPerSide && _side == 0) {
      _feedback(done: false);
      setState(() {
        _side = 1;
        _repCount = 0;
        _autoRestDone = false;
      });
      return;
    }
    widget.store.setDone(widget.day, item.exerciseId, _set, _currentPlan.sets);
    _side = 0;
    _repCount = 0;
    _autoRestDone = false;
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
      _side = 0;
      _repCount = 0;
      _autoRestDone = false;
      _animating = false;
      _animShowSecond = false;
      _showCue = false;
      _swapped = false;
      _hiitRound = 1;
      _hiitMove = 0;
      _phase = _Phase.idle;
      _endTime = null;
      _paused = false;
    });
    if (_step == _totalSteps - 1) {
      // Cool-down step reached — nothing to start.
      return;
    }
    if (session.isHiit && _step == 1) _startHiitWork(withReady: true);
  }

  // ---- warm-up (fix.md #20: every move has its own picture + cue) ----

  void _startWarmup() {
    final move = warmUp[0];
    _warmupIndex = 0;
    _startCountdown(seconds: move.seconds, phase: _Phase.warmup);
  }

  void _onWarmupMoveComplete() {
    if (_warmupIndex >= warmUp.length - 1) {
      setState(() {
        _phase = _Phase.idle;
        _endTime = null;
        _step = 1;
      });
      if (session.isHiit) _startHiitWork(withReady: true);
      return;
    }
    _warmupIndex++;
    _startCountdown(
      seconds: warmUp[_warmupIndex].seconds,
      phase: _Phase.warmup,
    );
  }

  // ---- cool-down (fix.md #21: one stretch at a time, 35 s, pictures) ----

  void _startCooldown() {
    _cooldownIndex = 0;
    _cooldownDone = false;
    _startCountdown(seconds: 35, phase: _Phase.cooldown);
  }

  void _onCooldownStretchComplete() {
    if (_cooldownIndex >= coolDown.length - 1) {
      setState(() {
        _phase = _Phase.idle;
        _endTime = null;
        _cooldownDone = true;
      });
      return;
    }
    _cooldownIndex++;
    _startCountdown(seconds: 35, phase: _Phase.cooldown);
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
              padding: const EdgeInsets.symmetric(horizontal: T.sidePadding),
              child: T.segmentedBar(total: _totalSteps, filled: _step + 1),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: T.sidePadding),
              child: Row(
                children: [
                  // One label for one bar (fix.md #8): the segments and
                  // the label now count the same steps.
                  Expanded(
                    child: Text(
                      'Step ${_step + 1} of $_totalSteps',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: T.muted,
                      ),
                    ),
                  ),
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
                padding: const EdgeInsets.symmetric(horizontal: T.sidePadding),
                child: isWarmup
                    ? _buildWarmup()
                    : isCooldown
                    ? _buildCooldown()
                    : _buildExerciseStep(),
              ),
            ),
            // Pinned controls (fix.md D): never scrolled off screen.
            if (!isWarmup &&
                !isCooldown &&
                _phase != _Phase.resting &&
                _currentItem != null)
              Container(
                padding: const EdgeInsets.fromLTRB(
                  T.sidePadding,
                  12,
                  T.sidePadding,
                  8,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 12,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _controls(_currentPlan, _currentIsTimed),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _skipWarmup() {
    setState(() {
      _phase = _Phase.idle;
      _endTime = null;
      _step = 1;
    });
    if (session.isHiit) _startHiitWork(withReady: true);
  }

  Widget _buildWarmup() {
    if (_phase == _Phase.warmup) {
      final move = warmUp[_warmupIndex];
      final ex = exerciseById(move.exerciseId);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _exerciseImage(ex.image, height: 240),
          const SizedBox(height: 16),
          Text(
            ex.name,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: T.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text('Move ${_warmupIndex + 1} of ${warmUp.length}', style: T.body),
          const SizedBox(height: 8),
          Text(ex.cue, style: const TextStyle(fontSize: 14, height: 1.5)),
          const SizedBox(height: 24),
          Center(child: _countdownRing(_remaining, _total)),
          const SizedBox(height: 16),
          Center(
            child: TextButton(
              onPressed: _skipWarmup,
              child: const Text('Skip warm-up'),
            ),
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
        ...warmUp.map((move) {
          final ex = exerciseById(move.exerciseId);
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _borderedRow(
              ex.name,
              '${move.seconds} s',
              T.blue,
              image: ex.image,
            ),
          );
        }),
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
            onPressed: _skipWarmup,
            child: const Text('Skip warm-up'),
          ),
        ),
      ],
    );
  }

  Widget _buildCooldown() {
    if (_phase == _Phase.cooldown) {
      final ex = exerciseById(coolDown[_cooldownIndex]);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _exerciseImage(ex.image, height: 240),
          const SizedBox(height: 16),
          Text(
            ex.name,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: T.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Stretch ${_cooldownIndex + 1} of ${coolDown.length} · 35 s',
            style: T.body,
          ),
          const SizedBox(height: 8),
          Text(ex.cue, style: const TextStyle(fontSize: 14, height: 1.5)),
          const SizedBox(height: 24),
          Center(child: _countdownRing(_remaining, _total)),
          const SizedBox(height: 16),
          Center(
            child: TextButton(
              onPressed: _onCooldownStretchComplete,
              child: const Text('Skip stretch'),
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Cool-down · 5 min', style: T.sectionTitle),
        const SizedBox(height: 4),
        const Text(
          'Hold each stretch 35 s. Breathe out slowly.',
          style: T.body,
        ),
        const SizedBox(height: 16),
        ...coolDown.map((id) {
          final ex = exerciseById(id);
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _borderedRow(
              ex.name,
              '35 s',
              const Color(0xFF34D399),
              image: ex.image,
            ),
          );
        }),
        const SizedBox(height: 16),
        if (_cooldownDone)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: T.lime,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                Icon(Icons.check_circle, size: 20, color: T.limeDark),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Cool-down done — nice and loose.',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: T.limeDark,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          Center(
            child: BlackButton(
              label: 'Start cool-down',
              icon: Icons.play_arrow,
              onTap: _startCooldown,
            ),
          ),
        const SizedBox(height: 12),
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

  Widget _borderedRow(
    String title,
    String meta,
    Color accent, {
    String? image,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: T.neutral,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: accent, width: 3)),
      ),
      child: Row(
        children: [
          if (image != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                color: Colors.white,
                width: 48,
                height: 48,
                child: Image.asset(image, fit: BoxFit.contain),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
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
      return _buildRestView(item, plan);
    }

    final isTimed = _currentIsTimed;
    final setLabel = session.isHiit
        ? 'Move ${_hiitMove + 1} of ${session.items.length} · '
              '${session.hiitWorkRest[_week - 1][0]} s work / '
              '${session.hiitWorkRest[_week - 1][1]} s rest'
        : 'Set ${_set + 1} of ${plan.sets} · ${plan.target}'
              '${_isPerSide ? ' · $_sideLabel' : ''}';
    final useTempo = _animating && !session.isHiit && !isTimed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (useTempo)
          _animatedPanels(_stepImageHeight)
        else
          _exerciseImage(_displayImage, height: _stepImageHeight),
        const SizedBox(height: 16),
        if (useTempo) ...[
          Row(
            children: [
              Text(
                _animShowSecond ? 'DOWN…' : 'UP…',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: T.limeDark,
                ),
              ),
              const Spacer(),
              Text(
                _repTarget == null
                    ? 'Rep $_repCount'
                    : 'Rep $_repCount of $_repTarget',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: T.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        Text(
          session.isHiit
              ? 'Round $_hiitRound of ${session.hiitRounds[_week - 1]}'
              : 'Exercise $_step of ${session.items.length}',
          style: T.smallCaps,
        ),
        const SizedBox(height: 4),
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
        // Readable from the mat (fix.md #23): 18 px set label.
        Text(setLabel, style: const TextStyle(fontSize: 18, color: T.muted)),
        if (!isTimed && !session.isHiit) ...[
          const SizedBox(height: 12),
          _bigReps(),
        ],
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
        // Tempo follow-along (fix.md #19, #22): opt-in 1 ⇄ 2 animation
        // with a rep counter that auto-rests at the target.
        if (!isTimed && !session.isHiit) ...[
          TextButton.icon(
            onPressed: () => setState(() {
              _animating = !_animating;
              if (!_animating) _animShowSecond = false;
            }),
            icon: Icon(_animating ? Icons.pause : Icons.play_arrow, size: 18),
            label: Text(_animating ? 'Pause tempo' : 'Follow the tempo'),
          ),
          const SizedBox(height: 4),
        ],
        // Cue, collapsible so the big text owns the screen (fix.md #23).
        TextButton.icon(
          onPressed: () => setState(() => _showCue = !_showCue),
          icon: Icon(
            _showCue ? Icons.expand_less : Icons.expand_more,
            size: 18,
          ),
          label: const Text('How to do it'),
        ),
        if (_showCue) ...[
          const SizedBox(height: 4),
          Text(ex.cue, style: const TextStyle(fontSize: 14, height: 1.5)),
          const SizedBox(height: 8),
        ],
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
                next
                    ? (original.lowImpactId ?? item.exerciseId)
                    : item.exerciseId,
              );
            },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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

  /// Main controls for the exercise step, pinned under the scroll
  /// area so "Done set" / timers are always on screen (fix.md D).
  List<Widget> _controls(WeekPlan plan, bool isTimed) => [
    if (_phase == _Phase.ready) ...[
      Center(
        child: Text(
          _readyLabel,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: T.ink,
          ),
        ),
      ),
      const SizedBox(height: 16),
      Center(child: _countdownRing(_remaining, _total)),
    ] else if (_phase == _Phase.grace) ...[
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: T.lime,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle, size: 20, color: T.limeDark),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${_repTarget ?? ''} reps done'
                '${_isPerSide ? ' ($_sideLabel)' : ''}'
                ' — resting in $_remaining…',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: T.limeDark,
                ),
              ),
            ),
            TextButton(onPressed: _keepGoing, child: const Text('Keep going')),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Center(
        child: BlackButton(
          label: 'Done set',
          icon: Icons.check,
          onTap: _onDoneSet,
        ),
      ),
    ] else if (_phase == _Phase.working) ...[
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
          onTap: () =>
              _startHiitWork(withReady: _hiitMove == 0 && _hiitRound == 1),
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
          label: _isPerSide && _side == 0
              ? 'Done — left side'
              : _set >= plan.sets - 1
              ? 'Done — next exercise'
              : 'Done set',
          icon: Icons.check,
          onTap: _onDoneSet,
        ),
      ),
    ],
  ];

  /// Big rep target, readable from the mat (fix.md #23).
  Widget _bigReps() {
    final target = _currentPlan.target;
    final big = target.contains('max')
        ? 'MAX'
        : (_repTarget?.toString() ?? target);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          big,
          style: const TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.w800,
            color: T.ink,
            height: 1,
          ),
        ),
        const SizedBox(width: 8),
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            _isPerSide ? 'reps / side' : 'reps',
            style: const TextStyle(fontSize: 16, color: T.muted),
          ),
        ),
      ],
    );
  }

  Widget _buildRestView(SessionItem item, WeekPlan plan) {
    final isRoundBreak =
        session.isHiit && _hiitMove >= session.items.length - 1;
    // Next HIIT move, shown big during the rest (fix.md #25).
    SessionItem? nextHiitItem;
    if (session.isHiit) {
      nextHiitItem = isRoundBreak
          ? session.items[0]
          : session.items[_hiitMove + 1];
    }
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
        if (session.isHiit && nextHiitItem != null) ...[
          _exerciseImage(_imageForItem(nextHiitItem), height: 200),
          const SizedBox(height: 12),
          Text(
            isRoundBreak
                ? 'Next: Round ${_hiitRound + 1} — ${exerciseById(nextHiitItem.exerciseId).name}'
                : 'Next: ${exerciseById(nextHiitItem.exerciseId).name}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ] else
          Text(
            'Next: Set ${_set + 2} of ${plan.sets} · ${plan.target}',
            style: T.body,
          ),
        const SizedBox(height: 24),
        _countdownRing(_remaining, _total),
        const SizedBox(height: 24),
        BlackButton(label: 'Skip rest', onTap: _onRestComplete),
        // "Next up" card + extra rest + water reminder (fix.md #9).
        if (!session.isHiit) ...[
          const SizedBox(height: 24),
          _nextUpCard(),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.water_drop_outlined, size: 18, color: T.blue),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Sip some water — '
                  '${(widget.store.waterToday / 1000).toStringAsFixed(1)} L of 3.7 L today.',
                  style: T.body,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
      ],
    );
  }

  (String, String, String) _nextUp() {
    if (_set < _currentPlan.sets - 1) {
      return (
        _displayImage,
        _currentExercise.name,
        'Set ${_set + 2} of ${_currentPlan.sets} · ${_currentPlan.target}',
      );
    }
    if (_step < session.items.length) {
      final next = session.items[_step];
      final ex = exerciseById(next.exerciseId);
      final wp = next.forWeek(_week);
      return (_imageForItem(next), ex.name, '${wp.sets} × ${wp.target}');
    }
    final ex = exerciseById(coolDown[0]);
    return (ex.image, 'Cool-down', '6 stretches · 35 s each');
  }

  Widget _nextUpCard() {
    final (image, title, subtitle) = _nextUp();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: T.neutral,
        borderRadius: BorderRadius.circular(T.radiusCard),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              color: Colors.white,
              width: 120,
              height: 120,
              child: Image.asset(image, fit: BoxFit.contain),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Next up', style: T.smallCaps),
                const SizedBox(height: 4),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: T.body),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: () => _addRestTime(15),
            icon: const Icon(Icons.add, size: 16),
            label: const Text('15 s'),
          ),
        ],
      ),
    );
  }

  /// Exercise picture on a neutral background, whole image visible
  /// (fix.md #11): BoxFit.contain, never cover, so no feet get cut off.
  Widget _exerciseImage(String path, {double height = 300}) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: T.neutral,
        borderRadius: BorderRadius.circular(T.radiusCard),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(T.radiusCard),
        child: Image.asset(path, fit: BoxFit.contain),
      ),
    );
  }

  /// 1 ⇄ 2 tempo animation (fix.md #19): each half of the two-panel
  /// image, cross-faded every 1.5 s. The half is shown via Align's
  /// widthFactor under loose constraints (Center), so exactly one
  /// panel is visible at a time.
  /// Image height on the exercise step: ~30% of the screen so the
  /// text and pinned controls fit (fix.md D). Smaller while a timer runs.
  double get _stepImageHeight {
    final h = MediaQuery.sizeOf(context).height;
    final timing = _phase == _Phase.working || _phase == _Phase.ready;
    return (h * (timing ? 0.2 : 0.3)).clamp(140.0, 300.0);
  }

  Widget _animatedPanels(double height) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: T.neutral,
        borderRadius: BorderRadius.circular(T.radiusCard),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(T.radiusCard),
        child: AnimatedCrossFade(
          firstChild: _halfImage(_displayImage, false, height),
          secondChild: _halfImage(_displayImage, true, height),
          crossFadeState: _animShowSecond
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 500),
        ),
      ),
    );
  }

  Widget _halfImage(String path, bool second, double height) {
    return Center(
      child: ClipRect(
        child: Align(
          alignment: second ? Alignment.centerRight : Alignment.centerLeft,
          widthFactor: 0.5,
          child: Image.asset(path, height: height, fit: BoxFit.contain),
        ),
      ),
    );
  }

  /// Timer ring, big enough to read from the mat (fix.md #23, #27):
  /// 220 px with 56 px digits and a Pause / Resume button under it.
  Widget _countdownRing(int remaining, int total) {
    const size = 220.0;
    final value = total > 0 ? remaining / total : 0.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: size,
                height: size,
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
                      fontSize: 56,
                      fontWeight: FontWeight.w800,
                      color: T.ink,
                    ),
                  ),
                  const Text('remaining', style: T.body),
                ],
              ),
            ],
          ),
        ),
        if (_endTime != null || _paused)
          TextButton(
            onPressed: _paused ? _resume : _pause,
            child: Text(_paused ? 'Resume' : 'Pause'),
          ),
      ],
    );
  }
}
