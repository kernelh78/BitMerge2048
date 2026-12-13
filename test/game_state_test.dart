import 'package:bitmerge2048/game/game_state.dart';
import 'package:flutter_test/flutter_test.dart';

GameState stateOf(List<List<int>> board) => GameState(
      board: board,
      score: 0,
      bestScore: 0,
      status: GameStatus.playing,
      tiles: [
        for (int r = 0; r < 4; r++)
          for (int c = 0; c < 4; c++)
            if (board[r][c] != 0)
              TileData(value: board[r][c], row: r, col: c, isNew: false),
      ],
      mergedTiles: [],
    );

int tileCount(GameState s) => s.board.expand((r) => r).where((v) => v != 0).length;

void main() {
  GameState wonState() => stateOf([
        [1024, 1024, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
      ]).swipe(SwipeDirection.left);

  test('reaching 2048 wins and scores the merged value', () {
    final won = wonState();
    expect(won.status, GameStatus.won);
    expect(won.score, 2048);
  });

  test('continuing spawns tiles and does not win again', () {
    var s = wonState().continueGame();
    expect(s.status, GameStatus.playing);
    expect(tileCount(s), 2);

    // 2048 타일은 왼쪽 위에 있으므로 오른쪽 이동은 항상 유효
    s = s.swipe(SwipeDirection.right);
    expect(s.status, GameStatus.playing);
    expect(s.hasWon, isTrue);
    expect(s.tiles.where((t) => t.isNew), hasLength(1));
    expect(s.tiles.length, tileCount(s));
  });

  test('continuing onto a full, stuck board ends the game', () {
    final s = stateOf([
      [1024, 1024, 8, 16],
      [32, 64, 128, 256],
      [8, 16, 32, 64],
      [128, 256, 512, 8],
    ]).swipe(SwipeDirection.left).continueGame();
    expect(tileCount(s), 16);
    expect(s.status, GameStatus.over);
    expect(s.hasWon, isTrue);
  });

  test('combo multiplier rises every second consecutive merge, up to x5', () {
    expect([for (int c = 0; c <= 12; c++) GameState.multiplierFor(c)],
        [1, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 5, 5]);
  });

  test('combo multiplies score and resets on a move without a merge', () {
    GameState at(List<int> row, int combo) => GameState.fromJson({
          'board': [row, for (int i = 0; i < 3; i++) List.filled(4, 0)],
          'score': 100,
          'status': 'playing',
          'hasWon': false,
          'combo': combo,
        }, 0);

    final merged = at([4, 4, 0, 0], 2).swipe(SwipeDirection.left);
    expect(merged.combo, 3);
    expect(merged.score, 100 + 8 * 2);

    final slid = at([0, 4, 0, 0], 4).swipe(SwipeDirection.left);
    expect(slid.combo, 0);
    expect(slid.score, 100);
  });
}
