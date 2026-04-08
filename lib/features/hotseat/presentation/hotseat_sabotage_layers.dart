import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'hotseat_sabotage_hints.dart';

/// Пятна по экрану — тап по каждому, чтобы убрать.
class SabotageGrimeLayer extends StatefulWidget {
  const SabotageGrimeLayer({
    super.key,
    required this.onComplete,
    required this.child,
  });

  final VoidCallback onComplete;
  final Widget child;

  @override
  State<SabotageGrimeLayer> createState() => _SabotageGrimeLayerState();
}

class _SabotageGrimeLayerState extends State<SabotageGrimeLayer> {
  late final List<Offset> _spots;
  late final List<bool> _cleared;
  final Random _rng = Random();

  @override
  void initState() {
    super.initState();
    const int count = 7;
    _spots = List<Offset>.generate(
      count,
      (_) => Offset(
        0.12 + _rng.nextDouble() * 0.76,
        0.18 + _rng.nextDouble() * 0.62,
      ),
    );
    _cleared = List<bool>.filled(count, false);
  }

  void _tapSpot(int i) {
    if (_cleared[i]) {
      return;
    }
    setState(() => _cleared[i] = true);
    if (_cleared.every((bool c) => c)) {
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Positioned.fill(child: widget.child),
        Positioned.fill(
          child: Material(
            color: Colors.black.withValues(alpha: 0.32),
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints c) {
                return Stack(
                  children: List<Widget>.generate(_spots.length, (int i) {
                    if (_cleared[i]) {
                      return const SizedBox.shrink();
                    }
                    final Offset rel = _spots[i];
                    return Positioned(
                      left: rel.dx * c.maxWidth - 28,
                      top: rel.dy * c.maxHeight - 28,
                      child: GestureDetector(
                        onTap: () => _tapSpot(i),
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF5D4037).withValues(alpha: 0.85),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.25),
                                blurRadius: 6,
                                offset: const Offset(2, 3),
                              ),
                            ],
                          ),
                          child: const Icon(Icons.texture, color: Colors.white54, size: 28),
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          top: MediaQuery.paddingOf(context).top + 8,
          child: Material(
            color: Theme.of(context).colorScheme.errorContainer,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    HotseatSabotageHints.grimeBannerTitle,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onErrorContainer,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    HotseatSabotageHints.grimeBannerBody,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onErrorContainer.withValues(alpha: 0.95),
                          height: 1.35,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Варианты под «льдом» — тапы разогревают, затем можно выбрать ответ.
class SabotageFreezeOptions extends StatefulWidget {
  const SabotageFreezeOptions({
    super.key,
    required this.optionLabels,
    required this.onAnswer,
  });

  final List<String> optionLabels;
  final void Function(int index) onAnswer;

  @override
  State<SabotageFreezeOptions> createState() => _SabotageFreezeOptionsState();
}

class _SabotageFreezeOptionsState extends State<SabotageFreezeOptions> {
  late List<double> _thaw;

  @override
  void initState() {
    super.initState();
    _thaw = List<double>.filled(widget.optionLabels.length, 0);
  }

  void _onTileTap(int i) {
    if (_thaw.every((double t) => t >= 1)) {
      widget.onAnswer(i);
      return;
    }
    setState(() {
      _thaw[i] = min(1, _thaw[i] + 0.38);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool allReady = _thaw.every((double t) => t >= 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Material(
          color: theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  HotseatSabotageHints.freezeBannerTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  HotseatSabotageHints.freezeBannerBody,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.9),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...List<Widget>.generate(widget.optionLabels.length, (int i) {
        final double t = _thaw[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Stack(
            children: <Widget>[
              Material(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _onTileTap(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                    child: Row(
                      children: <Widget>[
                        Expanded(child: Text(widget.optionLabels[i])),
                        if (allReady)
                          Icon(Icons.touch_app, color: theme.colorScheme.primary)
                        else
                          Text(
                            t >= 1 ? '✓' : '${(t * 100).round()}%',
                            style: theme.textTheme.labelLarge,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (t < 1)
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: <Color>[
                            Colors.lightBlueAccent.withValues(alpha: 0.55),
                            Colors.white.withValues(alpha: 0.65),
                          ],
                        ),
                      ),
                      alignment: Alignment.bottomCenter,
                      child: LinearProgressIndicator(
                        value: t,
                        minHeight: 5,
                        backgroundColor: Colors.white24,
                        color: Colors.blue.shade200,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
      ],
    );
  }
}

/// Варианты «упали» — трясти устройство (или кнопка в эмуляторе).
class SabotageShakeOptions extends StatefulWidget {
  const SabotageShakeOptions({
    super.key,
    required this.optionLabels,
    required this.onAnswer,
  });

  final List<String> optionLabels;
  final void Function(int index) onAnswer;

  @override
  State<SabotageShakeOptions> createState() => _SabotageShakeOptionsState();
}

class _SabotageShakeOptionsState extends State<SabotageShakeOptions> {
  /// 1 = полностью «внизу», 0 = на месте.
  double _fallen = 1;
  StreamSubscription<UserAccelerometerEvent>? _sub;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      _sub = userAccelerometerEventStream().listen((UserAccelerometerEvent e) {
        final double m = sqrt(e.x * e.x + e.y * e.y + e.z * e.z);
        if (m > 18) {
          _onShakeImpulse();
        }
      });
    }
  }

  void _onShakeImpulse() {
    if (_fallen <= 0) {
      return;
    }
    setState(() {
      _fallen = max(0, _fallen - 0.12);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final double y = 220 * _fallen;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Material(
          color: theme.colorScheme.tertiaryContainer,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  HotseatSabotageHints.shakeBannerTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onTertiaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  HotseatSabotageHints.shakeBannerBody,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onTertiaryContainer.withValues(alpha: 0.95),
                    height: 1.35,
                  ),
                ),
                if (kIsWeb || _fallen > 0.05)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: TextButton.icon(
                      onPressed: _onShakeImpulse,
                      icon: const Icon(Icons.smartphone),
                      label: const Text('Имитация тряски (эмулятор)'),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Transform.translate(
          offset: Offset(0, y),
          child: Column(
            children: List<Widget>.generate(widget.optionLabels.length, (int i) {
              final bool enabled = _fallen < 0.08;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                  child: ListTile(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    title: Text(widget.optionLabels[i]),
                    enabled: enabled,
                    onTap: enabled ? () => widget.onAnswer(i) : null,
                  ),
                ),
              );
            }),
          ),
        ),
        if (_fallen > 0.08)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: LinearProgressIndicator(
              value: 1 - _fallen,
              minHeight: 6,
            ),
          ),
      ],
    );
  }
}
