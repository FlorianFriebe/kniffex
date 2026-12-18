import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:kniffex_engine/kniffex_engine.dart';

import 'design.dart';
import 'dice.dart';
import 'juice.dart';
import 'session.dart';

extension GermanCategory on Category {
  String get label => switch (this) {
    Category.ones => 'Einser',
    Category.twos => 'Zweier',
    Category.threes => 'Dreier',
    Category.fours => 'Vierer',
    Category.fives => 'Fünfer',
    Category.sixes => 'Sechser',
    Category.threeOfAKind => 'Dreierpasch',
    Category.fourOfAKind => 'Viererpasch',
    Category.fullHouse => 'Full House',
    Category.smallStraight => 'Kleine Straße',
    Category.largeStraight => 'Große Straße',
    Category.kniffel => 'Fünferpasch',
    Category.chance => 'Chance',
  };

  String get hint => switch (this) {
    Category(face: final int face) => '×$face',
    Category.threeOfAKind || Category.fourOfAKind || Category.chance => 'Σ',
    _ => '$maxScore',
  };

  /// Feste Punktekategorien für 1-Tap-Direkteingabe (§2 & #8).
  bool get isFixedScore => switch (this) {
    Category.fullHouse ||
    Category.smallStraight ||
    Category.largeStraight ||
    Category.kniffel => true,
    _ => false,
  };
}

class _ScoreRow {
  const _ScoreRow.field(Category field)
    : category = field,
      _label = '',
      _hint = '',
      isBonus = false,
      sum = null;

  const _ScoreRow.total(
    this._label,
    this._hint,
    this.sum, {
    this.isBonus = false,
  }) : category = null;

  final String _label;
  final String _hint;
  final Category? category;
  final bool isBonus;
  final int? Function(PlayerSheet)? sum;

  String get label => category?.label ?? _label;
  String get hint => category?.hint ?? _hint;
  bool get isEnd => _label == 'Endsumme';

  int? value(PlayerSheet? sheet) {
    if (sheet == null) return null;
    if (category case final field?) return sheet.scores[field];
    return sum!(sheet);
  }
}

final _rows = [
  for (final category in Category.values.where(
    (category) => category.face != null,
  ))
    _ScoreRow.field(category),
  _ScoreRow.total('gesamt', '→', (sheet) => sheet.upperSubtotal),
  _ScoreRow.total(
    'Bonus',
    '+${PlayerSheet.upperBonusPoints}',
    (sheet) => sheet.upperBonus == 0 ? null : sheet.upperBonus,
    isBonus: true,
  ),
  _ScoreRow.total(
    'oberer Teil',
    '→',
    (sheet) => sheet.upperSubtotal + sheet.upperBonus,
  ),
  for (final category in Category.values.where(
    (category) => category.face == null,
  ))
    _ScoreRow.field(category),
  _ScoreRow.total(
    'unterer Teil',
    '→',
    (sheet) => sheet.lowerSubtotal + sheet.extraKniffelBonus,
  ),
  _ScoreRow.total(
    'oberer Teil',
    '→',
    (sheet) => sheet.upperSubtotal + sheet.upperBonus,
  ),
  _ScoreRow.total('Endsumme', '→', (sheet) => sheet.total),
];

class ScoreCard extends StatelessWidget {
  const ScoreCard({
    super.key,
    required this.evening,
    this.compare = false,
    this.showPreview = true,
    this.onTogglePreview,
    this.onPick,
    this.onDirect,
    this.warning,
    this.shake,
    this.previewFade,
    this.stampedCategory,
    this.stampedSlot,
    this.stampAnimation,
    this.struckCategory,
    this.struckSlot,
    this.strikeAnimation,
    this.bonusFlash = false,
  });

  final Evening evening;
  final bool compare;
  final bool showPreview;
  final VoidCallback? onTogglePreview;
  final ValueChanged<Category>? onPick;
  final ValueChanged<Category>? onDirect;
  final Category? warning;
  final Animation<double>? shake;
  final Animation<double>? previewFade;
  final Category? stampedCategory;
  final String? stampedSlot;
  final Animation<double>? stampAnimation;
  final Category? struckCategory;
  final String? struckSlot;
  final Animation<double>? strikeAnimation;
  final bool bonusFlash;

  @override
  Widget build(BuildContext context) {
    final c = context.kxColors;
    final m = context.kxMetrics;
    final columns = compare ? evening.players.length : 6;
    final active = compare ? evening.selected : evening.gameIndex;
    final games = evening.games;
    final sheets = compare
        ? evening.game.sheets.values.toList()
        : List.generate(
            columns,
            (i) =>
                i < games.length ? games[i].sheets[evening.currentSlot] : null,
          );
    final headings = compare
        ? evening.players.map((player) => player.name).toList()
        : List.generate(columns, (index) => '${index + 1}.');

    final Map<Category, int> previews =
        (!compare && showPreview && evening.turn.isReady)
        ? previewAll(evening.sheet, evening.turn.faces)
        : const {};

    // Für Vergleich: führender Spieler (höchste Endsumme > 0)
    int? leaderScore;
    if (compare) {
      for (final sheet in sheets) {
        if (sheet != null && sheet.total > 0) {
          leaderScore = leaderScore == null
              ? sheet.total
              : math.max(leaderScore, sheet.total);
        }
      }
    }

    return Kerbe(
      variant: KerbeVariant.card,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final labelWidth = compare
              ? math.max(96.0, math.min(126.0, width * 0.34))
              : math.max(
                  m.largeNumbers ? 116.0 : 108.0,
                  math.min(144.0, width * 0.37),
                );
          final hintWidth = compare ? 0.0 : 28.0;
          final activeColWidth = compare
              ? math.max(58.0, (width - labelWidth) / columns)
              : math.max(
                  m.largeNumbers ? 44.0 : 38.0,
                  (width - labelWidth - hintWidth) / columns + 6.0,
                );
          final cellWidth = compare
              ? activeColWidth
              : (width - labelWidth - hintWidth - activeColWidth) /
                    (columns - 1);
          double columnWidth(int index) =>
              !compare && index == active ? activeColWidth : cellWidth;
          final contentWidth = compare
              ? labelWidth + columns * cellWidth
              : width;

          final block = SizedBox(
            width: contentWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Dither(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: c.border, width: 2),
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: labelWidth + hintWidth,
                          height: compare ? 46 : m.blockRowHeight,
                          child: compare
                              ? Align(
                                  alignment: Alignment.centerLeft,
                                  child: Padding(
                                    padding: EdgeInsets.only(left: m.spaceSm),
                                    child: Text(
                                      'FELD',
                                      style: context.kxCardLabel,
                                    ),
                                  ),
                                )
                              : Pressable(
                                  key: const ValueKey('preview-toggle'),
                                  label: showPreview
                                      ? 'Punkte-Vorschau ausblenden'
                                      : 'Punkte-Vorschau einblenden',
                                  toggled: showPreview,
                                  onTap: onTogglePreview,
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: m.spaceSm,
                                    ),
                                    child: Row(
                                      children: [
                                        Text(
                                          'SPIEL',
                                          style: context.kxCardLabel,
                                        ),
                                        if (onTogglePreview != null) ...[
                                          const SizedBox(width: 5),
                                          Container(
                                            width: 5,
                                            height: 5,
                                            color: showPreview
                                                ? c.accentSuccess
                                                : c.struck,
                                          ),
                                          const SizedBox(width: 3),
                                          Flexible(
                                            child: Text(
                                              showPreview ? 'Vorschau' : 'Pur',
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.w700,
                                                color: showPreview
                                                    ? c.inkSecondary
                                                    : c.muted,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                        ),
                        for (var index = 0; index < columns; index++)
                          Container(
                            width: columnWidth(index),
                            height: compare ? 46 : m.blockRowHeight,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: index == active ? c.accentPrimary : null,
                              border: Border(
                                left: BorderSide(color: c.border, width: 1),
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: compare
                                ? Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          PlayerEmblem(index, size: 14),
                                          if (leaderScore != null &&
                                              sheets[index]?.total ==
                                                  leaderScore) ...[
                                            const SizedBox(width: 3),
                                            PixelIcon(
                                              PixelGlyph.crown,
                                              size: 12,
                                              color: index == active
                                                  ? c.onAccentPrimary
                                                  : c.held,
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        headings[index],
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.kxDisplay(
                                          15,
                                          color: index == active
                                              ? c.onAccentPrimary
                                              : c.ink,
                                        ),
                                      ),
                                    ],
                                  )
                                : Text(
                                    headings[index],
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    style: context.kxDisplay(
                                      17,
                                      tabular: true,
                                      color: index == active
                                          ? c.onAccentPrimary
                                          : index >= evening.gameCount
                                          ? c.struck
                                          : c.ink,
                                    ),
                                  ),
                          ),
                      ],
                    ),
                  ),
                ),
                for (final row in _rows)
                  _buildRow(
                    context,
                    row,
                    sheets,
                    active,
                    labelWidth,
                    hintWidth,
                    columnWidth,
                    previews,
                  ),
                if (compare && leaderScore != null)
                  _buildDiffRow(
                    context,
                    sheets,
                    leaderScore,
                    labelWidth,
                    columnWidth,
                  ),
              ],
            ),
          );

          if (contentWidth > width + 1) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: block,
            );
          }
          return block;
        },
      ),
    );
  }

  Widget _buildRow(
    BuildContext context,
    _ScoreRow row,
    List<PlayerSheet?> sheets,
    int active,
    double labelWidth,
    double hintWidth,
    double Function(int) columnWidth,
    Map<Category, int> previews,
  ) {
    final c = context.kxColors;
    final m = context.kxMetrics;
    final field = row.category;
    final height = row.isEnd ? m.blockRowHeight + 4 : m.blockRowHeight;
    final activeSheet = active < sheets.length ? sheets[active] : null;

    // Bestwert in der Zeile für Vergleichs-Screen (Gold-Ecken-Pixel)
    int? rowBest;
    if (compare && field != null) {
      for (final sheet in sheets) {
        final v = row.value(sheet);
        if (v != null && v > 0) {
          rowBest = rowBest == null ? v : math.max(rowBest, v);
        }
      }
    }

    final isLowerStart = field == Category.threeOfAKind;
    final rowBg = (row.isBonus && bonusFlash) ? c.successFill : null;

    final line = Container(
      decoration: BoxDecoration(
        color: rowBg,
        border: Border(
          top: isLowerStart
              ? BorderSide(color: c.border, width: 3)
              : row.isEnd
              ? BorderSide(color: c.border, width: 2)
              : BorderSide.none,
          bottom: row.isEnd
              ? BorderSide.none
              : BorderSide(color: c.border, width: 1),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: labelWidth,
            height: height,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                children: [
                  if (field?.face case final face? when !compare) ...[
                    DieFace(face, size: 15, compact: true),
                    const SizedBox(width: 5),
                  ],
                  Expanded(
                    child: Text(
                      row.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: m.cellLabelFontSize,
                        fontWeight: field == null
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: c.ink,
                        height: 1.1,
                      ),
                    ),
                  ),
                  if (row.isBonus && !compare && activeSheet != null)
                    _BonusProgressMeter(sheet: activeSheet),
                ],
              ),
            ),
          ),
          if (!compare)
            _cell(
              context,
              width: hintWidth,
              height: height,
              child: Text(
                row.hint,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: c.inkSecondary,
                ),
              ),
            ),
          for (var index = 0; index < sheets.length; index++)
            _score(
              context,
              row,
              sheets[index],
              index,
              active: index == active,
              width: columnWidth(index),
              height: height,
              previewPoints: (!compare && index == active && field != null)
                  ? previews[field]
                  : null,
              isRowBest:
                  compare &&
                  rowBest != null &&
                  row.value(sheets[index]) == rowBest,
            ),
        ],
      ),
    );

    if (field == null && !(row.isBonus && bonusFlash)) {
      return Dither(child: line);
    }
    return line;
  }

  Widget _buildDiffRow(
    BuildContext context,
    List<PlayerSheet?> sheets,
    int leaderScore,
    double labelWidth,
    double Function(int) columnWidth,
  ) {
    final c = context.kxColors;
    final m = context.kxMetrics;
    return Dither(
      child: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: c.border, width: 1)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: labelWidth,
              height: m.blockRowHeight,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Abstand', style: context.kxCardLabel),
                ),
              ),
            ),
            for (var index = 0; index < sheets.length; index++)
              _cell(
                context,
                width: columnWidth(index),
                height: m.blockRowHeight,
                child: Builder(
                  builder: (context) {
                    final total = sheets[index]?.total ?? 0;
                    final diff = total - leaderScore;
                    final isLeader = diff == 0;
                    return Text(
                      isLeader ? 'Führt' : '−${diff.abs()}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isLeader ? c.accentSuccess : c.muted,
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _score(
    BuildContext context,
    _ScoreRow row,
    PlayerSheet? sheet,
    int column, {
    required bool active,
    required double width,
    required double height,
    required int? previewPoints,
    required bool isRowBest,
  }) {
    final c = context.kxColors;
    final m = context.kxMetrics;
    final motion = context.kxMotion;
    final category = row.category;
    final value = row.value(sheet);
    final struck = value == 0 && category != null;
    final open = !compare && active && category != null && value == null;
    final warn = open && category == warning;
    final hasPreview =
        open && !warn && previewPoints != null && previewPoints > 0;
    final isStrongPreview = hasPreview && previewPoints >= 25;

    final isStamped =
        !compare &&
        active &&
        category != null &&
        stampedCategory == category &&
        stampedSlot == evening.currentSlot &&
        stampAnimation != null;

    final isFreshStrike =
        !compare &&
        active &&
        struck &&
        struckCategory == category &&
        struckSlot == evening.currentSlot &&
        strikeAnimation != null;

    final colLabel = compare
        ? evening.players[column].name
        : 'Spiel ${column + 1}';
    final valueLabel = value == null
        ? (hasPreview ? 'Vorschau $previewPoints Punkte' : 'leer')
        : struck
        ? 'gestrichen'
        : '$value Punkte';

    Widget content;
    if (warn) {
      content = AnimatedBuilder(
        animation: shake!,
        child: PixelIcon(PixelGlyph.close, size: 16, color: c.accentDanger),
        builder: (context, child) {
          if (!motion.allowMotion || !shake!.isAnimating) return child!;
          final step = (shake!.value * 8).floor();
          final dx = step.isEven ? -4.0 : 4.0;
          return Transform.translate(offset: Offset(dx, 0), child: child);
        },
      );
    } else if (hasPreview) {
      final previewText = Text(
        '$previewPoints',
        key: ValueKey('preview-${category.name}'),
        style: context.kxDisplay(
          m.scoreCellFontSize - 3,
          tabular: true,
          color: isStrongPreview ? c.inkSecondary : c.muted,
        ),
      );
      content = Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: previewFade != null && motion.allowMotion
                ? AnimatedBuilder(
                    animation: previewFade!,
                    builder: (context, child) {
                      final step = (previewFade!.value * 3).ceil() / 3.0;
                      return Opacity(
                        opacity: step.clamp(0.0, 1.0),
                        child: child,
                      );
                    },
                    child: previewText,
                  )
                : previewText,
          ),
          Positioned(
            top: 3,
            right: 3,
            child: Container(
              width: isStrongPreview ? 3 : 2,
              height: isStrongPreview ? 3 : 2,
              color: isStrongPreview ? c.inkSecondary : c.muted,
            ),
          ),
        ],
      );
    } else {
      final Color textColor = row.isEnd
          ? c.accentDanger
          : (row.isBonus && value != null && value > 0)
          ? c.accentSuccess
          : struck
          ? c.struck
          : c.ink;

      Widget numWidget = Text(
        value?.toString() ?? '',
        style: context
            .kxDisplay(
              row.isEnd ? m.scoreTotalFontSize : m.scoreCellFontSize,
              tabular: true,
              color: textColor,
            )
            .copyWith(
              decoration: struck ? TextDecoration.lineThrough : null,
              decorationColor: struck ? c.struck : null,
            ),
      );

      if (isStamped && motion.allowJuice) {
        numWidget = AnimatedBuilder(
          animation: stampAnimation!,
          child: numWidget,
          builder: (context, child) {
            final t = stampAnimation!.value;
            if (!stampAnimation!.isAnimating || !motion.allowMotion) {
              return child!;
            }
            final step = (t * 4).floor();
            final scale = switch (step) {
              0 => 1.25,
              1 => 1.12,
              2 => 0.94,
              _ => 1.0,
            };
            return Transform.scale(scale: scale, child: child);
          },
        );
      }

      content = Stack(
        fit: StackFit.expand,
        children: [
          if (struck)
            isFreshStrike && motion.allowMotion
                ? AnimatedBuilder(
                    animation: strikeAnimation!,
                    builder: (context, _) => CustomPaint(
                      painter: StrikeDiagonalPainter(
                        color: c.struck,
                        progress: strikeAnimation!.value,
                      ),
                    ),
                  )
                : CustomPaint(painter: StrikeDiagonalPainter(color: c.struck)),
          Center(
            child: FittedBox(fit: BoxFit.scaleDown, child: numWidget),
          ),
          if (isRowBest)
            Positioned(
              top: 2,
              right: 2,
              child: Container(width: 3, height: 3, color: c.held),
            ),
        ],
      );
    }

    Color? cellColor;
    if (warn) {
      cellColor = c.dangerFill;
    } else if (active && category != null) {
      cellColor = c.activeFill;
    } else if (!compare && column >= evening.gameCount) {
      cellColor = c.surfaceAlt;
    }

    Widget cell = isStamped && stampAnimation != null
        ? AnimatedBuilder(
            animation: stampAnimation!,
            builder: (context, child) {
              final flash =
                  stampAnimation!.isAnimating && stampAnimation!.value < 0.25;
              return _cell(
                context,
                width: width,
                height: height,
                color: flash ? c.held : cellColor,
                warnBorder: warn,
                child: child!,
              );
            },
            child: content,
          )
        : _cell(
            context,
            width: width,
            height: height,
            color: cellColor,
            warnBorder: warn,
            child: content,
          );

    if (open) {
      cell = Pressable(
        key: ValueKey('field-${category.name}'),
        label: '${row.label}, $colLabel, $valueLabel',
        onTap: onPick == null ? null : () => onPick!(category),
        onLongPress: onDirect == null ? null : () => onDirect!(category),
        child: cell,
      );
    } else if (sheet != null) {
      cell = Semantics(
        label: '${row.label}, $colLabel, $valueLabel',
        excludeSemantics: true,
        child: cell,
      );
    }
    return cell;
  }

  Widget _cell(
    BuildContext context, {
    required double width,
    required double height,
    required Widget child,
    Color? color,
    bool warnBorder = false,
  }) {
    final c = context.kxColors;
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        border: warnBorder
            ? Border.all(color: c.accentDanger, width: 2)
            : Border(left: BorderSide(color: c.border, width: 1)),
      ),
      child: child,
    );
  }
}

/// Bonus-63-Fortschrittsbalken + Zähler (`21/63` bzw. `✓`) direkt in der Bonus-Zeile.
class _BonusProgressMeter extends StatelessWidget {
  const _BonusProgressMeter({required this.sheet});

  final PlayerSheet sheet;

  @override
  Widget build(BuildContext context) {
    final c = context.kxColors;
    final up = sheet.upperSubtotal;
    final reached = sheet.upperBonus > 0;
    final ratio = (up / PlayerSheet.upperBonusThreshold).clamp(0.0, 1.0);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 18,
          height: 6,
          decoration: BoxDecoration(
            color: c.surface,
            border: Border.all(color: c.border, width: 1),
          ),
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: ratio,
            child: ColoredBox(
              color: reached ? c.accentSuccess : c.inkSecondary,
              child: const SizedBox.expand(),
            ),
          ),
        ),
        const SizedBox(width: 2),
        Text(
          reached ? '✓' : '$up/${PlayerSheet.upperBonusThreshold}',
          key: const ValueKey('bonus-progress'),
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: reached ? c.accentSuccess : c.muted,
            height: 1.0,
          ),
        ),
      ],
    );
  }
}

class ComparisonScreen extends StatelessWidget {
  const ComparisonScreen(this.evening, {super.key});
  final Evening evening;

  @override
  Widget build(BuildContext context) => TableSurface(
    child: Column(
      children: [
        ScreenHeader('Spiel ${evening.gameIndex + 1} · Vergleich'),
        SizedBox(height: context.kxMetrics.spaceLg),
        Expanded(
          child: SingleChildScrollView(
            child: ScoreCard(evening: evening, compare: true),
          ),
        ),
      ],
    ),
  );
}
