import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'design.dart';
import 'session.dart';

class DieFace extends StatelessWidget {
  const DieFace(
    this.face, {
    super.key,
    required this.size,
    this.held = false,
    this.compact = false,
  });
  final int? face;
  final double size;
  final bool held, compact;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(
      painter: _DiePainter(context.design, face, held: held, compact: compact),
    ),
  );
}

class _DiePainter extends CustomPainter {
  const _DiePainter(
    this.design,
    this.face, {
    required this.held,
    required this.compact,
  });
  final KniffexDesign design;
  final int? face;
  final bool held, compact;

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
    final colors = design.colors;
    final m = design.metrics;
    final side = size.width;
    final edge = compact ? m.pixel : m.border;
    final rect = Offset.zero & size;
    final radius = Radius.circular(side * .16);
    final shape = RRect.fromRectAndRadius(rect, radius);
    final paint = Paint();

    if (face == null) {
      canvas.drawRRect(shape, paint..color = colors.deep);
      canvas.drawRRect(shape.deflate(edge), paint..color = colors.trayLight);
      canvas.drawRRect(shape.deflate(edge * 2), paint..color = colors.tray);
      return;
    }
    if (!compact) {
      canvas.drawRRect(
        shape.shift(Offset(edge, held ? m.gap : m.small)),
        paint..color = colors.dieShadow,
      );
    }
    canvas.drawRRect(
      shape,
      paint
        ..color = compact
            ? colors.ink
            : held
            ? colors.yellowShade
            : colors.dieShade,
    );
    final well = Rect.fromLTRB(
      compact ? edge : 0,
      compact ? edge : 0,
      side - (compact ? edge : 0),
      side - edge,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(well, radius),
      paint..color = held ? colors.yellowLight : colors.white,
    );
    if (held) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          well.shift(Offset(0, edge)).intersect(well),
          radius,
        ),
        paint..color = colors.yellow,
      );
    }
    final pip = (side * .14).roundToDouble();
    for (final index in _pips[face]!) {
      final x = side * (.27 + index % 3 * .23);
      final y = side * (.25 + index ~/ 3 * .23);
      canvas.drawRect(
        Rect.fromLTWH(x - pip / 2, y - pip / 2, pip, pip),
        paint..color = colors.yellowInk,
      );
    }
  }

  @override
  bool shouldRepaint(_DiePainter oldDelegate) =>
      design != oldDelegate.design ||
      face != oldDelegate.face ||
      held != oldDelegate.held ||
      compact != oldDelegate.compact;
}

class DiceBoard extends StatelessWidget {
  const DiceBoard({
    super.key,
    required this.session,
    required this.rollAnimation,
    required this.spinning,
    required this.onRoll,
    required this.onUndo,
    required this.locked,
  });

  final SessionController session;
  final Animation<double> rollAnimation;
  final Set<int> spinning;
  final VoidCallback onRoll, onUndo;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final evening = session.evening!;
    final turn = evening.turn;
    final physical = evening.diceMode == DiceMode.physical;
    final canInput = !locked && !evening.sheet.isComplete;
    final design = context.design;
    final m = design.metrics;
    final colors = design.colors;
    final undo = evening.game.canUndo
        ? IconPlate(
            Icons.undo,
            'Letzten Eintrag rückgängig machen',
            locked ? null : onUndo,
          )
        : null;

    return Kerbe(
      tone: KerbeTone.dark,
      child: Padding(
        padding: EdgeInsets.all(m.inset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Dither(
              tray: true,
              child: SizedBox(
                height: m.die + 2 * m.inset,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (var index = 0; index < TurnDice.count; index++)
                      Flexible(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final size = math.min(
                              m.die,
                              constraints.maxWidth - m.small,
                            );
                            final face = index < turn.faces.length
                                ? turn.faces[index]
                                : null;
                            final held = turn.held.contains(index);
                            return Pressable(
                              label: face == null
                                  ? 'Würfel ${index + 1}, leer'
                                  : 'Würfel ${index + 1}, $face Augen'
                                        '${physical
                                            ? ', entfernen'
                                            : held
                                            ? ', gehalten'
                                            : ', halten'}',
                              selected: physical || face == null ? null : held,
                              onTap: !canInput || face == null
                                  ? null
                                  : physical
                                  ? () => session.removeFace(index)
                                  : () => session.toggleHeld(index),
                              child: SizedBox(
                                width: math.max(m.target, size),
                                height: m.die + m.inset,
                                child: Center(
                                  child: _RollingDie(
                                    index: index,
                                    animation: rollAnimation,
                                    spinning: spinning.contains(index),
                                    size: size,
                                    face: face,
                                    held: held,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(height: m.gap),
            if (physical)
              LayoutBuilder(
                builder: (context, constraints) {
                  final keypadWidth = 6 * m.target + 5 * m.small;
                  final keypad = Wrap(
                    alignment: WrapAlignment.center,
                    spacing: m.small,
                    runSpacing: m.small,
                    children: [
                      for (var face = 1; face <= 6; face++)
                        Pressable(
                          label: '$face Augen hinzufügen',
                          onTap: canInput && !turn.isReady
                              ? () => session.addFace(face)
                              : null,
                          child: Opacity(
                            opacity: canInput && !turn.isReady ? 1 : .55,
                            child: SizedBox.square(
                              dimension: m.target,
                              child: Center(
                                child: DieFace(
                                  face,
                                  size: m.heading,
                                  compact: true,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                  if (undo == null) return keypad;
                  if (constraints.maxWidth >=
                      keypadWidth + m.target + 2 * m.border + m.gap) {
                    return Row(
                      children: [
                        undo,
                        SizedBox(width: m.gap),
                        Expanded(child: keypad),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      keypad,
                      Align(alignment: Alignment.centerLeft, child: undo),
                    ],
                  );
                },
              )
            else
              Row(
                children: [
                  if (undo != null) ...[undo, SizedBox(width: m.gap)],
                  Expanded(
                    child: PlateButton(
                      key: const ValueKey('roll'),
                      tone: KerbeTone.accent,
                      label:
                          'Würfeln, noch ${TurnDice.maxRolls - turn.rolls} Würfe',
                      height: m.button,
                      onTap: canInput && turn.canRoll ? onRoll : null,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: m.gap),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'WÜRFELN',
                                style: design.display(
                                  m.large,
                                  color: colors.yellowInk,
                                ),
                              ),
                              SizedBox(width: m.inset),
                              for (
                                var roll = 0;
                                roll < TurnDice.maxRolls;
                                roll++
                              )
                                Container(
                                  width: m.gap + m.border,
                                  height: m.gap + m.border,
                                  margin: EdgeInsets.only(right: m.small),
                                  decoration: BoxDecoration(
                                    color: roll < TurnDice.maxRolls - turn.rolls
                                        ? colors.yellowInk
                                        : colors.yellowShade,
                                    border: Border.all(
                                      color: colors.yellowInk,
                                      width: m.pixel,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _RollingDie extends StatelessWidget {
  const _RollingDie({
    required this.index,
    required this.animation,
    required this.spinning,
    required this.size,
    required this.face,
    required this.held,
  });

  final int index;
  final Animation<double> animation;
  final bool spinning, held;
  final double size;
  final int? face;

  @override
  Widget build(BuildContext context) {
    final m = context.design.metrics;
    if (held) {
      return Transform.translate(
        offset: Offset(0, -m.small),
        child: DieFace(face, size: size, held: true),
      );
    }
    if (!spinning || face == null) return DieFace(face, size: size);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final step = (animation.value * 10).floor();
        final t = step / 10;
        final arc = math.sin(math.pi * t);
        final direction = index.isEven ? 1 : -1;
        final matrix = Matrix4.identity()
          ..setEntry(3, 2, 1 / 420)
          ..translateByDouble(0, -m.gap * arc, 0, 1)
          ..scaleByDouble(1 + .26 * arc, 1 + .26 * arc, 1, 1)
          ..rotateX(2 * math.pi * t * direction)
          ..rotateY(2 * math.pi * t * -direction)
          ..rotateZ(direction * math.sin(2 * math.pi * t) * .4);
        return Transform(
          alignment: Alignment.center,
          transform: matrix,
          child: DieFace(
            t >= .8 ? face : (face! + step + index) % 6 + 1,
            size: size,
          ),
        );
      },
    );
  }
}
