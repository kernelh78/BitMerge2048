# BitMerge: 2048 Spark — 개발 리포트 v0.1

> 최초 작성: 2026-03-15 / 최종 업데이트: 2026-12-13
> 버전: 1.0.0+1
> 플랫폼: Android (primary), iOS/iPadOS (지원 예정)
> Bundle ID: `com.spark.bitmerge2048`

---

## 1. 프로젝트 개요

**BitMerge: 2048 Spark**는 클래식 2048 게임에 전기 스파크 / 회로기판 컨셉을 더한 모바일 게임이다.
Flutter로 개발하여 Android·iOS·iPadOS 단일 코드베이스에서 동작한다.

### 핵심 컨셉

| 항목 | 내용 |
|------|------|
| 디자인 | 다크 배경 + 네온 블루/퍼플/시안/골드 발광 효과 |
| 타일 | 회로기판 패턴 오버레이, 숫자 크기별 색상·글로우 자동 조절 |
| 승리 연출 | "⚡ Spark Ignited!" + 파티클 필드 + 아르페지오 효과음 |
| 게임오버 | "SYSTEM HALT" 오버레이 + 시스템 셧다운 효과음 |

---

## 2. 현재 구현 완료 항목

### 2.1 게임 로직

- [x] 4×4 그리드 기반 2048 게임 코어
- [x] 4방향 스와이프 이동 (위/아래/좌/우)
- [x] 타일 합치기 및 점수 계산
- [x] 새 타일 랜덤 생성 (2: 90%, 4: 10%)
- [x] 게임오버 판정 (빈 칸 없음 + 인접 합치기 불가)
- [x] 2048 달성 감지 → 승리 오버레이
- [x] 계속하기 (2048 이후 계속 플레이)
- [x] 현재 점수 / 최고 점수 추적
- [x] 최고 점수 영구 저장 (앱 재시작 후에도 유지)
- [x] 콤보 점수 배율 (최대 ×5)
- [x] 되돌리기 (한 판에 3회)
- [x] 진행 중인 판 자동 저장 및 이어하기

### 2.2 UI / UX

- [x] 다크 모드 기본 테마
- [x] 타일 값별 네온 색상 시스템 (2 ~ 2048+)
- [x] 회로기판 패턴 오버레이 (CustomPainter)
- [x] 타일 팝업 애니메이션 (새 타일: elastic scale, 220ms)
- [x] 타일 합치기 임팩트 애니메이션 (1.0→1.65→0.82→1.10→1.0 강화 바운스, 260ms)
- [x] 타일 슬라이드 애니메이션 (ID 기반 위치 추적, 지수 감속(ExpoOut) 150ms)
- [x] 점수 증가 플로팅 텍스트 (+N 표시)
- [x] 헤더: 로고 + 타이틀 + 음소거 버튼 + 새 게임 버튼
- [x] 새 게임 버튼 누를 때 360도 회전 피드백
- [x] 전체 화면 스와이프 감지 (보드 외 영역 포함, 속도 기반 보완)

### 2.3 사운드 이펙트

외부 사운드 파일 없이 Dart로 직접 PCM 파형 합성 (22050Hz, 16-bit mono WAV):

| 이벤트 | 사운드 | 길이 |
|--------|--------|------|
| 타일 이동 | 틱-슉 클릭 + 주파수 스윕 (700→220Hz) | 75ms |
| 타일 합치기 | 노이즈 어택 + 4중 하모닉 전자 팡 | 220ms |
| 새 타일 생성 | 디지털 틱 (고주파) | 30ms |
| 2048 달성 | 전력 급상승 아르페지오 (C-E-G-C) | 680ms |
| 게임오버 | 시스템 셧다운 (주파수 하강) | 350ms |

- [x] 음소거 토글 버튼 (헤더에 위치)
- [x] WAV 생성은 별도 Isolate에서 처리 — 메인 스레드 차단 없음

### 2.4 기술 스택

| 항목 | 내용 |
|------|------|
| 프레임워크 | Flutter 3.50.1 / Dart 3.14.0 |
| 렌더링 | Impeller (Vulkan) |
| 사운드 | audioplayers 6.6.0 |
| 저장 | shared_preferences 2.3.0 |
| 최소 SDK | Android API minSdk (Flutter 기본값) |
| 타겟 SDK | Android API 36 (Android 16) |

### 2.5 프로젝트 구조

```
lib/
├── main.dart
├── game/
│   ├── game_state.dart      # 게임 로직 (이동, 합치기, 승패 판정)
│   ├── audio_service.dart   # 사운드 합성 및 재생
│   ├── game_session.dart    # 한 판의 진행 상황 + 되돌리기 기록
│   └── game_storage.dart    # 최고 점수·진행 중인 판 저장 (SharedPreferences)
├── theme/
│   └── spark_theme.dart     # 다크 테마 + 네온 색상 시스템
└── ui/
    ├── game_screen.dart      # 메인 화면 + 스와이프 감지
    ├── game_board.dart       # 4×4 보드 렌더링
    ├── spark_tile.dart       # 회로기판 타일 + 애니메이션
    ├── combo_bar.dart        # 콤보 표시 + 되돌리기 버튼
    ├── merge_burst.dart      # 합치기 불꽃 효과
    ├── score_board.dart      # 점수판 + 플로팅 델타
    └── overlay_screen.dart   # Spark Ignited! / 게임오버 오버레이
```

---

## 3. 알려진 이슈 및 제한사항

| 이슈 | 상태 | 비고 |
|------|------|------|
| 점수 영구 저장 없음 | ✅ 해결 | SharedPreferences로 기기에 저장, 앱 재시작 후에도 유지 |
| iOS 빌드 미테스트 | 미완 | 코드는 준비됨, 실기기 테스트 필요 |
| 타일 이동 슬라이드 애니메이션 | ✅ 해결 | 타일 ID 보존으로 AnimatedPositioned 정상 작동 |
| Cherry Bloom·Pastel Dream 반응 느림 | ✅ 종료 | 2026-12-13 새 버전을 실기기(SM S938N)에서 사용해 본 결과 느리지 않음. 별도 수정 없음 |
| 사운드 재생 딜레이 | ✅ 개선 | stop() 대기 제거, 직접 play() 호출로 응답 속도 향상 |

---

## 4. 향후 추가/수정 예정 사항

### 4.1 우선순위 높음

- [x] ~~**점수 영구 저장**~~ — 완료 (2026-03-17)
- [x] ~~**타일 이동 애니메이션 개선**~~ — 완료 (2026-03-15)
- [x] ~~**햅틱 피드백 세분화**~~ — 완료 (2026-03-17)
- [ ] **iOS / iPadOS 실기기 테스트 및 앱 아이콘 설정**
- [ ] **앱 아이콘** — Spark 컨셉에 맞는 커스텀 아이콘 제작

### 4.2 우선순위 중간

- [ ] **애니메이션 폴리싱** — 머지 시 스파크 파티클 (보드 내)
- [ ] **게임 통계** — 총 플레이 횟수, 최고 달성 타일, 플레이 시간
- [ ] **다크/라이트 테마 전환** — 현재 다크 고정

### 4.3 우선순위 낮음

- [x] ~~**언두(Undo) 기능**~~ — 완료 (2026-12-13, 한 판에 3회)
- [ ] **튜토리얼/온보딩** — 첫 실행 시 조작법 안내
- [ ] **앱 스토어 배포 준비** — 스크린샷, 설명문, 개인정보처리방침
- [ ] **구글 플레이 / 앱스토어 출시**

---

## 5. 변경 이력

### 2026-12-13 — 콤보 · 되돌리기 · 자동 저장

| 기능 | 내용 | 파일 |
|------|------|------|
| 콤보 | 연속으로 합칠수록 점수 배율 상승: 1~2연속 ×1, 3~4연속 ×2, 5~6연속 ×3, 7~8연속 ×4, 9연속부터 ×5. 합치지 못하면 초기화. 배율에 따라 소리가 높아지고 불꽃이 커짐 | `game_state.dart`, `audio_service.dart`, `combo_bar.dart`, `merge_burst.dart` |
| 되돌리기 | 한 판에 3번, 게임오버 후에도 가능. 점수·콤보·최고기록도 이동 전으로 복원 | `game_session.dart` |
| 자동 저장 | 매 이동마다 저장, 앱을 다시 켜면 이어서 진행 (되돌리기 기록 포함) | `game_storage.dart` |
| 타일 위치 | 타일이 칸보다 6px 오른쪽 아래로 밀려 잘리던 문제 수정 | `game_board.dart` |

- 점수 기준이 달라져 최고기록은 새 항목(`best_score_combo`)에 0부터 저장
- 배율 기준은 자동 플레이 1,200판으로 조정 (평균 점수 약 1.7~1.9배)
- 실기기(SM S938N, Android 17) 설치·실행 및 강제 종료 후 이어하기 확인

### 2026-12-13 — 계속하기 · 테마 소리 · 자동 테스트 수정

| 파일 | 원인 | 수정 |
|------|------|------|
| `game/game_state.dart` | 2048 타일이 있으면 매번 승리로 판정하고 새 타일을 놓지 않음 | 승리는 판당 1회(`hasWon`)만 판정, 계속하기 시 새 타일 생성 |
| `ui/game_screen.dart` | 앱 시작 시 저장된 테마의 소리를 적용하지 않음 | 시작 시와 테마 변경 시 모두 현재 테마 소리 적용 |
| `test/` | 테마 기능 추가 후 테스트가 컴파일되지 않음 | 테스트 복구, 위 두 문제의 재발 방지 테스트 추가 |
| `android/` | 빌드 설정이 Flutter 3.50.1의 최소 요구 버전보다 낮음 | Gradle 9.5.0 / AGP 9.3.1 / Kotlin 2.4.20으로 상향 |
| `android/gradle.properties` | 프로젝트(D:)와 패키지 저장소(C:)의 드라이브가 달라 Kotlin 증분 캐시 오류 | `kotlin.incremental=false` |

#### 빌드 시 참고
- Java가 PATH에 없으면 `JAVA_HOME`을 JDK 17 폴더로 지정해야 함
- 임시(debug) 서명은 PC마다 다르므로, 다른 PC에서 설치한 앱 위에는 덮어 설치할 수 없음

---

### 2026-03-17 — 최고기록 영구 저장 · 애니메이션 강화 · 햅틱 세분화 · 사운드 딜레이 개선

#### 변경 내용

| 파일 | 변경 |
|------|------|
| `pubspec.yaml` | `shared_preferences ^2.3.0` 추가 |
| `game/score_storage.dart` | 신규 — SharedPreferences 기반 최고기록 저장/로드 |
| `ui/game_screen.dart` | 앱 시작 시 저장된 최고기록 로드, 갱신 시 자동 저장 |
| `ui/game_screen.dart` | 햅틱 5단계 세분화: 슬라이드(selectionClick) / 소합체(light+click) / 중합체(medium) / 대합체(heavy+medium) / 승리(heavy×3) / 게임오버(heavy+medium) |
| `ui/game_board.dart` | 슬라이드 커브 `easeOutCubic 130ms` → 지수 감속(ExpoOut) `150ms` — 타일이 빠르게 출발 후 정확히 감속 |
| `ui/spark_tile.dart` | 합체 팝 스케일 1.45→**1.65**, 압축 0.88→**0.82**, 300ms→**260ms** — 더 강한 팡 느낌 |
| `game/audio_service.dart` | `stop().then(play)` 체인 제거 → 직접 `play()` 호출로 재생 딜레이 감소 |

#### 테스트
- 기기: Samsung SM S938N (Android 16 / API 36)
- 빌드: `flutter build apk --release`
- 결과: 빌드 성공, 기기 설치 및 실행 확인

---

### 2026-03-15 — 애니메이션·사운드·입력 개선

#### 문제
1. 타일 이동이 끊겨 보임 (슬라이드 없이 순간이동)
2. 빠른 플릭 시 스와이프가 간헐적으로 미등록
3. 사운드가 임팩트 부족

#### 원인 및 수정

| 파일 | 원인 | 수정 |
|------|------|------|
| `game_state.dart` | `swipe()` 호출 시 모든 타일을 새 객체로 재생성 → ID 소실 | `_mergeLine()`에 이동 경로 추적(`moves`) 추가, 슬라이드 타일은 기존 ID 보존 |
| `game_board.dart` | `ValueKey('tile_${r}_${c}_$value')` — 위치가 바뀌면 새 위젯 생성, `AnimatedPositioned` 미작동 | `ValueKey(tile.id)` 로 변경, `state.tiles` 기반으로 렌더링 |
| `game_board.dart` | 커브·속도 밋밋함 | `Curves.easeOutCubic` 130ms로 경쾌한 슬라이드 |
| `spark_tile.dart` | 합체 팝 스케일 1.25, 밋밋 | 1.0→1.45→0.88→1.04→1.0 스프링 바운스 300ms |
| `audio_service.dart` | 볼륨 0.7, 파형 단조로움 | 볼륨 1.0, 슬라이드·합체 파형 재설계 (노이즈 어택 + 다중 하모닉) |
| `game_screen.dart` | `GestureDetector`가 Stack 뒤에 위치 → 앞 위젯에 차단 | GestureDetector를 Stack 바깥으로 이동, 속도(velocity) 기반 스와이프 보완 |

#### 테스트
- 기기: Samsung SM S938N (Android 16 / API 36)
- 빌드: `flutter run -d R3CY20DTXAB --release`
- 결과: 빌드 성공 (15.8MB APK), 기기 설치 및 실행 확인, Impeller/Vulkan 렌더링 정상

---

## 6. 빌드 방법

```bash
# 디버그 실행 (연결된 기기)
flutter run -d <device_id>

# 릴리즈 APK 빌드
flutter build apk --release

# 릴리즈 AAB 빌드 (플레이스토어용)
flutter build appbundle --release

# iOS 빌드
flutter build ios --release
```

APK 출력 위치: `build/app/outputs/flutter-apk/app-release.apk`
