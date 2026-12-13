import 'game_state.dart';

/// 한 판의 진행 상황: 현재 상태 + 되돌리기 기록
class GameSession {
  static const int undosPerGame = 3;

  GameState _state;
  int _undosLeft;
  final List<GameState> _history;

  GameSession._(this._state, this._undosLeft, this._history);

  GameSession.newGame(int bestScore)
      : this._(GameState.initial(bestScore), undosPerGame, []);

  GameState get state => _state;
  int get undosLeft => _undosLeft;
  bool get canUndo => _undosLeft > 0 && _history.isNotEmpty;

  /// 타일이 실제로 움직였으면 true
  bool swipe(SwipeDirection direction) {
    final next = _state.swipe(direction);
    if (identical(next, _state)) return false;
    _history.add(_state);
    if (_history.length > _undosLeft) _history.removeAt(0);
    _state = next;
    return true;
  }

  /// 직전 이동을 취소. 점수·콤보·최고기록도 이동 전으로 돌아간다.
  bool undo() {
    if (!canUndo) return false;
    _state = _history.removeLast().settled();
    _undosLeft--;
    return true;
  }

  void continueGame() => _state = _state.continueGame();

  void restart() {
    _state = GameState.initial(_state.bestScore);
    _undosLeft = undosPerGame;
    _history.clear();
  }

  Map<String, dynamic> toJson() => {
        'state': _state.toJson(),
        'undosLeft': _undosLeft,
        'history': [
          for (final s in _history) {...s.toJson(), 'best': s.bestScore},
        ],
      };

  /// 저장된 판을 복원. 형식이 잘못되면 예외를 던진다.
  factory GameSession.fromJson(Map<String, dynamic> json, int bestScore) {
    return GameSession._(
      GameState.fromJson(json['state'] as Map<String, dynamic>, bestScore),
      (json['undosLeft'] as int).clamp(0, undosPerGame),
      [
        for (final h in (json['history'] as List).cast<Map<String, dynamic>>())
          GameState.fromJson(h, h['best'] as int),
      ],
    );
  }
}
