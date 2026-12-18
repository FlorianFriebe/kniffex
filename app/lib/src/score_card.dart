import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:kniffex_engine/kniffex_engine.dart';

import 'design.dart';
import 'dice.dart';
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
}

class _ScoreRow {
  const _ScoreRow.field(Category field)
    : category = field,
      _label = '',
      _hint = '',
      sum = null;
  const _ScoreRow.total(this._label, this._hint, this.sum) : category = null;

  final String _label, _hint;
  final Category? category;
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
    'Bonus ab ${PlayerSheet.upperBonusThreshold}',
    '+${PlayerSheet.upperBonusPoints}',
    (sheet) => sheet.upperBonus == 0 ? null : sheet.upperBonus,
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
    this.onPick,
    this.onDirect,
    this.warning,
    this.shake,
  });

  final Evening evening;
  final bool compare;
  final ValueChanged<Category>? onPick, onDirect;
  final Category? warning;
  final Animation<double>? shake;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final m = design.metrics;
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

    return Kerbe(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final labelWidth = math.min(m.button * 2, width * .32);
          final hintWidth = compare ? 0.0 : m.large;
          final cellWidth = compare
              ? math.max(m.button + m.small, (width - labelWidth) / columns)
              : (width - labelWidth - hintWidth - m.target) / (columns - 1);
          double columnWidth(int index) =>
              !compare && index == active ? m.target : cellWidth;
          final contentWidth = compare
              ? labelWidth + columns * cellWidth
              : width;
          final block = SizedBox(
            width: contentWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Dither(
                  child: Row(
                    children: [
                      SizedBox(
                        width: labelWidth + hintWidth,
                        child: Padding(
                          padding: EdgeInsets.only(left: m.gap),
                          child: Text(
                            compare ? 'FELD' : 'SPIEL',
                            style: design.label,
                          ),
                        ),
                      ),
                      for (var index = 0; index < columns; index++)
                        Container(
                          width: columnWidth(index),
                          constraints: BoxConstraints(
                            minHeight: compare ? m.target : m.scoreRow,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: index == active ? design.colors.navy : null,
                            border: Border(
                              left: BorderSide(
                                color: design.colors.ink,
                                width: m.pixel,
                              ),
                            ),
                          ),
                          padding: EdgeInsets.all(m.small),
                          child: Text(
                            headings[index],
                            textAlign: TextAlign.center,
                            maxLines: compare ? 2 : 1,
                            overflow: TextOverflow.ellipsis,
                            style: design.display(
                              m.score,
                              color: index == active
                                  ? design.colors.inverse
                                  : !compare && index >= evening.gameCount
                                  ? design.colors.faded
                                  : null,
                            ),
                          ),
                        ),
                    ],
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
                  ),
              ],
            ),
          );
          if (contentWidth > width + m.pixel) {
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
  ) {
    final design = context.design;
    final m = design.metrics;
    final colors = design.colors;
    final field = row.category;
    final height = field != null && !compare
        ? m.target
        : row.isEnd
        ? m.large
        : m.scoreRow;
    final line = Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: colors.ink,
            width: row.isEnd || field == Category.threeOfAKind
                ? m.border
                : m.pixel,
          ),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: labelWidth,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: m.small),
              child: Row(
                children: [
                  if (field?.face case final face? when !compare) ...[
                    DieFace(face, size: m.inset, compact: true),
                    SizedBox(width: m.small),
                  ],
                  Expanded(
                    child: Text(
                      row.label,
                      style: TextStyle(
                        fontSize: m.label,
                        fontWeight: field == null
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!compare)
            _cell(
              context,
              width: hintWidth,
              height: height,
              child: Text(row.hint, style: design.label),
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
            ),
        ],
      ),
    );
    return field == null ? Dither(child: line) : line;
  }

  Widget _score(
    BuildContext context,
    _ScoreRow row,
    PlayerSheet? sheet,
    int column, {
    required bool active,
    required double width,
    required double height,
  }) {
    final design = context.design;
    final colors = design.colors;
    final m = design.metrics;
    final category = row.category;
    final value = row.value(sheet);
    final struck = value == 0 && category != null;
    final open = !compare && active && category != null && value == null;
    final warn = open && category == warning;
    final label = compare
        ? evening.players[column].name
        : 'Spiel ${column + 1}';
    final valueLabel = value == null
        ? 'leer'
        : struck
        ? 'gestrichen'
        : '$value Punkte';
    Widget number = Text(
      value?.toString() ?? '',
      style: design
          .display(
            row.isEnd ? m.name : m.score,
            color: row.isEnd
                ? colors.red
                : struck
                ? colors.faded
                : null,
          )
          .copyWith(decoration: struck ? TextDecoration.lineThrough : null),
    );
    if (warn) {
      number = AnimatedBuilder(
        animation: shake!,
        child: Icon(Icons.close, size: m.section, color: colors.red),
        builder: (context, child) {
          final step = (shake!.value * 12).floor();
          return Transform.translate(
            offset: Offset(
              shake!.isAnimating ? math.sin(step * math.pi / 2) * m.small : 0,
              0,
            ),
            child: child,
          );
        },
      );
    }
    Widget cell = _cell(
      context,
      width: width,
      height: height,
      color: warn
          ? colors.warning
          : active
          ? colors.fill
          : !compare && column >= evening.gameCount
          ? colors.light
          : null,
      child: FittedBox(fit: BoxFit.scaleDown, child: number),
    );
    if (open) {
      cell = Pressable(
        key: ValueKey('field-${category.name}'),
        label: '${row.label}, $label, $valueLabel',
        onTap: onPick == null ? null : () => onPick!(category),
        onLongPress: onDirect == null ? null : () => onDirect!(category),
        child: cell,
      );
    } else if (sheet != null) {
      cell = Semantics(
        label: '${row.label}, $label, $valueLabel',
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
  }) {
    final design = context.design;
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        border: Border(
          left: BorderSide(
            color: design.colors.ink,
            width: design.metrics.pixel,
          ),
        ),
      ),
      child: child,
    );
  }
}

class ComparisonScreen extends StatelessWidget {
  const ComparisonScreen(this.evening, {super.key});
  final Evening evening;

  @override
  Widget build(BuildContext context) => Paper(
    child: Column(
      children: [
        ScreenHeader('Spiel ${evening.gameIndex + 1} · Vergleich'),
        SizedBox(height: context.design.metrics.margin),
        Expanded(
          child: SingleChildScrollView(
            child: ScoreCard(evening: evening, compare: true),
          ),
        ),
      ],
    ),
  );
}
