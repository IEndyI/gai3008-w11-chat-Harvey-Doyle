# 11주차 과제 — 채팅 UI + 오류·재시도 (GAI3008-01)

Flutter로 만든 AI 채팅 화면입니다. 서버 없이 **보내고 받는 모양**을 만들고(실습 1),
응답이 실패했을 때 **오류를 보여 주고 다시 시도**할 수 있게 했습니다(실습 4).

## 스크린샷

| 채팅 UI (실습 1) | 입력 중 점 | 오류와 다시 시도 (실습 4) |
|---|---|---|
| ![채팅 UI](docs/chat-ui.png) | ![입력 중](docs/typing.png) | ![오류와 다시 시도](docs/error-retry.png) |

## 실행

```bash
flutter pub get
flutter run -d chrome      # 또는 -d <에뮬레이터>
flutter test               # 스모크 테스트
```

서버가 필요 없습니다. `_messages`의 가짜 대화와 `_fakeApi`(가짜 서버)로 화면만 만듭니다.

## 구현한 것

### 실습 1 — 채팅 UI

| # | 내용 | 구현 |
|---|---|---|
| 1 | 최신이 아래 | `ListView.builder` + `reverse: true`, `_messages[length - 1 - i]` |
| 2 | 말풍선 2종 | 사용자는 오른쪽·AI는 왼쪽(`Align`), 색은 `colorScheme`에서 꺼내 다크 모드 대응 |
| 3 | 입력창 | `TextField` + 전송 버튼, Enter로도 전송, `dispose()`에서 컨트롤러 정리 |
| 4 | 빈 상태 | `Stack`으로 목록 위에 "무엇이든 물어보세요" 표시 |
| 5 | 키보드 | `Scaffold` 기본 리사이즈 + `SafeArea`로 입력창이 가려지지 않음 |

추가로 AI가 답을 준비하는 동안 **점 3개가 위아래로 움직이는 "입력 중" 표시**를 넣었습니다.
응답이 1초를 넘으면 앱이 멈춘 것처럼 보이기 때문입니다.

### 실습 4 — 오류와 재시도

- **오류 상태:** `ChatMessage`에 `isError`, `retryText`를 추가했습니다.
- **실패 처리:** `_requestReply`가 `try / catch / finally`로 요청을 감쌉니다.
  실패하면 빨간 계열 오류 말풍선("응답을 받지 못했어요…")을 붙이고, `finally`에서 입력 중 표시를 끕니다.
- **다시 시도:** 오류 말풍선의 **다시 시도** 버튼을 누르면 오류 말풍선을 지우고 같은 질문을 다시 요청합니다.
- **화면 이탈 대비:** 응답이 돌아왔을 때 화면이 이미 닫혔으면 `mounted`를 확인해 `setState`를 건너뜁니다.

#### 오류 화면 직접 확인하기

1. 앱 오른쪽 위의 **와이파이 아이콘**을 눌러 오프라인(`wifi_off`)으로 바꿉니다.
2. 메시지를 보내면 1.5초 뒤 오류 말풍선이 나타납니다.
3. 와이파이 아이콘을 다시 눌러 온라인으로 돌린 뒤 **다시 시도**를 누르면 정상 응답이 붙습니다.

## 구조

```
lib/main.dart          ← 앱 전체 (ChatPage, _Bubble, _TypingIndicator)
test/widget_test.dart  ← 앱이 뜨고 목록·입력창이 보이는지 확인하는 스모크 테스트
```

| 위젯 / 함수 | 역할 |
|---|---|
| `ChatMessage` | 대화 한 줄 (`text`, `isUser`, `isError`, `retryText`) |
| `_fakeApi` | 1.5초 뒤 답을 주거나, 오프라인이면 예외를 던지는 가짜 서버 |
| `_requestReply` | 요청 → 성공/실패 처리 → 입력 중 표시 관리 |
| `_retry` | 오류 말풍선을 지우고 같은 질문을 다시 요청 |
| `_Bubble` | 사용자/AI/오류 말풍선 |
| `_TypingIndicator` | "입력 중" 점 애니메이션 (`AnimationController`) |

## 커밋 기록

단계마다 나눠 커밋했습니다. 전체 목록은 저장소의 **Commits** 페이지에서 볼 수 있습니다.

1. 실습 1 완성 — 말풍선·입력창·빈 상태·키보드(TODO 2~5)와 입력 중 애니메이션
2. 실습 4 ① — 오류 상태 모델과 가짜 서버 실패 처리
3. 실습 4 ② — 다시 시도 버튼
4. README 정리

## 출처

스타터: [xide-projext/yonsei_gai3008_w11_lab1_chat_ui](https://github.com/xide-projext/yonsei_gai3008_w11_lab1_chat_ui)
ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 응용모바일프로그래밍 교육자료
