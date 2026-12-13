import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'game_session.dart';

/// 최고기록과 진행 중인 판을 기기에 저장
class GameStorage {
  // 콤보 배율 도입으로 점수 기준이 달라져 이전 'best_score'와 분리
  static const _bestKey = 'best_score_combo';
  static const _sessionKey = 'game_session';

  static Future<GameSession> load() async {
    final prefs = await SharedPreferences.getInstance();
    final best = prefs.getInt(_bestKey) ?? 0;
    final saved = prefs.getString(_sessionKey);
    if (saved != null) {
      try {
        return GameSession.fromJson(
            jsonDecode(saved) as Map<String, dynamic>, best);
      } catch (e) {
        // 저장 내용이 손상돼도 앱은 켜져야 한다 — 새 판으로 시작
        debugPrint('Saved game could not be restored: $e');
      }
    }
    return GameSession.newGame(best);
  }

  static Future<void> save(GameSession session) async {
    // 저장이 끝나기 전에 다음 수가 진행돼도 지금 상태를 저장하도록 먼저 변환
    final encoded = jsonEncode(session.toJson());
    final best = max(session.state.bestScore, session.state.score);
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setString(_sessionKey, encoded),
      prefs.setInt(_bestKey, best),
    ]);
  }
}
