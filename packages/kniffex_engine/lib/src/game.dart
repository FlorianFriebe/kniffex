part of '../kniffex_engine.dart';

typedef _Entry = ({GameEvent event, PlayerSheet before, PlayerSheet after});

/// An immutable game. Each successful action returns a new snapshot.
final class Game {
  /// Starts a game with at least one unique, nonblank player or team slot ID.
  ///
  /// For a multi-game [Round], reuse slot IDs for the same players or teams.
  factory Game(Iterable<String> slotIds, {RuleSet rules = const RuleSet()}) {
    final slots = slotIds.toList();
    if (slots.isEmpty ||
        slots.any((id) => id.trim().isEmpty) ||
        slots.toSet().length != slots.length) {
      throw ArgumentError.value(
        slots,
        'slotIds',
        'Expected unique, nonblank IDs.',
      );
    }
    return Game._(
      rules,
      {for (final slot in slots) slot: PlayerSheet.empty(rules: rules)},
      const [],
      const [],
      const [],
    );
  }

  Game._(
    this.rules,
    Map<String, PlayerSheet> sheets,
    List<GameEvent> events,
    this._active,
    this._undone,
  ) : sheets = Map.unmodifiable(sheets),
      events = List.unmodifiable(events);

  /// Restores a saved game by replaying its events in order.
  ///
  /// Invalid event sequences or entries are rejected as in [apply].
  factory Game.fromJson(Map<String, Object?> json) {
    if (json case {
      'slots': List<Object?> slots,
      'rules': Map<String, Object?> ruleData,
      'events': List<Object?> history,
    } when slots.every((id) => id is String)) {
      var game = Game(slots.cast<String>(), rules: RuleSet.fromJson(ruleData));
      for (final item in history) {
        if (item is! Map<String, Object?>) {
          throw FormatException('Expected an event object.', item);
        }
        game = game.apply(GameEvent.fromJson(item));
      }
      return game;
    }
    throw FormatException('Invalid saved game.', json);
  }

  /// The rules used throughout this game.
  final RuleSet rules;

  /// Current scorecards indexed by player or team slot ID.
  final Map<String, PlayerSheet> sheets;

  /// All actions in sequence order, including undo and redo actions.
  final List<GameEvent> events;

  final List<_Entry> _active;
  final List<_Entry> _undone;

  /// Whether all players or teams have filled their scorecards.
  bool get isComplete => sheets.values.every((sheet) => sheet.isComplete);

  /// Whether the latest active entry or strike can be undone.
  bool get canUndo => _active.isNotEmpty;

  /// Whether an undone action can be restored.
  bool get canRedo => _undone.isNotEmpty;

  /// Records a cell's score from five dice, including any repeat Kniffel bonus.
  ///
  /// A category with a zero score is struck. Use [strike] to enter zero in a
  /// free cell regardless of the score from the roll or the fixed-order rule.
  ///
  /// Throws [ArgumentError] for an unknown slot or invalid dice, and [StateError]
  /// if the cell is filled or unavailable under the fixed-order rule.
  Game record(String slotId, Category category, List<int> dice) => apply(
    GameEvent._(
      _nextSequence,
      slotId,
      _EventType.roll,
      category: category,
      dice: dice,
    ),
  );

  /// Enters a legal cell score directly. Zero is recorded as a [strike].
  ///
  /// Throws [ArgumentError] for an unknown slot or impossible score, and
  /// [StateError] if the cell is filled or unavailable. Repeat bonuses require
  /// dice, which can be entered with [record].
  Game enterScore(String slotId, Category category, int points) => points == 0
      ? strike(slotId, category)
      : apply(
          GameEvent._(
            _nextSequence,
            slotId,
            _EventType.score,
            category: category,
            points: points,
          ),
        );

  /// Fills any free cell with zero.
  ///
  /// Supply [dice] to award any repeat Kniffel bonus from the roll.
  /// Throws [ArgumentError] for an unknown slot or invalid dice, and
  /// [StateError] if the cell is filled.
  Game strike(String slotId, Category category, {List<int>? dice}) => apply(
    GameEvent._(
      _nextSequence,
      slotId,
      _EventType.strike,
      category: category,
      dice: dice,
    ),
  );

  /// Undoes the latest active entry or strike across all slots.
  ///
  /// Throws [StateError] when there is no action to undo.
  Game undo() => _changeHistory(_EventType.undo, _active);

  /// Restores the most recently undone entry or strike.
  ///
  /// Throws [StateError] when there is no action to redo. A new entry or strike
  /// clears the redo stack.
  Game redo() => _changeHistory(_EventType.redo, _undone);

  /// Applies the next event to this snapshot, as when replaying a remote log.
  ///
  /// The sequence must be exactly the next number. Undo and redo must target
  /// the corresponding entry in the history. A mismatch throws [StateError].
  Game apply(GameEvent event) {
    if (event.sequence != _nextSequence) {
      throw StateError('Expected event $_nextSequence, got ${event.sequence}.');
    }
    final sheet = sheets[event.slotId];
    if (sheet == null) {
      throw ArgumentError.value(event.slotId, 'slotId', 'Unknown slot.');
    }

    switch (event._type) {
      case _EventType.undo:
        final entry = _historyTarget(event, _active);
        return _append(
          event,
          entry.before,
          [..._active.take(_active.length - 1)],
          [..._undone, entry],
        );
      case _EventType.redo:
        final entry = _historyTarget(event, _undone);
        return _append(
          event,
          entry.after,
          [..._active, entry],
          [..._undone.take(_undone.length - 1)],
        );
      case _EventType.roll:
      case _EventType.score:
      case _EventType.strike:
        final updated = _enter(event, sheet);
        final entry = (event: event, before: sheet, after: updated);
        return _append(event, updated, [..._active, entry], const []);
    }
  }

  /// Encodes the slot IDs, rule options and event log for [Game.fromJson].
  Map<String, Object?> toJson() => {
    'slots': sheets.keys.toList(),
    'rules': rules.toJson(),
    'events': events.map((event) => event.toJson()).toList(),
  };

  int get _nextSequence => events.length + 1;

  PlayerSheet _enter(GameEvent event, PlayerSheet sheet) {
    final category = event._category!;
    final isStrike = event._type == _EventType.strike;
    if (sheet.scores.containsKey(category) ||
        (!isStrike && !sheet._available.contains(category))) {
      throw StateError('${category.name} is unavailable for ${event.slotId}.');
    }
    if (event._dice case final dice?) {
      final roll = _Roll(dice);
      final extra = sheet._isRepeatKniffel(roll)
          ? rules.extraKniffelBonus.points
          : 0;
      final points = isStrike ? 0 : sheet._score(category, roll);
      return sheet._enter(category, points, extra: extra);
    }
    if (event._points case final points?) {
      if (!category._acceptsScore(points)) {
        throw ArgumentError.value(
          points,
          'points',
          'Invalid score for ${category.name}.',
        );
      }
      return sheet._enter(category, points);
    }
    return sheet._enter(category, 0);
  }

  Game _changeHistory(_EventType type, List<_Entry> entries) {
    if (entries.isEmpty) throw StateError('Nothing to ${type.name}.');
    final target = entries.last.event;
    return apply(
      GameEvent._(
        _nextSequence,
        target.slotId,
        type,
        targetSequence: target.sequence,
      ),
    );
  }

  _Entry _historyTarget(GameEvent event, List<_Entry> entries) {
    if (entries.isEmpty) throw StateError('Nothing to ${event._type.name}.');
    final entry = entries.last;
    if (entry.event.sequence != event._targetSequence ||
        entry.event.slotId != event.slotId) {
      throw StateError('Event ${event.sequence} has the wrong history target.');
    }
    return entry;
  }

  Game _append(
    GameEvent event,
    PlayerSheet sheet,
    List<_Entry> active,
    List<_Entry> undone,
  ) => Game._(
    rules,
    {...sheets, event.slotId: sheet},
    [...events, event],
    active,
    undone,
  );
}
