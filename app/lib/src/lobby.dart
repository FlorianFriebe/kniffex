import 'package:flutter/material.dart';
import 'package:kniffex_engine/kniffex_engine.dart';

import 'design.dart';
import 'dice.dart';
import 'navigation.dart';
import 'play_screen.dart';
import 'results.dart';
import 'session.dart';
import 'settings.dart';

class StartScreen extends StatelessWidget {
  const StartScreen(this.session, {super.key});
  final SessionController session;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) {
      final design = context.design;
      final m = design.metrics;
      final evening = session.evening;
      final logoStyle = TextStyle(
        fontFamily: design.heroFont,
        fontSize: m.hero,
        letterSpacing: m.border,
        height: 1,
      );
      return Paper(
        child: ListView(
          padding: EdgeInsets.symmetric(vertical: m.button),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Transform.rotate(angle: -.21, child: DieFace(3, size: m.die)),
                SizedBox(width: m.gap),
                Transform.translate(
                  offset: Offset(0, -m.gap),
                  child: DieFace(5, size: m.action, held: true),
                ),
                SizedBox(width: m.gap),
                Transform.rotate(angle: .21, child: DieFace(6, size: m.die)),
              ],
            ),
            SizedBox(height: m.gap),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: EdgeInsets.all(m.small),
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
                            ..color = design.colors.ink
                            ..style = PaintingStyle.stroke
                            ..strokeWidth = m.border + m.pixel,
                        ),
                      ),
                      Text(
                        'KNIFFEX',
                        style: logoStyle.copyWith(
                          color: design.colors.logo,
                          shadows: [
                            Shadow(
                              color: design.colors.deep,
                              offset: Offset(m.small, m.small),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: m.large),
            if (evening != null) ...[
              PlateButton(
                tone: KerbeTone.accent,
                height: m.action,
                onTap: () => openScreen(context, session, PlayScreen(session)),
                child: Column(
                  children: [
                    Text(
                      'WEITERSPIELEN',
                      style: design.display(
                        m.large,
                        color: design.colors.yellowInk,
                      ),
                    ),
                    Text(
                      '${evening.players[evening.selected].name} · Spiel ${evening.gameIndex + 1}/${evening.gameCount}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: design.label.copyWith(
                        color: design.colors.yellowInk,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: m.gap),
            ],
            PlateButton(
              tone: KerbeTone.dark,
              height: m.action,
              onTap: () =>
                  openScreen(context, session, NewEveningScreen(session)),
              child: Text(
                'NEUE RUNDE',
                style: design.display(m.large, color: design.colors.inverse),
              ),
            ),
            SizedBox(height: m.gap),
            PlateButton(
              child: Column(
                children: [
                  Text('Beitreten', style: design.display(m.name)),
                  Text('kommt bald', style: design.label),
                ],
              ),
            ),
            SizedBox(height: m.gap),
            Row(
              children: [
                Expanded(
                  child: PlateButton(
                    onTap: () =>
                        openScreen(context, session, EveningScreen(session)),
                    child: const Text(
                      'Verlauf',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                SizedBox(width: m.gap),
                Expanded(
                  child: PlateButton(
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
      animationStyle: motionEnabled(context, widget.session)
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
        animationStyle: motionEnabled(context, session)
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
    final design = context.design;
    final m = design.metrics;
    return Paper(
      child: Column(
        children: [
          const ScreenHeader('Neue Runde'),
          SizedBox(height: m.gap),
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(vertical: m.gap),
              children: [
                Section(
                  'SPIELER & TEAMS',
                  Kerbe(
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
                                  Icon(
                                    Icons.add,
                                    color: _players.length < 6
                                        ? null
                                        : design.colors.faded,
                                  ),
                                  SizedBox(width: m.small),
                                  Text(
                                    'Spieler oder Team',
                                    style: TextStyle(
                                      color: _players.length < 6
                                          ? null
                                          : design.colors.faded,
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
                SizedBox(height: m.section),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Section(
                        'WÜRFEL',
                        Kerbe(
                          child: SegmentRow(
                            labels: const ['App', 'Echte Würfel'],
                            selected: _dice.index,
                            onSelect: (index) =>
                                setState(() => _dice = DiceMode.values[index]),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: m.gap),
                    SizedBox(
                      width: 2 * m.target + m.large + 2 * m.border,
                      child: Section(
                        'SPIELE',
                        Kerbe(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _step(
                                context,
                                Icons.remove,
                                'Weniger Spiele',
                                _games > 1 ? -1 : null,
                              ),
                              SizedBox(
                                width: m.large,
                                child: Text(
                                  '$_games',
                                  textAlign: TextAlign.center,
                                  style: design.display(m.large),
                                ),
                              ),
                              _step(
                                context,
                                Icons.add,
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
                SizedBox(height: m.section),
                Section(
                  'REGELN',
                  Kerbe(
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
                SizedBox(height: m.section),
                Section(
                  'VERBINDUNG',
                  Kerbe(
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
          SizedBox(height: m.gap),
          PlateButton(
            tone: KerbeTone.dark,
            height: m.action,
            onTap: _start,
            child: Text(
              'RUNDE STARTEN',
              style: design.display(m.large, color: design.colors.inverse),
            ),
          ),
        ],
      ),
    );
  }

  Widget _playerRow(BuildContext context, int index) {
    final design = context.design;
    final m = design.metrics;
    final player = _players[index];
    return Pressable(
      label: '${player.name} bearbeiten',
      onTap: () => _edit(index),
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
            PlayerMarker(index),
            SizedBox(width: m.gap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(player.name, style: design.display(m.name)),
                  Text(player.team ? 'Team' : 'Spieler', style: design.label),
                ],
              ),
            ),
            const Icon(Icons.edit_outlined),
          ],
        ),
      ),
    );
  }

  Widget _step(BuildContext context, IconData icon, String label, int? offset) {
    final design = context.design;
    return Pressable(
      label: label,
      onTap: offset == null ? null : () => setState(() => _games += offset),
      child: SizedBox.square(
        dimension: design.metrics.target,
        child: Icon(icon, color: offset == null ? design.colors.faded : null),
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
  Widget build(BuildContext context) => AlertDialog(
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
            title: const Text('Team'),
            value: _team,
            onChanged: (value) => setState(() => _team = value),
          ),
        ],
      ),
    ),
    actions: [
      if (widget.onDelete != null)
        TextButton(onPressed: widget.onDelete, child: const Text('Löschen')),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Abbrechen'),
      ),
      TextButton(onPressed: _save, child: const Text('Speichern')),
    ],
  );
}
