import 'dart:convert';

import 'package:bitmerge2048/game/game_session.dart';
import 'package:bitmerge2048/game/game_state.dart';
import 'package:bitmerge2048/game/game_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void playMoves(GameSession s, int count) {
  for (int done = 0; done < count;) {
    for (final d in SwipeDirection.values) {
      if (done < count && s.swipe(d)) done++;
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('undo restores board, score, combo and best, three times per game', () {
    final s = GameSession.newGame(0);
    final seen = [jsonEncode(s.state.toJson())];
    final bests = [s.state.bestScore];
    for (int i = 0; i < 6; i++) {
      playMoves(s, 1);
      seen.add(jsonEncode(s.state.toJson()));
      bests.add(s.state.bestScore);
    }
    for (int back = 5; back >= 3; back--) {
      expect(s.undo(), isTrue);
      expect(jsonEncode(s.state.toJson()), seen[back]);
      expect(s.state.bestScore, bests[back]);
    }
    playMoves(s, 1);
    expect(s.undo(), isFalse);

    s.restart();
    expect(s.undosLeft, 3);
    expect(s.canUndo, isFalse);
  });

  test('a saved game resumes with its undo history', () async {
    final s = GameSession.newGame(5000);
    playMoves(s, 5);
    await GameStorage.save(s);

    final loaded = await GameStorage.load();
    expect(jsonEncode(loaded.toJson()), jsonEncode(s.toJson()));
    expect(loaded.state.bestScore, 5000);

    s.undo();
    loaded.undo();
    expect(loaded.state.board, s.state.board);
  });

  test('damaged save data starts a new game and keeps the best score', () async {
    for (final bad in ['not json', '{}', '{"state":{"board":[[2]]}}']) {
      SharedPreferences.setMockInitialValues(
          {'game_session': bad, 'best_score_combo': 777});
      final s = await GameStorage.load();
      expect(s.state.score, 0);
      expect(s.state.bestScore, 777);
    }
  });

  test('scores from before combos are not used as the best', () async {
    SharedPreferences.setMockInitialValues({'best_score': 99999});
    expect((await GameStorage.load()).state.bestScore, 0);
  });
}
