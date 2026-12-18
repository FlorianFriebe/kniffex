part of '../kniffex_engine.dart';

/// A group of games played in one session, with cumulative standings.
final class Round {
  /// Captures the game snapshots in chronological order.
  Round([Iterable<Game> games = const []]) : games = List.unmodifiable(games);

  /// Game history, including any games still in progress.
  final List<Game> games;

  /// Totals from completed games by slot ID, highest first.
  ///
  /// Slots with equal totals are ordered by ID for display.
  Map<String, int> get standings {
    final totals = <String, int>{};
    for (final game in games.where((game) => game.isComplete)) {
      for (final MapEntry(key: slotId, value: sheet) in game.sheets.entries) {
        totals[slotId] = (totals[slotId] ?? 0) + sheet.total;
      }
    }
    final sorted = totals.entries.toList()
      ..sort((a, b) {
        final byScore = b.value.compareTo(a.value);
        return byScore != 0 ? byScore : a.key.compareTo(b.key);
      });
    return Map.unmodifiable(Map.fromEntries(sorted));
  }
}
