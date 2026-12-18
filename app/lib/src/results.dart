import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:kniffex_engine/kniffex_engine.dart';

import 'design.dart';
import 'navigation.dart';
import 'score_card.dart';
import 'session.dart';

String _date(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';

class GameEndScreen extends StatelessWidget {
  const GameEndScreen({
    super.key,
    required this.session,
    required this.evening,
    required this.onUndo,
    required this.onNext,
    required this.onFinish,
  });

  final SessionController session;
  final Evening evening;
  final VoidCallback onUndo, onNext, onFinish;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final m = design.metrics;
    final scores = Round([evening.game]).standings;
    final ordered = scores.keys.toList();
    final winners = scores.values
        .where((score) => score == scores.values.first)
        .length;
    final winner = evening.players[_playerIndex(ordered.first)].name;
    final podium = [1, 0, 2].where((index) => index < ordered.length);
    final highlights = <String>[
      for (var index = 0; index < evening.players.length; index++)
        ..._highlights(
          evening.players[index],
          evening.game.sheets[Evening.slot(index)]!,
        ),
    ];

    return Paper(
      child: Stack(
        children: [
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconPlate(Icons.menu, 'Menü', () => Navigator.pop(context)),
                  IconPlate(
                    Icons.undo,
                    'Letzten Eintrag rückgängig machen',
                    onUndo,
                  ),
                ],
              ),
              SizedBox(height: m.gap),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(vertical: m.gap),
                  children: [
                    Text(
                      'SPIEL ${evening.gameIndex + 1} VON ${evening.gameCount} BEENDET',
                      textAlign: TextAlign.center,
                      style: design.label,
                    ),
                    SizedBox(height: m.gap),
                    Text(
                      winners == 1
                          ? '${winner.toUpperCase()} GEWINNT'
                          : 'GLEICHSTAND',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: design.heroFont,
                        fontSize: m.action,
                        height: .94,
                        color: design.colors.red,
                        shadows: [
                          Shadow(
                            color: design.colors.bevelDark,
                            offset: Offset(m.border, m.border),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: m.section),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final place in podium)
                          Expanded(
                            child: _podium(
                              context,
                              evening.players[_playerIndex(ordered[place])],
                              scores[ordered[place]]!,
                              scores.values.toList().indexOf(
                                    scores[ordered[place]]!,
                                  ) +
                                  1,
                            ),
                          ),
                      ],
                    ),
                    if (ordered.length > 3) ...[
                      SizedBox(height: m.gap),
                      Kerbe(
                        child: Column(
                          children: [
                            for (final slot in ordered.skip(3))
                              _resultLine(
                                context,
                                evening.players[_playerIndex(slot)].name,
                                '${scores[slot]}',
                              ),
                          ],
                        ),
                      ),
                    ],
                    SizedBox(height: m.section),
                    Section(
                      'HIGHLIGHTS',
                      Kerbe(
                        child: Padding(
                          padding: EdgeInsets.all(m.inset),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final highlight
                                  in highlights.isEmpty
                                      ? [
                                          'Höchste Punktzahl · ${scores.values.first} Punkte',
                                        ]
                                      : highlights)
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    vertical: m.small,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: m.gap,
                                        height: m.gap,
                                        color: design.colors.ink,
                                      ),
                                      SizedBox(width: m.gap),
                                      Expanded(child: Text(highlight)),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: m.gap),
              if (!evening.isComplete)
                PlateButton(
                  tone: KerbeTone.dark,
                  height: m.action,
                  onTap: onNext,
                  child: Text(
                    'NÄCHSTES SPIEL · ${evening.gameIndex + 2}/${evening.gameCount}',
                    textAlign: TextAlign.center,
                    style: design.display(
                      m.large,
                      color: design.colors.inverse,
                    ),
                  ),
                ),
              PlateButton(
                tone: evening.isComplete ? KerbeTone.dark : KerbeTone.light,
                height: evening.isComplete ? m.action : m.target,
                onTap: evening.isComplete
                    ? onFinish
                    : () => openScreen(
                        context,
                        session,
                        EveningScreen(session, evening: evening),
                      ),
                child: const Text(
                  'Gesamtwertung des Abends',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          if (motionEnabled(context, session))
            Positioned.fill(
              child: IgnorePointer(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 900),
                  builder: (context, progress, _) => CustomPaint(
                    painter: _CelebrationPainter(design, progress),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Iterable<String> _highlights(Participant player, PlayerSheet sheet) sync* {
    if (sheet.extraKniffelBonus > 0) {
      yield '${player.name} · +${sheet.extraKniffelBonus} Fünferpasch-Bonus';
    } else if ((sheet.scores[Category.kniffel] ?? 0) > 0) {
      yield '${player.name} · Fünferpasch';
    }
    if (sheet.upperBonus > 0) {
      yield '${player.name} · Bonus oben (${sheet.upperSubtotal}/${PlayerSheet.upperBonusThreshold})';
    }
    if ((sheet.scores[Category.largeStraight] ?? 0) > 0) {
      yield '${player.name} · ${Category.largeStraight.label}';
    }
  }

  Widget _podium(
    BuildContext context,
    Participant player,
    int score,
    int rank,
  ) {
    final design = context.design;
    final m = design.metrics;
    final c = design.colors;
    final color = switch (rank) {
      1 => c.red,
      2 => c.blue,
      _ => c.green,
    };
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: m.small),
      child: Column(
        children: [
          Text(
            player.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: design.display(m.name),
          ),
          Text('$score', style: design.display(m.heading, color: color)),
          SizedBox(height: m.gap),
          Kerbe(
            child: ColoredBox(
              color: color,
              child: Dither(
                child: SizedBox(
                  height: switch (rank) {
                    1 => m.target * 2.8,
                    2 => m.target * 2.1,
                    _ => m.target * 1.45,
                  },
                  width: double.infinity,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: EdgeInsets.only(top: m.gap),
                      child: Text(
                        '$rank',
                        style: design.display(m.heading, color: c.deep),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CelebrationPainter extends CustomPainter {
  const _CelebrationPainter(this.design, this.progress);
  final KniffexDesign design;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress >= 1) return;
    final random = math.Random(15);
    final paint = Paint()..isAntiAlias = false;
    final length = design.metrics.small;
    for (var index = 0; index < 30; index++) {
      final x = size.width * (.12 + random.nextDouble() * .76);
      final drift = random.nextDouble() - .5;
      final fall = random.nextDouble() * .48 + .12;
      paint.color = design.colors
          .player(index % 6)
          .withValues(alpha: 1 - progress);
      canvas.drawRect(
        Rect.fromLTWH(
          x + drift * progress * size.width,
          size.height * fall * progress,
          length,
          length,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_CelebrationPainter oldDelegate) =>
      progress != oldDelegate.progress || design != oldDelegate.design;
}

int _playerIndex(String slot) => int.parse(slot.substring(1));

Widget _resultLine(BuildContext context, String label, String value) {
  final design = context.design;
  final m = design.metrics;
  return Container(
    constraints: BoxConstraints(minHeight: m.target),
    padding: EdgeInsets.symmetric(horizontal: m.inset),
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(color: design.colors.ink, width: m.pixel),
      ),
    ),
    child: Row(
      children: [
        Expanded(child: Text(label, style: design.display(m.name))),
        SizedBox(width: m.gap),
        Text(value, style: design.display(m.name, color: design.colors.red)),
      ],
    ),
  );
}

class EveningScreen extends StatelessWidget {
  const EveningScreen(
    this.session, {
    super.key,
    this.evening,
    this.detail = false,
  });

  final SessionController session;
  final Evening? evening;
  final bool detail;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) {
      final design = context.design;
      final m = design.metrics;
      final visible = evening ?? session.evening;
      final past = session.history
          .where((entry) => !identical(entry, visible))
          .toList();
      return Paper(
        child: Column(
          children: [
            ScreenHeader(visible == null ? 'Verlauf' : 'Spieleabend'),
            SizedBox(height: m.inset),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(vertical: m.small),
                children: [
                  if (visible != null) ...[
                    Text(
                      '${_date(visible.date)} · ${visible.completedGames} von ${visible.gameCount} Spielen beendet',
                      style: design.label,
                    ),
                    SizedBox(height: m.small),
                    _EveningTable(visible),
                    SizedBox(height: m.section),
                  ],
                  if (!detail)
                    Section(
                      'FRÜHERE ABENDE',
                      Kerbe(
                        child: past.isEmpty
                            ? Padding(
                                padding: EdgeInsets.all(m.inset),
                                child: const Text(
                                  'Hier erscheinen deine abgeschlossenen Spieleabende.',
                                ),
                              )
                            : Column(
                                children: [
                                  for (final entry in past)
                                    _historyRow(context, entry),
                                ],
                              ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget _historyRow(BuildContext context, Evening entry) {
    final design = context.design;
    final m = design.metrics;
    final scores = entry.standings;
    final winners = scores.values
        .where((score) => score == scores.values.first)
        .length;
    final winner = entry.players[_playerIndex(scores.keys.first)].name;
    final result = winners == 1 ? winner : 'Gleichstand';
    return Pressable(
      onTap: () => openScreen(
        context,
        session,
        EveningScreen(session, evening: entry, detail: true),
      ),
      child: Container(
        constraints: BoxConstraints(minHeight: m.button),
        padding: EdgeInsets.symmetric(horizontal: m.inset, vertical: m.small),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: design.colors.ink, width: m.pixel),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_date(entry.date), style: design.display(m.name)),
                  Text(
                    '${entry.gameCount == 1 ? '1 Spiel' : '${entry.gameCount} Spiele'} · ${entry.players.length} Spieler/Teams',
                    style: design.label,
                  ),
                ],
              ),
            ),
            SizedBox(width: m.gap),
            Flexible(
              child: Text(
                '$result · ${scores.values.first}',
                textAlign: TextAlign.end,
                style: TextStyle(color: design.colors.red),
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}

class _EveningTable extends StatelessWidget {
  const _EveningTable(this.evening);
  final Evening evening;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final m = design.metrics;
    final c = design.colors;
    final games = evening.games;
    final standings = evening.standings;
    final slots = standings.isEmpty
        ? List.generate(evening.players.length, Evening.slot)
        : standings.keys.toList();
    return Kerbe(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final minimum = m.target * (evening.gameCount + 4);
          final width = math.max(minimum, constraints.maxWidth);
          final table = SizedBox(
            width: width,
            child: Column(
              children: [
                Dither(
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(m.gap),
                          child: Text('SPIEL', style: design.label),
                        ),
                      ),
                      for (var index = 0; index < evening.gameCount; index++)
                        _value(context, '${index + 1}.', header: true),
                      _value(context, 'Σ', total: true, header: true),
                    ],
                  ),
                ),
                for (final slot in slots)
                  Container(
                    constraints: BoxConstraints(minHeight: m.target),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: c.ink, width: m.pixel),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.all(m.gap),
                            child: Row(
                              children: [
                                PlayerMarker(_playerIndex(slot)),
                                SizedBox(width: m.gap),
                                Expanded(
                                  child: Text(
                                    evening.players[_playerIndex(slot)].name,
                                    style: design.display(m.score),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        for (var index = 0; index < evening.gameCount; index++)
                          _value(
                            context,
                            index < games.length && games[index].isComplete
                                ? '${games[index].sheets[slot]!.total}'
                                : '–',
                          ),
                        _value(
                          context,
                          standings.containsKey(slot)
                              ? '${standings[slot]}'
                              : '–',
                          total: true,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
          return width > constraints.maxWidth
              ? SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: table,
                )
              : table;
        },
      ),
    );
  }

  Widget _value(
    BuildContext context,
    String value, {
    bool total = false,
    bool header = false,
  }) {
    final design = context.design;
    return SizedBox(
      width: total ? design.metrics.button : design.metrics.target,
      child: Text(
        value,
        textAlign: TextAlign.center,
        style: header
            ? design.label
            : design.display(
                total ? design.metrics.name : design.metrics.score,
                color: total ? design.colors.red : null,
              ),
      ),
    );
  }
}
