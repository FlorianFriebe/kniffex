import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kniffex_engine/kniffex_engine.dart';

import 'design.dart';
import 'dice.dart';
import 'juice.dart';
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
  late final AnimationController _roll;
  late final AnimationController _dust;
  late final AnimationController _previewFade;
  late final AnimationController _shake;
  late final AnimationController _stamp;
  late final AnimationController _strikeDiag;
  late final AnimationController _popup;
  late final AnimationController _bonusSparks;
  late final AnimationController _confetti;
  late final AnimationController _jolt;
  late final ScrollController _blockScroll;

  @override
  void initState() {
    super.initState();
    _roll =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 650),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            final landed = _spinning;
            setState(() {
              _spinning = const {};
              _lastLanded = landed;
            });
            if (!mounted) return;
            final motion = context.kxMotion;
            session.hapticSelection();
            if (motion.allowParticles) {
              _dust.forward(from: 0);
            }
            if (motion.allowMotion) {
              _previewFade.forward(from: 0);
            }
          }
        });
    _dust = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _previewFade = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
      value: 1.0,
    );
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _stamp = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _strikeDiag = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _popup = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _bonusSparks = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );
    _confetti = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _jolt = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _blockScroll = ScrollController();
  }

  Set<int> _spinning = const {};
  Set<int> _lastLanded = const {};
  Category? _warning;
  TurnDice? _warningTurn;
  Timer? _noticeTimer;
  Timer? _hitPauseTimer;
  Timer? _bonusFlashTimer;
  String? _notice;

  Category? _stampedCategory;
  String? _stampedSlot;
  Category? _struckCategory;
  String? _struckSlot;
  String? _popupText;
  bool _popupIsBonus = false;
  bool _bonusFlash = false;
  int _confettiSeed = 17;

  SessionController get session => widget.session;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!context.kxMotion.allowMotion && _spinning.isNotEmpty) {
      _roll.stop();
      _spinning = const {};
    }
  }

  @override
  void dispose() {
    _noticeTimer?.cancel();
    _hitPauseTimer?.cancel();
    _bonusFlashTimer?.cancel();
    _roll.dispose();
    _dust.dispose();
    _previewFade.dispose();
    _shake.dispose();
    _stamp.dispose();
    _strikeDiag.dispose();
    _popup.dispose();
    _bonusSparks.dispose();
    _confetti.dispose();
    _jolt.dispose();
    _blockScroll.dispose();
    super.dispose();
  }

  void _startRoll() {
    final turn = session.evening!.turn;
    _clearNotice();
    if (!turn.canRoll) {
      _showNotice(
        turn.held.length >= TurnDice.count
            ? 'Alle Würfel gehalten · einen lösen oder Feld wählen'
            : 'Keine Würfe mehr · Feld wählen',
      );
      return;
    }
    if (!session.roll()) return;
    final motion = context.kxMotion;
    if (!motion.allowMotion) {
      _previewFade.value = 1.0;
      return;
    }
    setState(() {
      _spinning = {
        for (var index = 0; index < TurnDice.count; index++)
          if (!turn.held.contains(index)) index,
      };
      _lastLanded = const {};
    });
    _previewFade.value = 0.0;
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
    if (category != null && context.kxMotion.allowMotion) {
      _shake.forward(from: 0);
    }
    _noticeTimer = Timer(const Duration(milliseconds: 2200), _clearNotice);
  }

  void _triggerScoreJuice(ScoreFeedback? fb) {
    if (fb == null) return;
    final motion = context.kxMotion;

    setState(() {
      if (fb.struck) {
        _struckCategory = fb.category;
        _struckSlot = fb.slotId;
        _stampedCategory = null;
      } else {
        _stampedCategory = fb.category;
        _stampedSlot = fb.slotId;
        _struckCategory = null;
      }

      if (fb.reachedUpperBonus) {
        _bonusFlash = true;
      }

      if (motion.allowJuice) {
        if (fb.isFiveOfAKind) {
          _popupText = '+50 FÜNFERPASCH!';
          _popupIsBonus = false;
          _confettiSeed++;
        } else if (fb.reachedUpperBonus) {
          _popupText = '+35 BONUS!';
          _popupIsBonus = true;
        } else if (!fb.struck && fb.points >= 25) {
          _popupText = '+${fb.points}';
          _popupIsBonus = false;
        } else {
          _popupText = null;
        }
      } else {
        _popupText = null;
      }
    });

    if (fb.reachedUpperBonus) {
      _bonusFlashTimer?.cancel();
      _bonusFlashTimer = Timer(const Duration(milliseconds: 750), () {
        if (mounted) setState(() => _bonusFlash = false);
      });
    }

    if (!motion.allowMotion) return;

    if (fb.struck) {
      _strikeDiag.forward(from: 0);
      return;
    }

    if (motion.allowJuice) {
      _stamp.forward(from: 0);
    }

    if (_popupText != null) {
      _popup.forward(from: 0);
    }

    if (fb.reachedUpperBonus && motion.allowParticles) {
      _bonusSparks.forward(from: 0);
    }

    if (fb.isFiveOfAKind) {
      _hitPauseTimer?.cancel();
      final delay = motion.allowScreenShake
          ? const Duration(milliseconds: 50)
          : Duration.zero;
      _hitPauseTimer = Timer(delay, () {
        if (!mounted) return;
        if (motion.allowScreenShake) {
          _jolt.forward(from: 0);
        }
        if (motion.allowParticles) {
          _confetti.forward(from: 0);
        }
      });
    }
  }

  void _pick(Category category) {
    final confirm =
        _warning == category && identical(_warningTurn, session.evening!.turn);
    switch (session.pick(category, confirmStrike: confirm)) {
      case PickResult.saved:
        _clearNotice();
        _triggerScoreJuice(session.lastScoreFeedback);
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
    final allowMotion = context.kxMotion.allowMotion;
    final evening = session.evening!;
    final saved = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Direkteingabe schließen',
      barrierColor: context.kxColors.scrim,
      transitionDuration: allowMotion
          ? const Duration(milliseconds: 160)
          : Duration.zero,
      pageBuilder: (context, _, _) => _DirectEntry(
        category: category,
        participant: evening.players[evening.selected].name,
        gameNumber: evening.gameIndex + 1,
        onSave: (points) => session.enterScore(category, points),
      ),
    );
    if (mounted && saved == true) {
      _triggerScoreJuice(session.lastScoreFeedback);
    }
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
      if (evening == null) return const TableSurface(child: SizedBox.shrink());
      if (evening.game.isComplete) {
        return GameEndScreen(
          session: session,
          evening: evening,
          onUndo: _undo,
          onNext: _nextGame,
          onFinish: _finish,
        );
      }

      final c = context.kxColors;
      final m = context.kxMetrics;
      final motion = context.kxMotion;
      final locked = _spinning.isNotEmpty;

      return TableSurface(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedBuilder(
              animation: _jolt,
              builder: (context, child) {
                double dy = 0;
                if (motion.allowScreenShake && _jolt.isAnimating) {
                  final step = (_jolt.value * 4).floor();
                  dy = switch (step) {
                    0 => -3.0,
                    1 => 2.0,
                    2 => -1.0,
                    _ => 0.0,
                  };
                }
                return Transform.translate(offset: Offset(0, dy), child: child);
              },
              child: Column(
                children: [
                  _header(context, evening, locked),
                  SizedBox(height: m.spaceMd),
                  Expanded(
                    child: Scrollbar(
                      controller: _blockScroll,
                      child: SingleChildScrollView(
                        controller: _blockScroll,
                        padding: EdgeInsets.only(bottom: m.spaceXs),
                        child: ScoreCard(
                          evening: evening,
                          showPreview: session.preferences.showPreview,
                          onTogglePreview: session.toggleShowPreview,
                          onPick: locked ? null : _pick,
                          onDirect: locked ? null : _direct,
                          warning: identical(_warningTurn, evening.turn)
                              ? _warning
                              : null,
                          shake: _shake,
                          previewFade: _previewFade,
                          stampedCategory: _stampedCategory,
                          stampedSlot: _stampedSlot,
                          stampAnimation: _stamp,
                          struckCategory: _struckCategory,
                          struckSlot: _struckSlot,
                          strikeAnimation: _strikeDiag,
                          bonusFlash: _bonusFlash,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: m.spaceSm),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      DiceBoard(
                        session: session,
                        locked: locked,
                        spinning: _spinning,
                        lastLanded: _lastLanded,
                        rollAnimation: _roll,
                        dustAnimation: _dust,
                        onRoll: _startRoll,
                        onUndo: _undo,
                      ),
                      if (_notice case final notice?
                          when _warning == null ||
                              identical(_warningTurn, evening.turn))
                        Positioned(
                          top: -4,
                          left: m.spaceSm,
                          right: m.spaceSm,
                          child: FractionalTranslation(
                            translation: const Offset(0, -1),
                            child: IgnorePointer(
                              child: Semantics(
                                liveRegion: true,
                                child: Kerbe(
                                  variant: KerbeVariant.card,
                                  child: Padding(
                                    padding: EdgeInsets.all(m.spaceMd),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 10,
                                          height: 10,
                                          color: c.accentDanger,
                                        ),
                                        SizedBox(width: m.spaceSm),
                                        Expanded(
                                          child: Text(
                                            notice,
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: c.ink,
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
                      if (_popupText case final popupText?)
                        Positioned(
                          top: -44,
                          left: 0,
                          right: 0,
                          child: AnimatedBuilder(
                            animation: _popup,
                            builder: (context, _) => ScorePopupBanner(
                              text: popupText,
                              progress: _popup.value,
                              isBonus: _popupIsBonus,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (motion.allowParticles) ...[
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _bonusSparks,
                    builder: (context, _) => CustomPaint(
                      painter: BonusSparksPainter(
                        colors: c,
                        progress: _bonusSparks.value,
                        count: motion.particleCount(16),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _confetti,
                    builder: (context, _) => CustomPaint(
                      painter: PixelConfettiPainter(
                        colors: c,
                        progress: _confetti.value,
                        count: motion.particleCount(28),
                        seed: _confettiSeed,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    },
  );

  Widget _header(BuildContext context, Evening evening, bool locked) {
    final c = context.kxColors;
    final m = context.kxMetrics;
    final leftHanded = m.leftHanded;
    final name = evening.players[evening.selected].name;

    final prevArrow = _arrow(
      context,
      PixelGlyph.chevronLeft,
      'Vorheriger Spieler',
      locked ? null : () => _select(-1),
    );
    final nextArrow = _arrow(
      context,
      PixelGlyph.chevronRight,
      'Nächster Spieler',
      locked ? null : () => _select(1),
    );

    final playerInfo = Expanded(
      child: Row(
        children: [
          PlayerEmblem(evening.selected),
          SizedBox(width: m.spaceSm),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.kxDisplay(m.headingCardFontSize, color: c.ink),
                ),
                Text(
                  'Spiel ${evening.gameIndex + 1}/${evening.gameCount}',
                  maxLines: 1,
                  style: context.kxCardLabel,
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Row(
      children: [
        IconPlate(PixelGlyph.menu, 'Menü', () => Navigator.pop(context)),
        SizedBox(width: m.spaceSm),
        Expanded(
          child: Kerbe(
            variant: KerbeVariant.card,
            child: SizedBox(
              height: m.target,
              child: Row(
                children: leftHanded
                    ? [
                        prevArrow,
                        nextArrow,
                        playerInfo,
                        SizedBox(width: m.spaceSm),
                      ]
                    : [
                        SizedBox(width: m.spaceSm),
                        playerInfo,
                        prevArrow,
                        nextArrow,
                      ],
              ),
            ),
          ),
        ),
        SizedBox(width: m.spaceSm),
        IconPlate(
          PixelGlyph.compareGrid,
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
    PixelGlyph glyph,
    String label,
    VoidCallback? onTap,
  ) => Pressable(
    label: label,
    onTap: onTap,
    child: SizedBox(
      width: 36,
      height: context.kxMetrics.target,
      child: Center(child: PixelIcon(glyph, size: 14)),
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

class _DirectEntryState extends State<_DirectEntry>
    with SingleTickerProviderStateMixin {
  late final AnimationController _errorShake;

  String _value = '';
  String? _error;

  @override
  void initState() {
    super.initState();
    _errorShake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
  }

  @override
  void dispose() {
    _errorShake.dispose();
    super.dispose();
  }

  void _triggerError(String message) {
    setState(() => _error = message);
    if (context.kxMotion.allowMotion) {
      _errorShake.forward(from: 0);
    }
  }

  void _add(int digit) {
    final candidate = int.parse('$_value$digit');
    if (candidate > widget.category.maxScore) {
      _triggerError('Maximal ${widget.category.maxScore} Punkte.');
    } else {
      setState(() {
        _value = '$candidate';
        _error = null;
      });
    }
  }

  void _save(int points) {
    if (widget.onSave(points)) {
      Navigator.pop(context, true);
    } else {
      _triggerError('Diese Punktzahl passt nicht zu ${widget.category.label}.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kxColors;
    final m = context.kxMetrics;
    final motion = context.kxMotion;
    final fixed = widget.category.isFixedScore;
    final rangeHint = widget.category.face != null
        ? '0–${widget.category.maxScore} Punkte (×${widget.category.face})'
        : '0–${widget.category.maxScore} Punkte';

    return SafeArea(
      minimum: EdgeInsets.all(m.spaceLg),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          type: MaterialType.transparency,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: m.target * 10),
            child: SingleChildScrollView(
              child: Kerbe(
                variant: KerbeVariant.dock,
                child: Padding(
                  padding: EdgeInsets.all(m.spaceMd),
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
                                  style: TextStyle(
                                    fontSize: m.sectionLabelFontSize,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.6,
                                    color: c.trayMuted,
                                  ),
                                ),
                                Text(
                                  widget.category.label,
                                  style: context.kxDisplay(
                                    m.ctaPrimaryFontSize,
                                    color: c.trayInk,
                                  ),
                                ),
                                Text(
                                  '${widget.participant} · Spiel ${widget.gameNumber}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: c.trayMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconPlate(
                            PixelGlyph.close,
                            'Schließen',
                            () => Navigator.pop(context, false),
                          ),
                        ],
                      ),
                      SizedBox(height: m.spaceMd),
                      if (fixed) ...[
                        // 1-Tap-Stempel-Buttons für feste Kategorien (25/30/40/50)
                        KerbeButton(
                          key: const ValueKey('direct-fixed-score'),
                          variant: KerbeVariant.highlight,
                          height: m.action,
                          onTap: () => _save(widget.category.maxScore),
                          child: Text(
                            '${widget.category.maxScore} PUNKTE',
                            style: context.kxDisplay(
                              m.ctaPrimaryFontSize,
                              color: c.onHeld,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        SizedBox(height: m.spaceSm),
                        KerbeButton(
                          key: const ValueKey('direct-fixed-strike'),
                          variant: KerbeVariant.control,
                          height: m.button,
                          onTap: () => _save(0),
                          child: Text(
                            'Streichen (0)',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: c.ink,
                            ),
                          ),
                        ),
                      ] else ...[
                        AnimatedBuilder(
                          animation: _errorShake,
                          builder: (context, child) {
                            double dx = 0;
                            if (motion.allowMotion && _errorShake.isAnimating) {
                              final step = (_errorShake.value * 8).floor();
                              dx = step.isEven ? -4.0 : 4.0;
                            }
                            return Transform.translate(
                              offset: Offset(dx, 0),
                              child: child,
                            );
                          },
                          child: Kerbe(
                            variant: KerbeVariant.recessed,
                            fillColor: _error != null
                                ? c.dangerFill
                                : c.surface,
                            borderColor: _error != null
                                ? c.accentDanger
                                : c.border,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: m.spaceMd,
                                vertical: m.spaceSm,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      rangeHint,
                                      style: TextStyle(
                                        fontSize: m.sectionLabelFontSize,
                                        fontWeight: FontWeight.w700,
                                        color: _error != null
                                            ? c.accentDanger
                                            : c.muted,
                                      ),
                                    ),
                                  ),
                                  Semantics(
                                    liveRegion: true,
                                    label: 'Punkte',
                                    child: Text(
                                      _value.isEmpty ? '–' : _value,
                                      style: context.kxDisplay(
                                        m.titleScreenFontSize,
                                        tabular: true,
                                        color: _error != null
                                            ? c.accentDanger
                                            : c.ink,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (_error case final message?)
                          Semantics(
                            liveRegion: true,
                            child: Padding(
                              padding: EdgeInsets.only(top: m.spaceXs),
                              child: Row(
                                children: [
                                  PixelIcon(
                                    PixelGlyph.info,
                                    size: 14,
                                    color: c.held,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      message,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: c.held,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        SizedBox(height: m.spaceSm),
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
                                    padding: const EdgeInsets.all(2),
                                    child: switch (digit) {
                                      -1 => IconPlate(
                                        PixelGlyph.backspace,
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
                                      -2 => KerbeButton(
                                        onTap: () => _save(0),
                                        child: Text(
                                          'Streichen',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: c.ink,
                                          ),
                                        ),
                                      ),
                                      _ => KerbeButton(
                                        onTap: () => _add(digit),
                                        child: Text(
                                          '$digit',
                                          style: context.kxDisplay(
                                            m.headingCardFontSize,
                                            tabular: true,
                                          ),
                                        ),
                                      ),
                                    },
                                  ),
                                ),
                            ],
                          ),
                        SizedBox(height: m.spaceXs),
                        KerbeButton(
                          variant: KerbeVariant.highlight,
                          height: m.button,
                          onTap: _value.isEmpty
                              ? null
                              : () => _save(int.parse(_value)),
                          child: Text(
                            'OK',
                            style: context.kxDisplay(
                              m.headingCardFontSize,
                              color: c.onHeld,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                      ],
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
