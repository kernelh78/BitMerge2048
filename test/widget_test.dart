import 'dart:convert';
import 'dart:ui';

import 'package:bitmerge2048/game/audio_service.dart';
import 'package:bitmerge2048/game/game_session.dart';
import 'package:bitmerge2048/game/game_state.dart';
import 'package:bitmerge2048/game/game_storage.dart';
import 'package:bitmerge2048/main.dart';
import 'package:bitmerge2048/theme/app_theme.dart';
import 'package:bitmerge2048/theme/theme_notifier.dart';
import 'package:bitmerge2048/ui/combo_bar.dart';
import 'package:bitmerge2048/ui/game_board.dart';
import 'package:bitmerge2048/ui/overlay_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 앱은 세로 전용 — 기본 테스트 화면(800x600) 대신 휴대폰 크기를 사용
void usePhoneScreen(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(412, 915);
  addTearDown(tester.view.reset);
}

/// 마지막 한 수로 게임오버가 되는 판
GameSession stuckAfterOneMove() {
  final session = GameSession.fromJson({
    'state': {
      'board': [
        [0, 16, 32, 64],
        [128, 256, 512, 8],
        [16, 32, 64, 128],
        [256, 512, 8, 16],
      ],
      'score': 500,
      'status': 'playing',
      'hasWon': false,
      'combo': 0,
    },
    'undosLeft': 3,
    'history': [],
  }, 900);
  session.swipe(SwipeDirection.left);
  return session;
}

void main() {
  testWidgets('App launches without error', (tester) async {
    usePhoneScreen(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      BitMergeApp(
        notifier: ThemeNotifier(AppTheme.neonCircuit),
        session: GameSession.newGame(0),
      ),
    );
    expect(find.byType(BitMergeApp), findsOneWidget);
  });

  testWidgets('Sound matches the saved theme at launch and after a change',
      (tester) async {
    usePhoneScreen(tester);
    SharedPreferences.setMockInitialValues({'theme_id': 'cherry_bloom'});
    final notifier = ThemeNotifier(await ThemeNotifier.loadSaved());
    expect(notifier.value.id, ThemeId.cherryBloom);

    await tester.pumpWidget(BitMergeApp(
      notifier: notifier,
      session: GameSession.newGame(0),
    ));
    expect(AudioService().profile, SoundProfile.cherryBloom);

    await notifier.setTheme(AppTheme.pastelDream);
    await tester.pump();
    expect(AudioService().profile, SoundProfile.pastelDream);
  });

  // 가장 작은 화면(320x568)에서도 넘침 없이 동작해야 한다
  for (final size in const [Size(320, 568), Size(412, 915)]) {
    testWidgets('Swiping saves the game and undo restores it at $size',
        (tester) async {
      usePhoneScreen(tester);
      tester.view.physicalSize = size;
      SharedPreferences.setMockInitialValues({});
      final session = GameSession.newGame(0);
      await tester.pumpWidget(BitMergeApp(
        notifier: ThemeNotifier(AppTheme.neonCircuit),
        session: session,
      ));
      final before = jsonEncode(session.state.board);

      for (final offset in const [Offset(150, 0), Offset(-150, 0)]) {
        await tester.drag(find.byType(GameBoard), offset);
        await tester.pump(const Duration(seconds: 1));
        if (session.canUndo) break;
      }
      expect(session.canUndo, isTrue);
      final saved = await GameStorage.load();
      expect(saved.state.board, session.state.board);

      await tester.tap(find.byType(UndoButton));
      await tester.pump(const Duration(seconds: 1));
      expect(jsonEncode(session.state.board), before);
      expect(session.undosLeft, 2);
    });
  }

  testWidgets('A finished game offers undo', (tester) async {
    usePhoneScreen(tester);
    SharedPreferences.setMockInitialValues({});
    final session = stuckAfterOneMove();
    await tester.pumpWidget(BitMergeApp(
      notifier: ThemeNotifier(AppTheme.neonCircuit),
      session: session,
    ));
    expect(session.state.status, GameStatus.over);
    await tester.tap(find.text('UNDO (3 LEFT)'));
    await tester.pump(const Duration(seconds: 1));
    expect(session.state.status, GameStatus.playing);
    expect(find.byType(GameOverOverlay), findsNothing);
  });
}
