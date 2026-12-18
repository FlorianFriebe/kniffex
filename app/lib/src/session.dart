import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kniffex_engine/kniffex_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum DiceMode { app, physical }

enum PickResult { saved, noDice, mismatch, unavailable }

class Preferences {
  const Preferences({
    this.theme = ThemeMode.system,
    this.effects = true,
    this.reduceMotion = false,
    this.haptics = true,
    this.sound = true,
    this.autoAdvance = true,
    this.keepAwake = false,
    this.defaultRules = RulePreset.official,
  });

  factory Preferences.fromJson(Map<String, dynamic> json) => Preferences(
    theme: ThemeMode.values.byName(json['theme'] as String),
    effects: json['effects'] as bool,
    reduceMotion: json['reduceMotion'] as bool,
    haptics: json['haptics'] as bool,
    sound: json['sound'] as bool,
    autoAdvance: json['autoAdvance'] as bool,
    keepAwake: json['keepAwake'] as bool,
    defaultRules: RulePreset.values.byName(json['defaultRules'] as String),
  );

  final ThemeMode theme;
  final bool effects;
  final bool reduceMotion;
  final bool haptics;
  final bool sound;
  final bool autoAdvance;
  final bool keepAwake;
  final RulePreset defaultRules;

  Preferences copyWith({
    ThemeMode? theme,
    bool? effects,
    bool? reduceMotion,
    bool? haptics,
    bool? sound,
    bool? autoAdvance,
    bool? keepAwake,
    RulePreset? defaultRules,
  }) => Preferences(
    theme: theme ?? this.theme,
    effects: effects ?? this.effects,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    haptics: haptics ?? this.haptics,
    sound: sound ?? this.sound,
    autoAdvance: autoAdvance ?? this.autoAdvance,
    keepAwake: keepAwake ?? this.keepAwake,
    defaultRules: defaultRules ?? this.defaultRules,
  );

  Map<String, Object> toJson() => {
    'theme': theme.name,
    'effects': effects,
    'reduceMotion': reduceMotion,
    'haptics': haptics,
    'sound': sound,
    'autoAdvance': autoAdvance,
    'keepAwake': keepAwake,
    'defaultRules': defaultRules.name,
  };
}

class Participant {
  const Participant(this.name, {this.team = false});

  factory Participant.fromJson(Map<String, dynamic> json) =>
      Participant(json['name'] as String, team: json['team'] as bool);

  final String name;
  final bool team;

  Map<String, Object> toJson() => {'name': name, 'team': team};
}

class TurnDice {
  const TurnDice.empty() : faces = const [], held = const {}, rolls = 0;

  TurnDice(Iterable<int> faces, {Set<int> held = const {}, this.rolls = 0})
    : faces = List.unmodifiable(faces),
      held = Set.unmodifiable(held);

  factory TurnDice.fromJson(Map<String, dynamic> json) => TurnDice(
    (json['faces'] as List).cast<int>(),
    held: (json['held'] as List).cast<int>().toSet(),
    rolls: json['rolls'] as int,
  );

  static const count = 5;
  static const maxRolls = 3;

  final List<int> faces;
  final Set<int> held;
  final int rolls;

  bool get isReady => faces.length == count;
  bool get canRoll => rolls < maxRolls && held.length < count;

  Map<String, Object> toJson() => {
    'faces': faces,
    'held': held.toList(),
    'rolls': rolls,
  };
}

class Evening {
  Evening._({
    required this.date,
    required this.players,
    required this.diceMode,
    required this.gameCount,
    required List<Game> games,
    int selected = 0,
    Map<String, TurnDice>? drafts,
    Map<int, TurnDice>? previousTurns,
  }) : _games = games,
       _selected = selected,
       _drafts = drafts ?? {},
       _previousTurns = previousTurns ?? {};

  factory Evening.fromJson(Map<String, dynamic> json) => Evening._(
    date: DateTime.parse(json['date'] as String),
    players: List.unmodifiable(
      (json['players'] as List).cast<Map<String, dynamic>>().map(
        Participant.fromJson,
      ),
    ),
    diceMode: DiceMode.values.byName(json['diceMode'] as String),
    gameCount: json['gameCount'] as int,
    games: (json['games'] as List)
        .cast<Map<String, dynamic>>()
        .map(Game.fromJson)
        .toList(),
    selected: json['selected'] as int,
    drafts: (json['drafts'] as Map<String, dynamic>).map(
      (key, value) =>
          MapEntry(key, TurnDice.fromJson(value as Map<String, dynamic>)),
    ),
    previousTurns: (json['previousTurns'] as Map<String, dynamic>).map(
      (key, value) => MapEntry(
        int.parse(key),
        TurnDice.fromJson(value as Map<String, dynamic>),
      ),
    ),
  );

  final DateTime date;
  final List<Participant> players;
  final DiceMode diceMode;
  final int gameCount;
  final List<Game> _games;
  final Map<String, TurnDice> _drafts;
  final Map<int, TurnDice> _previousTurns;
  int _selected;

  static String slot(int index) => 'p$index';

  List<Game> get games => List.unmodifiable(_games);
  Game get game => _games.last;
  int get gameIndex => _games.length - 1;
  int get selected => _selected;
  String get currentSlot => slot(selected);
  PlayerSheet get sheet => game.sheets[currentSlot]!;
  TurnDice get turn => _drafts[currentSlot] ?? const TurnDice.empty();
  bool get isComplete => _games.length == gameCount && game.isComplete;
  int get completedGames => _games.where((game) => game.isComplete).length;
  Map<String, int> get standings => Round(_games).standings;

  Map<String, Object> toJson() => {
    'date': date.toIso8601String(),
    'players': players,
    'diceMode': diceMode.name,
    'gameCount': gameCount,
    'games': _games,
    'selected': selected,
    'drafts': _drafts,
    'previousTurns': _previousTurns.map(
      (key, value) => MapEntry('$key', value),
    ),
  };
}

abstract interface class SessionStore {
  Future<String?> read();
  Future<void> write(String data);
}

class LocalSessionStore implements SessionStore {
  final _preferences = SharedPreferencesAsync();
  static const _key = 'kniffex.session.v1';

  @override
  Future<String?> read() => _preferences.getString(_key);

  @override
  Future<void> write(String data) => _preferences.setString(_key, data);
}

class SessionController extends ChangeNotifier {
  SessionController(this._store, {int Function()? rollFace})
    : _rollFace = rollFace ?? (() => _random.nextInt(6) + 1);

  static final _random = Random();
  final SessionStore _store;
  final int Function() _rollFace;
  Evening? _evening;
  List<Evening> _history = [];
  Preferences _preferences = const Preferences();
  Future<void> _pendingSave = Future.value();
  bool _saveFailed = false;
  bool _disposed = false;

  Evening? get evening => _evening;
  List<Evening> get history => List.unmodifiable(_history);
  Preferences get preferences => _preferences;
  bool get saveFailed => _saveFailed;
  Future<void> get saved => _pendingSave;

  Future<void> load() async {
    final raw = await _store.read();
    if (raw == null) return;
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final preferences = Preferences.fromJson(
      json['preferences'] as Map<String, dynamic>,
    );
    final history = (json['history'] as List)
        .cast<Map<String, dynamic>>()
        .map(Evening.fromJson)
        .toList();
    final active = json['evening'] as Map<String, dynamic>?;
    _evening = active == null ? null : Evening.fromJson(active);
    _preferences = preferences;
    _history = history;
    if (!_disposed) notifyListeners();
  }

  void updatePreferences(Preferences preferences) {
    _preferences = preferences;
    _changed();
  }

  void start({
    required List<Participant> players,
    required DiceMode diceMode,
    required int gameCount,
    required RulePreset rules,
  }) {
    if (players.length < 2 ||
        players.length > 6 ||
        players.any((player) => player.name.trim().isEmpty) ||
        gameCount < 1 ||
        gameCount > 6 ||
        rules == RulePreset.custom) {
      throw ArgumentError('Ungültige Einstellungen für die Runde.');
    }
    if (_evening case final previous? when previous.isComplete) {
      _history.insert(0, previous);
    }
    _evening = Evening._(
      date: DateTime.now(),
      players: List.unmodifiable(players),
      diceMode: diceMode,
      gameCount: gameCount,
      games: [
        Game(
          List.generate(players.length, Evening.slot),
          rules: rules == RulePreset.championship
              ? RuleSet.championship
              : RuleSet.official,
        ),
      ],
    );
    _changed();
  }

  void selectRelative(int offset) {
    final current = _evening!;
    current._selected = (current.selected + offset) % current.players.length;
    _changed();
  }

  bool roll() {
    final current = _evening!;
    final turn = current.turn;
    if (current.diceMode != DiceMode.app ||
        !turn.canRoll ||
        current.sheet.isComplete) {
      return false;
    }
    _setTurn(
      TurnDice(
        List.generate(TurnDice.count, (index) {
          return turn.held.contains(index) ? turn.faces[index] : _rollFace();
        }),
        held: turn.held,
        rolls: turn.rolls + 1,
      ),
    );
    feedback();
    return true;
  }

  void toggleHeld(int index) {
    final current = _evening!;
    final turn = current.turn;
    if (current.diceMode != DiceMode.app ||
        current.sheet.isComplete ||
        index < 0 ||
        index >= turn.faces.length) {
      return;
    }
    final held = {...turn.held};
    if (!held.remove(index)) held.add(index);
    _setTurn(TurnDice(turn.faces, held: held, rolls: turn.rolls));
    feedback();
  }

  void addFace(int face) {
    final current = _evening!;
    if (current.diceMode != DiceMode.physical ||
        current.turn.isReady ||
        current.sheet.isComplete ||
        face < 1 ||
        face > 6) {
      return;
    }
    _setTurn(TurnDice([...current.turn.faces, face]));
    feedback();
  }

  void removeFace(int index) {
    final current = _evening!;
    if (current.diceMode != DiceMode.physical ||
        index < 0 ||
        index >= current.turn.faces.length) {
      return;
    }
    _setTurn(TurnDice([...current.turn.faces]..removeAt(index)));
    feedback();
  }

  void _setTurn(TurnDice turn) {
    final current = _evening!;
    current._drafts[current.currentSlot] = turn;
    _changed();
  }

  PickResult pick(Category category, {bool confirmStrike = false}) {
    final current = _evening!;
    if (current.sheet.scores.containsKey(category)) {
      return PickResult.unavailable;
    }
    final turn = current.turn;
    if (!turn.isReady) return PickResult.noDice;
    final points = previewAll(current.sheet, turn.faces)[category] ?? 0;
    if (points > 0) {
      _record(current.game.record(current.currentSlot, category, turn.faces));
    } else if (confirmStrike) {
      _record(
        current.game.strike(current.currentSlot, category, dice: turn.faces),
      );
    } else {
      feedback(warning: true);
      return PickResult.mismatch;
    }
    return PickResult.saved;
  }

  bool enterScore(Category category, int points) {
    final current = _evening!;
    if (current.sheet.scores.containsKey(category)) return false;
    try {
      _record(current.game.enterScore(current.currentSlot, category, points));
      return true;
    } on ArgumentError {
      return false;
    }
  }

  void _record(Game update) {
    final current = _evening!;
    current._previousTurns[update.events.last.sequence] = current.turn;
    current._drafts.remove(current.currentSlot);
    current._games[current.gameIndex] = update;
    if (_preferences.autoAdvance && !update.isComplete) {
      for (var offset = 1; offset <= current.players.length; offset++) {
        final next = (current.selected + offset) % current.players.length;
        if (!update.sheets[Evening.slot(next)]!.isComplete) {
          current._selected = next;
          break;
        }
      }
    }
    feedback();
    _changed();
  }

  void undo() {
    final current = _evening!;
    if (!current.game.canUndo) return;
    final update = current.game.undo();
    final event = update.events.last;
    final sequence = event.toJson()['targetSequence'] as int;
    final previous = current._previousTurns.remove(sequence);
    current._selected = int.parse(event.slotId.substring(1));
    if (previous != null) current._drafts[event.slotId] = previous;
    current._games[current.gameIndex] = update;
    feedback();
    _changed();
  }

  void nextGame() {
    final current = _evening!;
    if (!current.game.isComplete || current.isComplete) return;
    current._games.add(
      Game(current.game.sheets.keys, rules: current.game.rules),
    );
    current._selected = 0;
    current._drafts.clear();
    current._previousTurns.clear();
    _changed();
  }

  Evening finish() {
    final current = _evening!;
    if (!current.isComplete) throw StateError('Die Runde läuft noch.');
    _history.insert(0, current);
    _evening = null;
    _changed();
    return current;
  }

  void feedback({bool warning = false}) {
    if (_preferences.haptics) {
      unawaited(
        warning
            ? HapticFeedback.mediumImpact()
            : HapticFeedback.selectionClick(),
      );
    }
  }

  void retrySave() => _changed();

  void _changed() {
    final snapshot = jsonEncode({
      'preferences': _preferences,
      'evening': _evening,
      'history': _history,
    });
    _pendingSave = _pendingSave.then((_) async {
      try {
        await _store.write(snapshot);
        _setSaveFailed(false);
      } catch (error, stack) {
        debugPrintStack(
          label: 'Speichern fehlgeschlagen: $error',
          stackTrace: stack,
        );
        _setSaveFailed(true);
      }
    });
    if (!_disposed) notifyListeners();
  }

  void _setSaveFailed(bool value) {
    if (_saveFailed == value) return;
    _saveFailed = value;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
