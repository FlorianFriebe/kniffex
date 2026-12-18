import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kniffex_engine/kniffex_engine.dart';

import 'design.dart';
import 'dice.dart';
import 'navigation.dart';
import 'results.dart';
import 'score_card.dart';
import 'session.dart';

class PlayScreen extends StatefulWidget {
  const PlayScreen(this.session, {super.key});
  final SessionController session;

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> with TickerProviderStateMixin {
  late final _roll =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 800),
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          setState(() => _spinning = const {});
        }
      });
  late final _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 640),
  );
  late final _blockScroll = ScrollController();
  Set<int> _spinning = const {};
  Category? _warning;
  TurnDice? _warningTurn;
  Timer? _noticeTimer;
  String? _notice;
  SessionController get session => widget.session;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_spinning.isNotEmpty && !motionEnabled(context, session)) {
      _roll.stop();
      _spinning = const {};
    }
  }

  @override
  void dispose() {
    _noticeTimer?.cancel();
    _roll.dispose();
    _shake.dispose();
    _blockScroll.dispose();
    super.dispose();
  }

  void _startRoll() {
    final turn = session.evening!.turn;
    _clearNotice();
    if (!session.roll() || !motionEnabled(context, session)) return;
    setState(() {
      _spinning = {
        for (var index = 0; index < TurnDice.count; index++)
          if (!turn.held.contains(index)) index,
      };
    });
    _roll.forward(from: 0);
  }

  void _clearNotice() {
    _noticeTimer?.cancel();
    setState(() {
      _warning = null;
      _warningTurn = null;
      _notice = null;
    });
  }

  void _showNotice(String message, {Category? category}) {
    _noticeTimer?.cancel();
    setState(() {
      _notice = message;
      _warning = category;
      _warningTurn = category == null ? null : session.evening!.turn;
    });
    if (category != null && motionEnabled(context, session)) {
      _shake.forward(from: 0);
    }
    _noticeTimer = Timer(const Duration(milliseconds: 2200), _clearNotice);
  }

  void _pick(Category category) {
    final confirm =
        _warning == category && identical(_warningTurn, session.evening!.turn);
    switch (session.pick(category, confirmStrike: confirm)) {
      case PickResult.saved:
        _clearNotice();
      case PickResult.noDice:
        _showNotice(
          session.evening!.diceMode == DiceMode.app
              ? 'Würfle zuerst oder halte das Feld für die Direkteingabe gedrückt.'
              : 'Gib fünf Würfel ein oder halte das Feld für die Direkteingabe gedrückt.',
        );
      case PickResult.mismatch:
        _showNotice(
          '${category.label} passt nicht · nochmal tippen = streichen',
          category: category,
        );
      case PickResult.unavailable:
        _clearNotice();
    }
  }

  Future<void> _direct(Category category) async {
    _clearNotice();
    final reduce = !motionEnabled(context, session);
    final evening = session.evening!;
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Direkteingabe schließen',
      barrierColor: context.design.colors.scrim,
      transitionDuration: reduce
          ? Duration.zero
          : const Duration(milliseconds: 180),
      pageBuilder: (context, _, _) => _DirectEntry(
        category: category,
        participant: evening.players[evening.selected].name,
        gameNumber: evening.gameIndex + 1,
        onSave: (points) => session.enterScore(category, points),
      ),
    );
  }

  void _select(int offset) {
    _clearNotice();
    session.selectRelative(offset);
  }

  void _undo() {
    _clearNotice();
    session.undo();
  }

  void _nextGame() {
    _clearNotice();
    session.nextGame();
  }

  void _finish() {
    final finished = session.finish();
    Navigator.pushReplacement(
      context,
      screenRoute(context, session, EveningScreen(session, evening: finished)),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) {
      final evening = session.evening;
      if (evening == null) return const Paper(child: SizedBox.shrink());
      if (evening.game.isComplete) {
        return GameEndScreen(
          session: session,
          evening: evening,
          onUndo: _undo,
          onNext: _nextGame,
          onFinish: _finish,
        );
      }
      final design = context.design;
      final m = design.metrics;
      final locked = _spinning.isNotEmpty;
      return Paper(
        child: Column(
          children: [
            _header(context, evening, locked),
            SizedBox(height: m.inset),
            Expanded(
              child: Scrollbar(
                controller: _blockScroll,
                child: SingleChildScrollView(
                  controller: _blockScroll,
                  padding: EdgeInsets.only(bottom: m.small),
                  child: ScoreCard(
                    evening: evening,
                    onPick: locked ? null : _pick,
                    onDirect: locked ? null : _direct,
                    warning: identical(_warningTurn, evening.turn)
                        ? _warning
                        : null,
                    shake: _shake,
                  ),
                ),
              ),
            ),
            SizedBox(height: m.gap),
            Stack(
              clipBehavior: Clip.none,
              children: [
                DiceBoard(
                  session: session,
                  locked: locked,
                  spinning: _spinning,
                  rollAnimation: _roll,
                  onRoll: _startRoll,
                  onUndo: _undo,
                ),
                if (_notice case final notice?
                    when _warning == null ||
                        identical(_warningTurn, evening.turn))
                  Positioned(
                    top: 0,
                    left: m.gap,
                    right: m.gap,
                    child: FractionalTranslation(
                      translation: const Offset(0, -1),
                      child: IgnorePointer(
                        child: Semantics(
                          liveRegion: true,
                          child: Kerbe(
                            child: Padding(
                              padding: EdgeInsets.all(m.inset),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    color: design.colors.red,
                                  ),
                                  SizedBox(width: m.gap),
                                  Expanded(
                                    child: Text(
                                      notice,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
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
                  ),
              ],
            ),
          ],
        ),
      );
    },
  );

  Widget _header(BuildContext context, Evening evening, bool locked) {
    final design = context.design;
    final m = design.metrics;
    final name = evening.players[evening.selected].name;
    return Row(
      children: [
        IconPlate(Icons.menu, 'Menü', () => Navigator.pop(context)),
        SizedBox(width: m.small),
        Expanded(
          child: Kerbe(
            child: Row(
              children: [
                SizedBox(width: m.gap),
                PlayerMarker(evening.selected),
                SizedBox(width: m.small),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: design.display(m.name),
                      ),
                      Text(
                        'Spiel ${evening.gameIndex + 1}/${evening.gameCount}',
                        maxLines: 1,
                        style: design.label,
                      ),
                    ],
                  ),
                ),
                _arrow(
                  context,
                  Icons.chevron_left,
                  'Vorheriger Spieler',
                  locked ? null : () => _select(-1),
                ),
                _arrow(
                  context,
                  Icons.chevron_right,
                  'Nächster Spieler',
                  locked ? null : () => _select(1),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: m.small),
        IconPlate(
          Icons.table_chart_outlined,
          'Alle Spieler vergleichen',
          locked
              ? null
              : () => openScreen(context, session, ComparisonScreen(evening)),
        ),
      ],
    );
  }

  Widget _arrow(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback? onTap,
  ) => Pressable(
    label: label,
    onTap: onTap,
    child: SizedBox.square(
      dimension: context.design.metrics.target,
      child: Icon(icon),
    ),
  );
}

class _DirectEntry extends StatefulWidget {
  const _DirectEntry({
    required this.category,
    required this.participant,
    required this.gameNumber,
    required this.onSave,
  });
  final Category category;
  final String participant;
  final int gameNumber;
  final bool Function(int points) onSave;

  @override
  State<_DirectEntry> createState() => _DirectEntryState();
}

class _DirectEntryState extends State<_DirectEntry> {
  String _value = '';
  String? _error;

  void _add(int digit) {
    setState(() {
      final candidate = int.parse('$_value$digit');
      if (candidate > widget.category.maxScore) {
        _error = 'Maximal ${widget.category.maxScore} Punkte.';
      } else {
        _value = '$candidate';
        _error = null;
      }
    });
  }

  void _save(int points) {
    if (widget.onSave(points)) {
      Navigator.pop(context);
    } else {
      setState(
        () =>
            _error = 'Diese Punktzahl passt nicht zu ${widget.category.label}.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final m = design.metrics;
    final c = design.colors;
    return SafeArea(
      minimum: EdgeInsets.all(m.margin),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          type: MaterialType.transparency,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: m.target * 11),
            child: SingleChildScrollView(
              child: Kerbe(
                tone: KerbeTone.dark,
                child: Padding(
                  padding: EdgeInsets.all(m.inset),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'DIREKT EINTRAGEN',
                                  style: design.label.copyWith(
                                    color: c.inverse,
                                  ),
                                ),
                                Text(
                                  widget.category.label,
                                  style: design.display(
                                    m.large,
                                    color: c.inverse,
                                  ),
                                ),
                                Text(
                                  '${widget.participant} · Spiel ${widget.gameNumber}',
                                  style: TextStyle(color: c.inverse),
                                ),
                              ],
                            ),
                          ),
                          IconPlate(
                            Icons.close,
                            'Schließen',
                            () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      SizedBox(height: m.gap),
                      ColoredBox(
                        color: c.card,
                        child: Padding(
                          padding: EdgeInsets.all(m.gap),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '0–${widget.category.maxScore} Punkte',
                                  style: design.label,
                                ),
                              ),
                              Semantics(
                                liveRegion: true,
                                label: 'Punkte',
                                child: Text(
                                  _value.isEmpty ? '–' : _value,
                                  style: design.display(m.heading),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_error case final message?)
                        Semantics(
                          liveRegion: true,
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: m.small),
                            child: Text(
                              message,
                              style: TextStyle(color: c.yellow),
                            ),
                          ),
                        ),
                      SizedBox(height: m.gap),
                      for (final digits in const [
                        [1, 2, 3],
                        [4, 5, 6],
                        [7, 8, 9],
                        [-1, 0, -2],
                      ])
                        Row(
                          children: [
                            for (final digit in digits)
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.all(m.pixel),
                                  child: switch (digit) {
                                    -1 => IconPlate(
                                      Icons.backspace_outlined,
                                      'Ziffer löschen',
                                      _value.isEmpty
                                          ? null
                                          : () {
                                              setState(() {
                                                _value = _value.substring(
                                                  0,
                                                  _value.length - 1,
                                                );
                                                _error = null;
                                              });
                                            },
                                    ),
                                    -2 => PlateButton(
                                      onTap: () => _save(0),
                                      child: const Text('Streichen'),
                                    ),
                                    _ => PlateButton(
                                      onTap: () => _add(digit),
                                      child: Text(
                                        '$digit',
                                        style: design.display(m.name),
                                      ),
                                    ),
                                  },
                                ),
                              ),
                          ],
                        ),
                      SizedBox(height: m.small),
                      PlateButton(
                        tone: KerbeTone.accent,
                        onTap: _value.isEmpty
                            ? null
                            : () => _save(int.parse(_value)),
                        child: Text(
                          'OK',
                          style: design.display(m.name, color: c.yellowInk),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
