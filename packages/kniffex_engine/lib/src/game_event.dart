part of '../kniffex_engine.dart';

enum _EventType { roll, score, strike, undo, redo }

/// One immutable action in a game's append-only event log.
final class GameEvent {
  GameEvent._(
    this.sequence,
    this.slotId,
    this._type, {
    Category? category,
    List<int>? dice,
    int? points,
    int? targetSequence,
  }) : _category = category,
       _dice = dice == null ? null : List.unmodifiable(dice),
       _points = points,
       _targetSequence = targetSequence;

  /// Decodes an event, throwing [FormatException] for invalid JSON data.
  ///
  /// Use [Game.apply] to check it against the current history and scorecard.
  factory GameEvent.fromJson(Map<String, Object?> json) {
    if (json case {
      'sequence': int sequence,
      'slotId': String slotId,
      'type': String typeName,
    } when sequence > 0 && slotId.trim().isNotEmpty) {
      final type = _enumFromJson(_EventType.values, typeName);
      switch (type) {
        case _EventType.roll:
        case _EventType.strike:
          final diceData = json['dice'];
          if (type == _EventType.strike && diceData == null) {
            return GameEvent._(
              sequence,
              slotId,
              type,
              category: _enumFromJson(Category.values, json['category']),
            );
          }
          if (diceData case List<Object?> dice
              when dice.every((value) => value is int)) {
            final faces = dice.cast<int>();
            if (_validDice(faces)) {
              return GameEvent._(
                sequence,
                slotId,
                type,
                category: _enumFromJson(Category.values, json['category']),
                dice: faces,
              );
            }
          }
        case _EventType.score:
          if (json['points'] case int points when points > 0) {
            return GameEvent._(
              sequence,
              slotId,
              type,
              category: _enumFromJson(Category.values, json['category']),
              points: points,
            );
          }
        case _EventType.undo:
        case _EventType.redo:
          if (json['targetSequence'] case int target when target > 0) {
            return GameEvent._(sequence, slotId, type, targetSequence: target);
          }
      }
    }
    throw FormatException('Invalid game event.', json);
  }

  /// The event's position in this game, starting at 1.
  final int sequence;

  /// The player or team affected by the event.
  final String slotId;

  final _EventType _type;
  final Category? _category;
  final List<int>? _dice;
  final int? _points;
  final int? _targetSequence;

  /// Encodes the action and its original inputs as JSON-compatible data.
  Map<String, Object?> toJson() => {
    'sequence': sequence,
    'slotId': slotId,
    'type': _type.name,
    if (_category case final category?) 'category': category.name,
    'dice': ?_dice,
    'points': ?_points,
    'targetSequence': ?_targetSequence,
  };
}
