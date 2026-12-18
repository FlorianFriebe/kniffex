import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:kniffex_engine/kniffex_engine.dart';

import 'design.dart';
import 'juice.dart';
import 'navigation.dart';
import 'score_card.dart';
import 'session.dart';

String _date(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';

class _HighlightItem {
  const _HighlightItem(this.glyph, this.text, {this.accent = false});

  final PixelGlyph glyph;
  final String text;
  final bool accent;
}

class GameEndScreen extends StatefulWidget {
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
  final VoidCallback onUndo;
  final VoidCallback onNext;
  final VoidCallback onFinish;

  @override
  State<GameEndScreen> createState() => _GameEndScreenState();
}

class _GameEndScreenState extends State<GameEndScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _celebration;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _celebration = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      final motion = context.kxMotion;
      widget.session.hapticMedium();
      if (motion.allowMotion && motion.allowJuice) {
        _celebration.forward(from: 0);
      } else {
        _celebration.value = 1.0;
      }
    }
  }

  @override
  void dispose() {
    _celebration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kxColors;
    final m = context.kxMetrics;
    final motion = context.kxMotion;
    final evening = widget.evening;
    final scores = Round([evening.game]).standings;
    final ordered = scores.keys.toList();
    final winners = scores.values
        .where((score) => score == scores.values.first)
        .length;
    final winner = evening.players[_playerIndex(ordered.first)].name;
    final podium = [1, 0, 2].where((index) => index < ordered.length);
    final highlights = <_HighlightItem>[
      for (var index = 0; index < evening.players.length; index++)
        ..._highlights(
          evening.players[index],
          evening.game.sheets[Evening.slot(index)]!,
        ),
    ];

    return TableSurface(
      child: Stack(
        children: [
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconPlate(
                    PixelGlyph.menu,
                    'Menü',
                    () => Navigator.pop(context),
                  ),
                  IconPlate(
                    PixelGlyph.undo,
                    'Letzten Eintrag rückgängig machen',
                    widget.onUndo,
                  ),
                ],
              ),
              SizedBox(height: m.spaceSm),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(vertical: m.spaceSm),
                  children: [
                    Text(
                      'SPIEL ${evening.gameIndex + 1} VON ${evening.gameCount} BEENDET',
                      textAlign: TextAlign.center,
                      style: context.kxSectionLabel,
                    ),
                    SizedBox(height: m.spaceSm),
                    Text(
                      winners == 1
                          ? '${winner.toUpperCase()} GEWINNT'
                          : 'GLEICHSTAND',
                      textAlign: TextAlign.center,
                      style: context
                          .kxHero(
                            m.displayBannerFontSize,
                            color: c.accentDanger,
                          )
                          .copyWith(
                            height: 0.96,
                            shadows: [
                              Shadow(
                                color: c.shadow,
                                offset: const Offset(3, 3),
                              ),
                            ],
                          ),
                    ),
                    SizedBox(height: m.spaceXl),
                    AnimatedBuilder(
                      animation: _celebration,
                      builder: (context, _) => Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final place in podium)
                            Expanded(
                              child: _podium(
                                context,
                                slotIndex: _playerIndex(ordered[place]),
                                player: evening
                                    .players[_playerIndex(ordered[place])],
                                score: scores[ordered[place]]!,
                                rank:
                                    scores.values.toList().indexOf(
                                      scores[ordered[place]]!,
                                    ) +
                                    1,
                                progress: _celebration.value,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (ordered.length > 3) ...[
                      SizedBox(height: m.spaceSm),
                      Kerbe(
                        variant: KerbeVariant.card,
                        child: Column(
                          children: [
                            for (final slot in ordered.skip(3))
                              _resultLine(
                                context,
                                _playerIndex(slot),
                                evening.players[_playerIndex(slot)].name,
                                '${scores[slot]}',
                              ),
                          ],
                        ),
                      ),
                    ],
                    SizedBox(height: m.spaceXl),
                    Section(
                      'HIGHLIGHTS',
                      Kerbe(
                        variant: KerbeVariant.card,
                        child: Padding(
                          padding: EdgeInsets.all(m.spaceMd),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final item
                                  in highlights.isEmpty
                                      ? [
                                          _HighlightItem(
                                            PixelGlyph.crown,
                                            'Höchste Punktzahl · ${scores.values.first} Punkte',
                                            accent: true,
                                          ),
                                        ]
                                      : highlights)
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    vertical: m.spaceXs,
                                  ),
                                  child: Row(
                                    children: [
                                      Kerbe(
                                        variant: KerbeVariant.badge,
                                        fillColor: item.accent
                                            ? c.held
                                            : c.surfaceAlt,
                                        child: Padding(
                                          padding: const EdgeInsets.all(4),
                                          child: PixelIcon(
                                            item.glyph,
                                            size: 14,
                                            color: item.accent
                                                ? c.onHeld
                                                : c.ink,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: m.spaceSm),
                                      Expanded(
                                        child: Text(
                                          item.text,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w500,
                                            color: c.ink,
                                          ),
                                        ),
                                      ),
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
              SizedBox(height: m.spaceSm),
              if (!evening.isComplete) ...[
                KerbeButton(
                  variant: KerbeVariant.primary,
                  height: m.action,
                  onTap: widget.onNext,
                  child: Text(
                    'NÄCHSTES SPIEL · ${evening.gameIndex + 2}/${evening.gameCount}',
                    textAlign: TextAlign.center,
                    style: context.kxDisplay(
                      m.ctaPrimaryFontSize,
                      color: c.onAccentPrimary,
                    ),
                  ),
                ),
                SizedBox(height: m.spaceSm),
              ],
              KerbeButton(
                variant: evening.isComplete
                    ? KerbeVariant.primary
                    : KerbeVariant.control,
                height: evening.isComplete ? m.action : m.target,
                onTap: evening.isComplete
                    ? widget.onFinish
                    : () => openScreen(
                        context,
                        widget.session,
                        EveningScreen(widget.session, evening: evening),
                      ),
                child: Text(
                  'Gesamtwertung des Abends',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: evening.isComplete ? c.onAccentPrimary : c.ink,
                  ),
                ),
              ),
            ],
          ),
          if (motion.allowParticles)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _celebration,
                  builder: (context, _) => CustomPaint(
                    painter: PixelConfettiPainter(
                      colors: c,
                      progress: _celebration.value,
                      count: motion.particleCount(48),
                      seed: 42,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Iterable<_HighlightItem> _highlights(
    Participant player,
    PlayerSheet sheet,
  ) sync* {
    if (sheet.extraKniffelBonus > 0) {
      yield _HighlightItem(
        PixelGlyph.star,
        '${player.name} · +${sheet.extraKniffelBonus} Fünferpasch-Bonus',
        accent: true,
      );
    } else if ((sheet.scores[Category.kniffel] ?? 0) > 0) {
      yield _HighlightItem(
        PixelGlyph.star,
        '${player.name} · Fünferpasch',
        accent: true,
      );
    }
    if (sheet.upperBonus > 0) {
      yield _HighlightItem(
        PixelGlyph.bolt,
        '${player.name} · Bonus oben (${sheet.upperSubtotal}/${PlayerSheet.upperBonusThreshold})',
      );
    }
    if ((sheet.scores[Category.largeStraight] ?? 0) > 0) {
      yield _HighlightItem(
        PixelGlyph.straight,
        '${player.name} · ${Category.largeStraight.label}',
      );
    }
  }

  Widget _podium(
    BuildContext context, {
    required int slotIndex,
    required Participant player,
    required int score,
    required int rank,
    required double progress,
  }) {
    final c = context.kxColors;
    final m = context.kxMetrics;
    final motion = context.kxMotion;
    final fullHeight = switch (rank) {
      1 => 116.0,
      2 => 88.0,
      _ => 64.0,
    };

    // Gestuftes Hochfahren: Platz 3 (0.0) → Platz 2 (0.15) → Platz 1 (0.30)
    final start = switch (rank) {
      3 => 0.0,
      2 => 0.15,
      _ => 0.30,
    };
    final localRaw = ((progress - start) / 0.45).clamp(0.0, 1.0);
    final factor = motion.allowMotion && motion.allowJuice
        ? ((localRaw * 6).floor() / 6.0).clamp(0.15, 1.0)
        : 1.0;

    // Krone fällt gestuft auf Platz 1
    final crownT = ((progress - 0.55) / 0.30).clamp(0.0, 1.0);
    final crownStep = motion.allowMotion && motion.allowJuice
        ? (crownT * 4).floor() / 4.0
        : 1.0;

    final pillarColor = switch (rank) {
      1 => c.held,
      2 => c.accentPrimary,
      _ => c.surfaceAlt,
    };
    final pillarInk = switch (rank) {
      1 => c.onHeld,
      2 => c.onAccentPrimary,
      _ => c.ink,
    };

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: m.spaceXs),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (rank == 1)
            Opacity(
              opacity: crownStep > 0 ? 1.0 : 0.0,
              child: Transform.translate(
                offset: Offset(0, -14.0 * (1.0 - crownStep)),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Kerbe(
                    variant: KerbeVariant.badge,
                    fillColor: c.held,
                    child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: PixelIcon(
                        PixelGlyph.crown,
                        size: 16,
                        color: c.onHeld,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              PlayerEmblem(slotIndex, size: 16),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  player.name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.kxDisplay(
                    m.headingCardFontSize,
                    color: c.onBackground,
                  ),
                ),
              ),
            ],
          ),
          Text(
            '$score',
            style: context.kxDisplay(
              m.titleScreenFontSize,
              tabular: true,
              color: rank == 1 ? c.accentDanger : c.onBackground,
            ),
          ),
          SizedBox(height: m.spaceXs),
          Kerbe(
            variant: KerbeVariant.card,
            fillColor: pillarColor,
            child: Dither(
              child: SizedBox(
                height: (fullHeight * factor).roundToDouble(),
                width: double.infinity,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: EdgeInsets.only(top: m.spaceSm),
                    child: Text(
                      '$rank',
                      style: context.kxDisplay(
                        m.titleScreenFontSize,
                        color: pillarInk,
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

int _playerIndex(String slot) => int.parse(slot.substring(1));

Widget _resultLine(
  BuildContext context,
  int slotIndex,
  String label,
  String value,
) {
  final c = context.kxColors;
  final m = context.kxMetrics;
  return Container(
    constraints: BoxConstraints(minHeight: m.target),
    padding: EdgeInsets.symmetric(horizontal: m.spaceMd),
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: c.border, width: 1)),
    ),
    child: Row(
      children: [
        PlayerEmblem(slotIndex, size: 16),
        SizedBox(width: m.spaceSm),
        Expanded(
          child: Text(label, style: context.kxDisplay(m.headingCardFontSize)),
        ),
        SizedBox(width: m.spaceSm),
        Text(
          value,
          style: context.kxDisplay(
            m.headingCardFontSize,
            tabular: true,
            color: c.accentDanger,
          ),
        ),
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
      final m = context.kxMetrics;
      final visible = evening ?? session.evening;
      final past = session.history
          .where((entry) => !identical(entry, visible))
          .toList();
      return TableSurface(
        child: Column(
          children: [
            ScreenHeader(visible == null ? 'Verlauf' : 'Spieleabend'),
            SizedBox(height: m.spaceMd),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(vertical: m.spaceXs),
                children: [
                  if (visible != null) ...[
                    Text(
                      '${_date(visible.date)} · ${visible.completedGames} von ${visible.gameCount} Spielen beendet',
                      style: context.kxSectionLabel,
                    ),
                    SizedBox(height: m.spaceSm),
                    _EveningTable(visible),
                    SizedBox(height: m.spaceXl),
                  ],
                  if (!detail)
                    Section(
                      'FRÜHERE ABENDE',
                      Kerbe(
                        variant: KerbeVariant.card,
                        child: past.isEmpty
                            ? Padding(
                                padding: EdgeInsets.all(m.spaceMd),
                                child: Text(
                                  'Hier erscheinen deine abgeschlossenen Spieleabende.',
                                  style: TextStyle(color: context.kxColors.ink),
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
    final c = context.kxColors;
    final m = context.kxMetrics;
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
        padding: EdgeInsets.symmetric(
          horizontal: m.spaceMd,
          vertical: m.spaceSm,
        ),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: c.border, width: 1)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _date(entry.date),
                    style: context.kxDisplay(m.headingCardFontSize),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      for (var i = 0; i < entry.players.length; i++)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(right: 3),
                          decoration: BoxDecoration(
                            color: c.playerColor(i),
                            border: Border.all(color: c.border, width: 1),
                          ),
                        ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          entry.gameCount == 1
                              ? '1 Spiel'
                              : '${entry.gameCount} Spiele',
                          style: context.kxCardLabel,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(width: m.spaceSm),
            Flexible(
              child: Text(
                '$result · ${scores.values.first}',
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: c.accentDanger,
                ),
              ),
            ),
            SizedBox(width: m.spaceXs),
            PixelIcon(PixelGlyph.chevronRight, size: 14, color: c.muted),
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
    final c = context.kxColors;
    final m = context.kxMetrics;
    final games = evening.games;
    final standings = evening.standings;
    final slots = standings.isEmpty
        ? List.generate(evening.players.length, Evening.slot)
        : standings.keys.toList();
    final maxTotal = standings.isEmpty ? 0 : standings.values.reduce(math.max);

    return Kerbe(
      variant: KerbeVariant.card,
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
                          padding: EdgeInsets.all(m.spaceSm),
                          child: Text('SPIEL', style: context.kxCardLabel),
                        ),
                      ),
                      for (var index = 0; index < evening.gameCount; index++)
                        _value(context, '${index + 1}.', header: true),
                      _value(context, 'Σ', total: true, header: true),
                    ],
                  ),
                ),
                for (final slot in slots)
                  Builder(
                    builder: (context) {
                      final total = standings[slot] ?? 0;
                      final isLeader = maxTotal > 0 && total == maxTotal;
                      final ratio = maxTotal > 0
                          ? (total / maxTotal).clamp(0.0, 1.0)
                          : 0.0;
                      return Container(
                        constraints: BoxConstraints(minHeight: m.target),
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(color: c.border, width: 1),
                          ),
                        ),
                        child: Stack(
                          children: [
                            if (ratio > 0)
                              Positioned.fill(
                                child: FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: ratio,
                                  child: ColoredBox(
                                    color: isLeader
                                        ? c.held.withValues(alpha: 0.14)
                                        : c.activeFill.withValues(alpha: 0.35),
                                  ),
                                ),
                              ),
                            Row(
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.all(m.spaceSm),
                                    child: Row(
                                      children: [
                                        PlayerEmblem(
                                          _playerIndex(slot),
                                          size: 16,
                                        ),
                                        SizedBox(width: m.spaceSm),
                                        Expanded(
                                          child: Text(
                                            evening
                                                .players[_playerIndex(slot)]
                                                .name,
                                            style: context.kxDisplay(
                                              m.scoreCellFontSize,
                                            ),
                                          ),
                                        ),
                                        if (isLeader)
                                          PixelIcon(
                                            PixelGlyph.crown,
                                            size: 14,
                                            color: c.held,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                for (
                                  var index = 0;
                                  index < evening.gameCount;
                                  index++
                                )
                                  _value(
                                    context,
                                    index < games.length &&
                                            games[index].isComplete
                                        ? '${games[index].sheets[slot]!.total}'
                                        : '–',
                                  ),
                                _value(
                                  context,
                                  standings.containsKey(slot) ? '$total' : '–',
                                  total: true,
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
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
    final c = context.kxColors;
    final m = context.kxMetrics;
    return SizedBox(
      width: total ? m.button : m.target,
      child: Text(
        value,
        textAlign: TextAlign.center,
        style: header
            ? context.kxCardLabel
            : context.kxDisplay(
                total ? m.headingCardFontSize : m.scoreCellFontSize,
                tabular: true,
                color: total ? c.accentDanger : c.ink,
              ),
      ),
    );
  }
}
