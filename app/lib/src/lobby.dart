import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:kniffex_engine/kniffex_engine.dart';

import 'design.dart';
import 'dice.dart';
import 'navigation.dart';
import 'play_screen.dart';
import 'results.dart';
import 'session.dart';
import 'settings.dart';

class StartScreen extends StatefulWidget {
  const StartScreen(this.session, {super.key});
  final SessionController session;

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen>
    with SingleTickerProviderStateMixin {
  static final _rng = math.Random();
  List<int> _heroDice = [3, 5, 6];
  late final AnimationController _hop;

  @override
  void initState() {
    super.initState();
    _hop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
  }

  @override
  void dispose() {
    _hop.dispose();
    super.dispose();
  }

  void _hopDice() {
    widget.session.hapticSelection();
    setState(() {
      _heroDice = [
        _rng.nextInt(6) + 1,
        _rng.nextInt(6) + 1,
        _rng.nextInt(6) + 1,
      ];
    });
    if (context.kxMotion.allowMotion) {
      _hop.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.session,
    builder: (context, _) {
      final session = widget.session;
      final c = context.kxColors;
      final m = context.kxMetrics;
      final motion = context.kxMotion;
      final evening = session.evening;
      final logoStyle = context.kxHero(m.displayLogoFontSize, letterSpacing: 3);

      return TableSurface(
        child: ListView(
          padding: EdgeInsets.symmetric(vertical: m.space3xl),
          children: [
            Pressable(
              label: 'Logo-Würfel neu würfeln',
              onTap: _hopDice,
              child: AnimatedBuilder(
                animation: _hop,
                builder: (context, child) {
                  final step = (_hop.value * 4).floor() / 4.0;
                  final dy = motion.allowMotion && _hop.isAnimating
                      ? (-10.0 * math.sin(math.pi * step)).roundToDouble()
                      : 0.0;
                  return Transform.translate(
                    offset: Offset(0, dy),
                    child: child,
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Transform.rotate(
                      angle: -0.21,
                      child: DieFace(_heroDice[0], size: m.die),
                    ),
                    SizedBox(width: m.spaceSm),
                    Transform.translate(
                      offset: Offset(0, -m.spaceSm),
                      child: DieFace(_heroDice[1], size: m.action, held: true),
                    ),
                    SizedBox(width: m.spaceSm),
                    Transform.rotate(
                      angle: 0.21,
                      child: DieFace(_heroDice[2], size: m.die),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: m.spaceSm),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: EdgeInsets.all(m.spaceXs),
                child: Semantics(
                  header: true,
                  label: 'Kniffex',
                  excludeSemantics: true,
                  child: Stack(
                    children: [
                      Text(
                        'KNIFFEX',
                        style: logoStyle.copyWith(
                          foreground: Paint()
                            ..color = c.border
                            ..style = PaintingStyle.stroke
                            ..strokeWidth = m.borderWidth + 2,
                        ),
                      ),
                      Text(
                        'KNIFFEX',
                        style: logoStyle.copyWith(
                          color: c.logoFill,
                          shadows: [
                            Shadow(color: c.shadow, offset: const Offset(4, 4)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: m.space2xl),
            if (evening != null) ...[
              KerbeButton(
                variant: KerbeVariant.highlight,
                height: m.action,
                onTap: () => openScreen(context, session, PlayScreen(session)),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: m.spaceMd,
                    vertical: m.spaceXs,
                  ),
                  child: Row(
                    children: [
                      PlayerEmblem(evening.selected, size: 22),
                      SizedBox(width: m.spaceMd),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'WEITERSPIELEN',
                              style: context.kxDisplay(
                                m.ctaPrimaryFontSize,
                                color: c.onHeld,
                                letterSpacing: 1.5,
                              ),
                            ),
                            Text(
                              '${evening.players[evening.selected].name} · Spiel ${evening.gameIndex + 1}/${evening.gameCount} · ${evening.sheet.total} Pkt.',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: m.sectionLabelFontSize,
                                fontWeight: FontWeight.w700,
                                color: c.onHeld,
                              ),
                            ),
                          ],
                        ),
                      ),
                      PixelIcon(
                        PixelGlyph.chevronRight,
                        size: 18,
                        color: c.onHeld,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: m.spaceSm),
            ],
            KerbeButton(
              variant: KerbeVariant.primary,
              height: m.action,
              onTap: () =>
                  openScreen(context, session, NewEveningScreen(session)),
              child: Text(
                'NEUE RUNDE',
                style: context.kxDisplay(
                  m.ctaPrimaryFontSize,
                  color: c.onAccentPrimary,
                  letterSpacing: 2,
                ),
              ),
            ),
            SizedBox(height: m.spaceSm),
            KerbeButton(
              variant: KerbeVariant.control,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Beitreten',
                    style: context.kxDisplay(m.headingCardFontSize),
                  ),
                  Text('kommt bald', style: context.kxCardLabel),
                ],
              ),
            ),
            SizedBox(height: m.spaceSm),
            Row(
              children: [
                Expanded(
                  child: KerbeButton(
                    onTap: () =>
                        openScreen(context, session, EveningScreen(session)),
                    child: const Text(
                      'Verlauf',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                SizedBox(width: m.spaceSm),
                Expanded(
                  child: KerbeButton(
                    onTap: () =>
                        openScreen(context, session, SettingsScreen(session)),
                    child: const Text(
                      'Einstellungen',
                      style: TextStyle(fontWeight: FontWeight.w700),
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
}

class NewEveningScreen extends StatefulWidget {
  const NewEveningScreen(this.session, {super.key});
  final SessionController session;

  @override
  State<NewEveningScreen> createState() => _NewEveningScreenState();
}

class _NewEveningScreenState extends State<NewEveningScreen> {
  final _players = [
    const Participant('Spieler 1'),
    const Participant('Spieler 2'),
  ];
  DiceMode _dice = DiceMode.app;
  int _games = 1;
  late RulePreset _rules = widget.session.preferences.defaultRules;

  Future<void> _edit([int? index]) async {
    final existing = index == null ? null : _players[index];
    final result = await showDialog<Participant>(
      context: context,
      animationStyle: context.kxMotion.allowMotion
          ? null
          : AnimationStyle.noAnimation,
      builder: (context) => _ParticipantDialog(
        existing,
        suggestedName: 'Spieler ${_players.length + 1}',
        onDelete: index != null && _players.length > 2
            ? () {
                setState(() => _players.removeAt(index));
                Navigator.pop(context);
              }
            : null,
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      if (index == null) {
        _players.add(result);
      } else {
        _players[index] = result;
      }
    });
  }

  Future<void> _start() async {
    final session = widget.session;
    if (session.evening case final current? when !current.isComplete) {
      final replace = await showDialog<bool>(
        context: context,
        animationStyle: context.kxMotion.allowMotion
            ? null
            : AnimationStyle.noAnimation,
        builder: (context) => AlertDialog(
          title: const Text('Neue Runde starten?'),
          content: const Text(
            'Die laufende Runde wird durch die neue Runde ersetzt.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Abbrechen'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Neue Runde starten'),
            ),
          ],
        ),
      );
      if (!mounted || replace != true) return;
    }
    session.start(
      players: _players,
      diceMode: _dice,
      gameCount: _games,
      rules: _rules,
    );
    Navigator.pushReplacement(
      context,
      screenRoute(context, session, PlayScreen(session)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kxColors;
    final m = context.kxMetrics;
    final gamesSummary = _games == 1 ? '1 Spiel' : '$_games Spiele';
    final diceSummary = _dice == DiceMode.app ? 'App-Würfel' : 'Echte Würfel';
    return TableSurface(
      child: Column(
        children: [
          const ScreenHeader('Neue Runde'),
          SizedBox(height: m.spaceSm),
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(vertical: m.spaceSm),
              children: [
                Section(
                  'SPIELER & TEAMS',
                  Kerbe(
                    variant: KerbeVariant.card,
                    child: Column(
                      children: [
                        for (var index = 0; index < _players.length; index++)
                          _playerRow(context, index),
                        Dither(
                          child: Pressable(
                            onTap: _players.length < 6 ? () => _edit() : null,
                            child: SizedBox(
                              height: m.target,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  PixelIcon(
                                    PixelGlyph.plus,
                                    size: 16,
                                    color: _players.length < 6
                                        ? c.ink
                                        : c.struck,
                                  ),
                                  SizedBox(width: m.spaceSm),
                                  Text(
                                    'Spieler oder Team',
                                    style: TextStyle(
                                      color: _players.length < 6
                                          ? c.ink
                                          : c.struck,
                                      fontWeight: FontWeight.w700,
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
                ),
                SizedBox(height: m.spaceXl),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Section(
                        'WÜRFEL',
                        Kerbe(
                          variant: KerbeVariant.card,
                          child: SegmentRow(
                            labels: const ['App', 'Echte Würfel'],
                            selected: _dice.index,
                            onSelect: (index) =>
                                setState(() => _dice = DiceMode.values[index]),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: m.spaceSm),
                    SizedBox(
                      width: 2 * m.target + 28 + 2 * m.borderWidth,
                      child: Section(
                        'SPIELE',
                        Kerbe(
                          variant: KerbeVariant.card,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _step(
                                context,
                                PixelGlyph.minus,
                                'Weniger Spiele',
                                _games > 1 ? -1 : null,
                              ),
                              SizedBox(
                                width: 28,
                                child: Text(
                                  '$_games',
                                  textAlign: TextAlign.center,
                                  style: context.kxDisplay(
                                    m.ctaPrimaryFontSize,
                                    tabular: true,
                                  ),
                                ),
                              ),
                              _step(
                                context,
                                PixelGlyph.plus,
                                'Mehr Spiele',
                                _games < 6 ? 1 : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: m.spaceXl),
                Section(
                  'REGELN',
                  Kerbe(
                    variant: KerbeVariant.card,
                    child: SegmentRow(
                      labels: const ['Offiziell', 'Meisterschaft', 'Eigene'],
                      selected: _rules.index,
                      onSelect: (index) =>
                          setState(() => _rules = RulePreset.values[index]),
                      disabled: const {2},
                    ),
                  ),
                  hint: _rules == RulePreset.official
                      ? 'Fünferpasch-Joker bringt den Höchstwert im freien Feld.'
                      : 'Fünferpasch-Joker zählt nur in passende freie Felder.',
                ),
                SizedBox(height: m.spaceXl),
                Section(
                  'VERBINDUNG',
                  Kerbe(
                    variant: KerbeVariant.card,
                    child: SegmentRow(
                      labels: const ['Nur hier', 'Online', 'Bluetooth'],
                      selected: 0,
                      onSelect: (_) {},
                      disabled: const {1, 2},
                    ),
                  ),
                  hint: 'Reicht das Handy nach dem Zug weiter.',
                ),
              ],
            ),
          ),
          SizedBox(height: m.spaceSm),
          KerbeButton(
            variant: KerbeVariant.primary,
            height: m.action,
            onTap: _start,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'RUNDE STARTEN',
                  style: context.kxDisplay(
                    m.ctaPrimaryFontSize,
                    color: c.onAccentPrimary,
                    letterSpacing: 2,
                  ),
                ),
                Text(
                  '${_players.length} Spieler · $gamesSummary · $diceSummary',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: c.onAccentPrimary.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _playerRow(BuildContext context, int index) {
    final c = context.kxColors;
    final m = context.kxMetrics;
    final player = _players[index];
    return Pressable(
      label: '${player.name} bearbeiten',
      onTap: () => _edit(index),
      child: Container(
        constraints: BoxConstraints(minHeight: m.button),
        padding: EdgeInsets.symmetric(
          horizontal: m.spaceMd,
          vertical: m.spaceXs,
        ),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: c.border, width: 1)),
        ),
        child: Row(
          children: [
            PlayerEmblem(index, size: 20),
            SizedBox(width: m.spaceSm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    player.name,
                    style: context.kxDisplay(m.headingCardFontSize),
                  ),
                  Text(
                    player.team ? 'Team' : 'Spieler',
                    style: context.kxCardLabel,
                  ),
                ],
              ),
            ),
            PixelIcon(PixelGlyph.edit, size: 16, color: c.muted),
          ],
        ),
      ),
    );
  }

  Widget _step(
    BuildContext context,
    PixelGlyph glyph,
    String label,
    int? offset,
  ) {
    final c = context.kxColors;
    return Pressable(
      label: label,
      onTap: offset == null ? null : () => setState(() => _games += offset),
      child: SizedBox.square(
        dimension: context.kxMetrics.target,
        child: Center(
          child: PixelIcon(
            glyph,
            size: 16,
            color: offset == null ? c.struck : c.ink,
          ),
        ),
      ),
    );
  }
}

class _ParticipantDialog extends StatefulWidget {
  const _ParticipantDialog(
    this.existing, {
    required this.suggestedName,
    this.onDelete,
  });

  final Participant? existing;
  final String suggestedName;
  final VoidCallback? onDelete;

  @override
  State<_ParticipantDialog> createState() => _ParticipantDialogState();
}

class _ParticipantDialogState extends State<_ParticipantDialog> {
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late var _team = widget.existing?.team ?? false;
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (_form.currentState!.validate()) {
      Navigator.pop(context, Participant(_name.text.trim(), team: _team));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kxColors;
    return AlertDialog(
      title: Text(
        widget.existing == null
            ? 'Spieler oder Team hinzufügen'
            : 'Namen bearbeiten',
      ),
      scrollable: true,
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              autofocus: true,
              maxLength: 30,
              style: TextStyle(color: c.ink),
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: 'Name',
                hintText: widget.suggestedName,
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Gib einen Namen ein.'
                  : null,
              onFieldSubmitted: (_) => _save(),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Team', style: TextStyle(color: c.ink)),
              value: _team,
              onChanged: (value) => setState(() => _team = value),
            ),
          ],
        ),
      ),
      actions: [
        if (widget.onDelete != null)
          TextButton(
            onPressed: widget.onDelete,
            child: Text('Löschen', style: TextStyle(color: c.accentDanger)),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Abbrechen'),
        ),
        TextButton(onPressed: _save, child: const Text('Speichern')),
      ],
    );
  }
}
