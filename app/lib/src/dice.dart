import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'design.dart';
import 'juice.dart';
import 'session.dart';

/// Einzelner Würfel (Draufsicht, Radius ~16 %, innere Fase, harter Schatten).
/// Gehaltene Würfel wechseln NUR auf die Held-Farbrampe — KEIN Schloss-Symbol (§4.3).
class DieFace extends StatelessWidget {
  const DieFace(
    this.face, {
    super.key,
    required this.size,
    this.held = false,
    this.compact = false,
    this.skinOverride,
    this.emptyHint,
  });

  final int? face;
  final double size;
  final bool held;
  final bool compact;
  final KniffexDiceTheme? skinOverride;
  final String? emptyHint;

  @override
  Widget build(BuildContext context) {
    final colors = context.kxColors;
    final dice = skinOverride ?? context.kxDice;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _DiePainter(
          colors: colors,
          dice: dice,
          face: face,
          held: held,
          compact: compact,
        ),
        child: face == null && emptyHint != null
            ? Center(
                child: Text(
                  emptyHint!,
                  style: TextStyle(
                    fontFamily: kniffexDisplayFont,
                    fontSize: (size * 0.42).roundToDouble(),
                    color: colors.trayMuted.withValues(alpha: 0.65),
                    height: 1.0,
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

class _DiePainter extends CustomPainter {
  const _DiePainter({
    required this.colors,
    required this.dice,
    required this.face,
    required this.held,
    required this.compact,
  });

  final KniffexColors colors;
  final KniffexDiceTheme dice;
  final int? face;
  final bool held;
  final bool compact;

  static const _pips = <int, List<int>>{
    1: [4],
    2: [0, 8],
    3: [0, 4, 8],
    4: [0, 2, 6, 8],
    5: [0, 2, 4, 6, 8],
    6: [0, 2, 3, 5, 6, 8],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.width;
    final edge = compact ? 1.5 : 3.0;
    final rect = Offset.zero & size;
    final radius = Radius.circular((side * 0.16).roundToDouble());
    final shape = RRect.fromRectAndRadius(rect, radius);
    final paint = Paint()..isAntiAlias = false;

    if (face == null) {
      // Gestrichelter 2-px-Pixel-Slot in trayMuted (50 % Alpha)
      canvas.drawRRect(
        shape,
        paint..color = colors.trayInk.withValues(alpha: 0.05),
      );
      _paintDashedRect(
        canvas,
        rect.deflate(1),
        color: colors.trayMuted.withValues(alpha: 0.52),
      );
      return;
    }

    // Harter Versatzschatten (kein Blur!)
    if (!compact) {
      canvas.drawRRect(
        shape.shift(Offset(held ? 4 : 3, held ? 8 : 4)),
        paint..color = colors.dieShadow,
      );
    }

    final borderColor = held ? dice.heldBorder : dice.border;
    final bodyColor = held ? dice.heldBody : dice.body;
    final hiColor = held ? dice.heldBevelTop : dice.bevelTop;
    final loColor = held ? dice.heldBevelBottom : dice.bevelBottom;
    final pipColor = held ? dice.heldPip : dice.pip;

    // 1. Äußere Kontur
    canvas.drawRRect(shape, paint..color = borderColor);

    // 2. Inneres Feld (Unterkante-Fase zuerst)
    final inner = shape.deflate(edge);
    canvas.drawRRect(inner, paint..color = loColor);

    // 3. Obere Highlight-Fase + Hauptkörper
    final bevelH = compact ? 1.0 : 3.0;
    final topRect = Rect.fromLTRB(
      inner.left,
      inner.top,
      inner.right,
      math.max(inner.top + 1, inner.bottom - bevelH),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        topRect,
        Radius.circular(math.max(1, radius.x - 1)),
      ),
      paint..color = hiColor,
    );

    final bodyRect = Rect.fromLTRB(
      inner.left,
      math.min(inner.bottom, inner.top + (compact ? 0.5 : 2.5)),
      inner.right,
      math.max(inner.top + 1, inner.bottom - bevelH),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        bodyRect,
        Radius.circular(math.max(1, radius.x - 2)),
      ),
      paint..color = bodyColor,
    );

    // 4. Würfelaugen (eckige Pixel-Pips)
    final pip = math.max(2.0, (side * 0.15).roundToDouble());
    for (final index in _pips[face]!) {
      final col = index % 3;
      final row = index ~/ 3;
      final cx = side * (0.28 + col * 0.22);
      final cy = side * (0.27 + row * 0.22);
      canvas.drawRect(
        Rect.fromLTWH(
          (cx - pip / 2).roundToDouble(),
          (cy - pip / 2).roundToDouble(),
          pip,
          pip,
        ),
        paint..color = pipColor,
      );
    }
  }

  void _paintDashedRect(Canvas canvas, Rect rect, {required Color color}) {
    final paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    const dash = 4.0;
    const gap = 4.0;
    const thick = 2.0;

    for (var x = rect.left; x < rect.right; x += dash + gap) {
      final w = math.min(dash, rect.right - x);
      canvas.drawRect(Rect.fromLTWH(x, rect.top, w, thick), paint);
      canvas.drawRect(Rect.fromLTWH(x, rect.bottom - thick, w, thick), paint);
    }
    for (var y = rect.top; y < rect.bottom; y += dash + gap) {
      final h = math.min(dash, rect.bottom - y);
      canvas.drawRect(Rect.fromLTWH(rect.left, y, thick, h), paint);
      canvas.drawRect(Rect.fromLTWH(rect.right - thick, y, thick, h), paint);
    }
  }

  @override
  bool shouldRepaint(_DiePainter oldDelegate) =>
      oldDelegate.colors != colors ||
      oldDelegate.dice != dice ||
      oldDelegate.face != face ||
      oldDelegate.held != held ||
      oldDelegate.compact != compact;
}

/// Würfel-Dock am unteren Rand des Spielscreens (App-Würfel & Echte Würfel).
class DiceBoard extends StatelessWidget {
  const DiceBoard({
    super.key,
    required this.session,
    required this.rollAnimation,
    required this.dustAnimation,
    required this.spinning,
    required this.lastLanded,
    required this.onRoll,
    required this.onUndo,
    required this.locked,
  });

  final SessionController session;
  final Animation<double> rollAnimation;
  final Animation<double> dustAnimation;
  final Set<int> spinning;
  final Set<int> lastLanded;
  final VoidCallback onRoll;
  final VoidCallback onUndo;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final evening = session.evening!;
    final turn = evening.turn;
    final physical = evening.diceMode == DiceMode.physical;
    final canInput = !locked && !evening.sheet.isComplete;
    final colors = context.kxColors;
    final m = context.kxMetrics;
    final motion = context.kxMotion;
    final leftHanded = m.leftHanded;

    final undo = evening.game.canUndo
        ? KerbeButton(
            label: 'Letzten Eintrag rückgängig machen',
            height: m.button,
            width: m.button,
            onTap: locked ? null : onUndo,
            child: const PixelIcon(PixelGlyph.undo, size: 22),
          )
        : null;

    return Kerbe(
      variant: KerbeVariant.dock,
      child: Padding(
        padding: EdgeInsets.all(m.spaceMd),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (physical) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'DEINE WÜRFEL',
                    style: TextStyle(
                      fontSize: m.sectionLabelFontSize,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: colors.trayMuted,
                    ),
                  ),
                  Kerbe(
                    variant: KerbeVariant.badge,
                    fillColor: turn.isReady
                        ? colors.accentSuccess
                        : colors.surfaceAlt,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      child: Text(
                        '${turn.faces.length}/${TurnDice.count} Würfel',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: turn.isReady
                              ? colors.onAccentPrimary
                              : colors.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: m.spaceXs),
            ],
            Dither(
              tray: true,
              child: SizedBox(
                height: m.die + 2 * m.spaceMd,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (motion.allowParticles)
                      IgnorePointer(
                        child: AnimatedBuilder(
                          animation: dustAnimation,
                          builder: (context, _) => CustomPaint(
                            painter: RollDustPainter(
                              colors: colors,
                              progress: dustAnimation.value,
                              slots: lastLanded,
                              particleScale: motion.particleMultiplier,
                            ),
                          ),
                        ),
                      ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        for (var index = 0; index < TurnDice.count; index++)
                          Flexible(
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final size = math.min(
                                  m.die,
                                  constraints.maxWidth - m.spaceXs,
                                );
                                final face = index < turn.faces.length
                                    ? turn.faces[index]
                                    : null;
                                final held = turn.held.contains(index);
                                final freeRank = spinning.contains(index)
                                    ? spinning.where((i) => i < index).length
                                    : 0;
                                return Pressable(
                                  key: ValueKey('die-$index'),
                                  label: face == null
                                      ? 'Würfel ${index + 1}, leer'
                                      : 'Würfel ${index + 1}, $face Augen'
                                            '${physical
                                                ? ', entfernen'
                                                : held
                                                ? ', gehalten'
                                                : ', halten'}',
                                  selected: physical || face == null
                                      ? null
                                      : held,
                                  onTap: !canInput || face == null
                                      ? null
                                      : physical
                                      ? () => session.removeFace(index)
                                      : () => session.toggleHeld(index),
                                  child: SizedBox(
                                    width: math.max(m.target, size),
                                    height: m.die + m.spaceMd,
                                    child: Center(
                                      child: _AnimatedDie(
                                        index: index,
                                        freeRank: freeRank,
                                        animation: rollAnimation,
                                        spinning: spinning.contains(index),
                                        anySpinning: spinning.isNotEmpty,
                                        size: size,
                                        face: face,
                                        held: held,
                                        emptyHint: physical
                                            ? '${index + 1}'
                                            : '?',
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: m.spaceSm),
            if (physical)
              _PhysicalKeypad(
                session: session,
                canInput: canInput,
                isReady: turn.isReady,
                undo: undo,
                leftHanded: leftHanded,
              )
            else
              Row(
                children: [
                  if (undo != null && !leftHanded) ...[
                    undo,
                    SizedBox(width: m.spaceSm),
                  ],
                  Expanded(
                    child: Opacity(
                      opacity: canInput && turn.canRoll ? 1.0 : 0.55,
                      child: KerbeButton(
                        key: const ValueKey('roll'),
                        variant: KerbeVariant.highlight,
                        label:
                            'Würfeln, noch ${TurnDice.maxRolls - turn.rolls} Würfe',
                        height: m.button,
                        onTap: canInput ? onRoll : null,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: m.spaceSm),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'WÜRFELN',
                                  style: context.kxDisplay(
                                    m.ctaPrimaryFontSize,
                                    color: colors.onHeld,
                                    letterSpacing: 2,
                                  ),
                                ),
                                SizedBox(width: m.spaceMd),
                                for (
                                  var roll = 0;
                                  roll < TurnDice.maxRolls;
                                  roll++
                                )
                                  Container(
                                    width: 10,
                                    height: 10,
                                    margin: EdgeInsets.only(right: m.spaceXs),
                                    decoration: BoxDecoration(
                                      color:
                                          roll < TurnDice.maxRolls - turn.rolls
                                          ? colors.onHeld
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(2),
                                      border: Border.all(
                                        color: colors.onHeld.withValues(
                                          alpha:
                                              roll <
                                                  TurnDice.maxRolls - turn.rolls
                                              ? 1.0
                                              : 0.45,
                                        ),
                                        width: 2,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (undo != null && leftHanded) ...[
                    SizedBox(width: m.spaceSm),
                    undo,
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _PhysicalKeypad extends StatelessWidget {
  const _PhysicalKeypad({
    required this.session,
    required this.canInput,
    required this.isReady,
    required this.undo,
    required this.leftHanded,
  });

  final SessionController session;
  final bool canInput;
  final bool isReady;
  final Widget? undo;
  final bool leftHanded;

  @override
  Widget build(BuildContext context) {
    final colors = context.kxColors;
    final m = context.kxMetrics;
    final keypad = Container(
      padding: EdgeInsets.symmetric(horizontal: m.spaceXs, vertical: m.spaceXs),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        border: Border.all(color: colors.border, width: 2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (var face = 1; face <= 6; face++)
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Pressable(
                  label: '$face Augen hinzufügen',
                  onTap: canInput && !isReady
                      ? () => session.addFace(face)
                      : null,
                  child: Opacity(
                    opacity: canInput && !isReady ? 1 : 0.45,
                    child: SizedBox(
                      height: m.target,
                      child: Center(
                        child: DieFace(face, size: 32, compact: true),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    if (undo == null) return keypad;
    return Row(
      children: [
        if (!leftHanded) ...[undo!, SizedBox(width: m.spaceSm)],
        Expanded(child: keypad),
        if (leftHanded) ...[SizedBox(width: m.spaceSm), undo!],
      ],
    );
  }
}

class _AnimatedDie extends StatelessWidget {
  const _AnimatedDie({
    required this.index,
    required this.freeRank,
    required this.animation,
    required this.spinning,
    required this.anySpinning,
    required this.size,
    required this.face,
    required this.held,
    required this.emptyHint,
  });

  final int index;
  final int freeRank;
  final Animation<double> animation;
  final bool spinning;
  final bool anySpinning;
  final double size;
  final int? face;
  final bool held;
  final String emptyHint;

  @override
  Widget build(BuildContext context) {
    final motion = context.kxMotion;
    final allowMotion = motion.allowMotion;

    // Gehaltener Würfel: NUR Farbwechsel + leichtes Anheben (-5 px, scale 1.05).
    // Bei Reduce Motion: KEINE Bewegung, nur Farbwechsel!
    if (held) {
      final targetY = allowMotion ? -5.0 : 0.0;
      final targetScale = allowMotion ? 1.05 : 1.0;

      Widget die = TweenAnimationBuilder<double>(
        tween: Tween<double>(end: 1.0),
        duration: allowMotion && motion.allowJuice
            ? motion.holdDuration
            : Duration.zero,
        curve: motion.pixelCurveFast,
        builder: (context, value, child) {
          // Kurzer 1.08 → 1.05 Snap beim Halten
          final overshoot = allowMotion && motion.allowJuice && value < 0.75
              ? 1.08
              : targetScale;
          return Transform.translate(
            offset: Offset(0, targetY * value),
            child: Transform.scale(scale: overshoot, child: child),
          );
        },
        child: DieFace(face, size: size, held: true),
      );

      // Minimales Zucken (±1 px) gehaltener Würfel während andere rollen
      if (anySpinning && motion.allowJuice) {
        die = AnimatedBuilder(
          animation: animation,
          child: die,
          builder: (context, child) {
            final t = animation.value;
            final jitter = t > 0 && t < 0.4
                ? (((t * 10).floor().isEven) ? 1.0 : -1.0)
                : 0.0;
            return Transform.translate(offset: Offset(jitter, 0), child: child);
          },
        );
      }
      return die;
    }

    if (!spinning || face == null || !allowMotion) {
      return DieFace(face, size: size, emptyHint: emptyHint);
    }

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        // Stagger: +35 ms pro freiem Würfel (~0.054 pro Würfel bei 650 ms)
        final staggerStart = (freeRank * 0.05).clamp(0.0, 0.22);
        final localRaw = ((animation.value - staggerStart) / (1 - staggerStart))
            .clamp(0.0, 1.0);
        final step = (localRaw * 10).floor();
        final t = step / 10.0;

        double scale;
        double lift;
        if (t < 0.8) {
          final airT = t / 0.8;
          final arc = math.sin(math.pi * airT);
          scale = 1.0 + 0.28 * arc;
          lift = -8.0 * arc;
        } else if (t < 0.9) {
          // Lande-Squash
          scale = 0.92;
          lift = 1.0;
        } else if (t < 1.0) {
          scale = 1.04;
          lift = 0.0;
        } else {
          scale = 1.0;
          lift = 0.0;
        }

        final dir = index.isEven ? 1.0 : -1.0;
        final rotT = (t / 0.8).clamp(0.0, 1.0);
        final matrix = Matrix4.identity()
          ..setEntry(3, 2, 1 / 420)
          ..translateByDouble(0, lift, 0, 1)
          ..scaleByDouble(scale, scale, 1, 1)
          ..rotateX(2 * math.pi * rotT * dir)
          ..rotateY(2 * math.pi * rotT * -dir)
          ..rotateZ(dir * math.sin(2 * math.pi * rotT) * 0.35);

        return Transform(
          alignment: Alignment.center,
          transform: matrix,
          child: DieFace(
            t >= 0.8 ? face : (face! + step + index) % 6 + 1,
            size: size,
          ),
        );
      },
    );
  }
}
