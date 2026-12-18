import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kniffex_engine/kniffex_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/kniffex_theme_enums.dart';

enum DiceMode { app, physical }

enum PickResult { saved, noDice, mismatch, unavailable }

const _unset = Object();

/// Ereignis-Zusammenfassung nach einem Punkte-Eintrag für Juice & Haptik (§5.2).
@immutable
class ScoreFeedback {
  const ScoreFeedback({
    required this.sequence,
    required this.slotId,
    required this.category,
    required this.points,
    required this.struck,
    required this.reachedUpperBonus,
    required this.isFiveOfAKind,
  });

  final int sequence;
  final String slotId;
  final Category category;
  final int points;
  final bool struck;
  final bool reachedUpperBonus;
  final bool isFiveOfAKind;
}

class Preferences {
  const Preferences({
    this.tableTheme = KniffexTableTheme.papier,
    this.followSystemTheme = true,
    this.diceSkin,
    this.juiceLevel = KniffexJuiceLevel.voll,
    this.soundPack = KniffexSoundPack.holz,
    this.showPreview = true,
    this.largeNumbers = false,
    this.leftHanded = false,
    this.reduceMotion = false,
    this.haptics = true,
    this.autoAdvance = true,
    this.keepAwake = false,
    this.defaultRules = RulePreset.official,
  });

  factory Preferences.fromJson(Map<String, dynamic> json) {
    // Abwärtskompatible Migration aus V0.1-Einstellungen
    final hasV2Theme = json.containsKey('tableTheme');
    KniffexTableTheme tableTheme = KniffexTableTheme.papier;
    bool followSystemTheme = true;

    if (hasV2Theme) {
      tableTheme = _enumByName(
        KniffexTableTheme.values,
        json['tableTheme'] as String?,
        KniffexTableTheme.papier,
      );
      followSystemTheme = (json['followSystemTheme'] as bool?) ?? true;
    } else if (json['theme'] case final String legacyTheme) {
      switch (legacyTheme) {
        case 'dark':
          tableTheme = KniffexTableTheme.filzGruen;
          followSystemTheme = false;
        case 'light':
          tableTheme = KniffexTableTheme.papier;
          followSystemTheme = false;
        default:
          tableTheme = KniffexTableTheme.papier;
          followSystemTheme = true;
      }
    }

    final rawSkin = json['diceSkin'] as String?;
    final KniffexDiceSkin? diceSkin = rawSkin == null
        ? null
        : _enumByNameOrNull(KniffexDiceSkin.values, rawSkin);

    final KniffexJuiceLevel juiceLevel;
    if (json['juiceLevel'] case final String rawJuice) {
      juiceLevel = _enumByName(
        KniffexJuiceLevel.values,
        rawJuice,
        KniffexJuiceLevel.voll,
      );
    } else if (json['effects'] == false) {
      juiceLevel = KniffexJuiceLevel.aus;
    } else {
      juiceLevel = KniffexJuiceLevel.voll;
    }

    final KniffexSoundPack soundPack;
    if (json['soundPack'] case final String rawSound) {
      soundPack = _enumByName(
        KniffexSoundPack.values,
        rawSound,
        KniffexSoundPack.holz,
      );
    } else if (json['sound'] == false) {
      soundPack = KniffexSoundPack.aus;
    } else {
      soundPack = KniffexSoundPack.holz;
    }

    return Preferences(
      tableTheme: tableTheme,
      followSystemTheme: followSystemTheme,
      diceSkin: diceSkin,
      juiceLevel: juiceLevel,
      soundPack: soundPack,
      showPreview: (json['showPreview'] as bool?) ?? true,
      largeNumbers: (json['largeNumbers'] as bool?) ?? false,
      leftHanded: (json['leftHanded'] as bool?) ?? false,
      reduceMotion: (json['reduceMotion'] as bool?) ?? false,
      haptics: (json['haptics'] as bool?) ?? true,
      autoAdvance: (json['autoAdvance'] as bool?) ?? true,
      keepAwake: (json['keepAwake'] as bool?) ?? false,
      defaultRules: _enumByName(
        RulePreset.values,
        json['defaultRules'] as String?,
        RulePreset.official,
      ),
    );
  }

  final KniffexTableTheme tableTheme;
  final bool followSystemTheme;
  final KniffexDiceSkin? diceSkin;
  final KniffexJuiceLevel juiceLevel;
  final KniffexSoundPack soundPack;
  final bool showPreview;
  final bool largeNumbers;
  final bool leftHanded;
  final bool reduceMotion;
  final bool haptics;
  final bool autoAdvance;
  final bool keepAwake;
  final RulePreset defaultRules;

  /// Ermittelt das aktive Tisch-Theme unter Berücksichtigung der Systemkopplung.
  KniffexTableTheme resolveTableTheme(Brightness platformBrightness) {
    if (!followSystemTheme) return tableTheme;
    return platformBrightness == Brightness.dark
        ? KniffexTableTheme.filzGruen
        : KniffexTableTheme.papier;
  }

  Preferences copyWith({
    KniffexTableTheme? tableTheme,
    bool? followSystemTheme,
    Object? diceSkin = _unset,
    KniffexJuiceLevel? juiceLevel,
    KniffexSoundPack? soundPack,
    bool? showPreview,
    bool? largeNumbers,
    bool? leftHanded,
    bool? reduceMotion,
    bool? haptics,
    bool? autoAdvance,
    bool? keepAwake,
    RulePreset? defaultRules,
  }) => Preferences(
    tableTheme: tableTheme ?? this.tableTheme,
    followSystemTheme: followSystemTheme ?? this.followSystemTheme,
    diceSkin: identical(diceSkin, _unset)
        ? this.diceSkin
        : diceSkin as KniffexDiceSkin?,
    juiceLevel: juiceLevel ?? this.juiceLevel,
    soundPack: soundPack ?? this.soundPack,
    showPreview: showPreview ?? this.showPreview,
    largeNumbers: largeNumbers ?? this.largeNumbers,
    leftHanded: leftHanded ?? this.leftHanded,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    haptics: haptics ?? this.haptics,
    autoAdvance: autoAdvance ?? this.autoAdvance,
    keepAwake: keepAwake ?? this.keepAwake,
    defaultRules: defaultRules ?? this.defaultRules,
  );

  Map<String, Object?> toJson() => {
    'tableTheme': tableTheme.name,
    'followSystemTheme': followSystemTheme,
    'diceSkin': diceSkin?.name,
    'juiceLevel': juiceLevel.name,
    'soundPack': soundPack.name,
    'showPreview': showPreview,
    'largeNumbers': largeNumbers,
    'leftHanded': leftHanded,
    'reduceMotion': reduceMotion,
    'haptics': haptics,
    'autoAdvance': autoAdvance,
    'keepAwake': keepAwake,
    'defaultRules': defaultRules.name,
  };
}

T _enumByName<T extends Enum>(List<T> values, String? name, T fallback) {
  if (name == null) return fallback;
  for (final value in values) {
    if (value.name == name) return value;
  }
  return fallback;
}

T? _enumByNameOrNull<T extends Enum>(List<T> values, String name) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return null;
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
  ScoreFeedback? _lastScoreFeedback;

  Evening? get evening => _evening;
  List<Evening> get history => List.unmodifiable(_history);
  Preferences get preferences => _preferences;
  bool get saveFailed => _saveFailed;
  Future<void> get saved => _pendingSave;
  ScoreFeedback? get lastScoreFeedback => _lastScoreFeedback;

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

  void toggleShowPreview() {
    updatePreferences(
      _preferences.copyWith(showPreview: !_preferences.showPreview),
    );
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
    _lastScoreFeedback = null;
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
    hapticLight();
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
    hapticSelection();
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
    hapticSelection();
  }

  void removeFace(int index) {
    final current = _evening!;
    if (current.diceMode != DiceMode.physical ||
        index < 0 ||
        index >= current.turn.faces.length) {
      return;
    }
    _setTurn(TurnDice([...current.turn.faces]..removeAt(index)));
    hapticSelection();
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
      _record(
        current.game.record(current.currentSlot, category, turn.faces),
        category: category,
        struck: false,
      );
    } else if (confirmStrike) {
      _record(
        current.game.strike(current.currentSlot, category, dice: turn.faces),
        category: category,
        struck: true,
      );
    } else {
      hapticMedium();
      return PickResult.mismatch;
    }
    return PickResult.saved;
  }

  bool enterScore(Category category, int points) {
    final current = _evening!;
    if (current.sheet.scores.containsKey(category)) return false;
    try {
      _record(
        current.game.enterScore(current.currentSlot, category, points),
        category: category,
        struck: points == 0,
      );
      return true;
    } on ArgumentError {
      hapticMedium();
      return false;
    }
  }

  void _record(
    Game update, {
    required Category category,
    required bool struck,
  }) {
    final current = _evening!;
    final slotId = current.currentSlot;
    final before = current.game.sheets[slotId]!;
    final after = update.sheets[slotId]!;
    final points = after.scores[category] ?? 0;
    final reachedUpperBonus = before.upperBonus == 0 && after.upperBonus > 0;
    final gainedExtraKniffel =
        after.extraKniffelBonus > before.extraKniffelBonus;
    final isFiveOfAKind =
        (category == Category.kniffel && points == Category.kniffel.maxScore) ||
        gainedExtraKniffel;

    _lastScoreFeedback = ScoreFeedback(
      sequence: update.events.last.sequence,
      slotId: slotId,
      category: category,
      points: points,
      struck: struck,
      reachedUpperBonus: reachedUpperBonus,
      isFiveOfAKind: isFiveOfAKind,
    );

    current._previousTurns[update.events.last.sequence] = current.turn;
    current._drafts.remove(slotId);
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

    if (isFiveOfAKind) {
      hapticHeavyDouble();
    } else if (reachedUpperBonus || struck) {
      hapticMedium();
    } else {
      hapticLight();
    }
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
    _lastScoreFeedback = null;
    hapticSelection();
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
    _lastScoreFeedback = null;
    _changed();
  }

  Evening finish() {
    final current = _evening!;
    if (!current.isComplete) throw StateError('Die Runde läuft noch.');
    _history.insert(0, current);
    _evening = null;
    _lastScoreFeedback = null;
    _changed();
    return current;
  }

  void hapticSelection() {
    if (_preferences.haptics) unawaited(HapticFeedback.selectionClick());
  }

  void hapticLight() {
    if (_preferences.haptics) unawaited(HapticFeedback.lightImpact());
  }

  void hapticMedium() {
    if (_preferences.haptics) unawaited(HapticFeedback.mediumImpact());
  }

  void hapticHeavyDouble() {
    if (!_preferences.haptics) return;
    unawaited(HapticFeedback.heavyImpact());
    Timer(const Duration(milliseconds: 90), () {
      if (!_disposed && _preferences.haptics) {
        unawaited(HapticFeedback.lightImpact());
      }
    });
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
