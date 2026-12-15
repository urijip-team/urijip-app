# urijip-app

가족 안전 + 소통 앱 '우리집'의 모바일 앱입니다. 가족끼리 위치를 나누고, SOS를 보내고, 채팅·일정·사진·용돈을 함께 관리합니다.

## 주요 기능

| 기능 | 설명 |
| --- | --- |
| 회원 | 회원가입, 로그인, 프로필, 알림 설정 |
| 가족 그룹 | 초대 코드로 가족 만들기·참여, 방장 위임, 나가기 |
| 위치 공유 | 가족의 실시간 위치, 등록한 장소에 도착·출발하면 알림 |
| SOS | 버튼 하나로 가족 모두에게 긴급 알림 |
| 채팅 | 가족 단체 채팅, 사진 전송, 읽음 표시 |
| 캘린더 | 가족 일정과 할 일 |
| 앨범 | 가족 사진 앨범과 댓글 |
| 용돈 요청 | 자녀가 요청하고 보호자가 완료·거절 |
| 신고·문의·공지 | 신고와 문의 보내기, 공지 보기 |

## 기술 스택

| 기술 | 용도 |
| --- | --- |
| Flutter 3.50 (Dart 3.14) | 앱 (Android, iOS) |
| Riverpod | 상태 관리 |
| go_router | 화면 이동, 로그인 여부에 따른 이동 |
| dio | HTTP 요청 (토큰 자동 첨부, 만료 시 재발급) |
| flutter_secure_storage | 토큰 저장 (iOS Keychain, Android Keystore) |
| flutter_lints | 정적 분석 |
| GitHub Actions | PR마다 형식·분석·테스트 |

붙일 예정: Firebase Cloud Messaging(푸시 알림), STOMP over WebSocket(채팅·위치·SOS 실시간 수신)

## 시작하기

준비물은 Flutter 3.50과 Android Studio(또는 Xcode)입니다. 서버([urijip-server](https://github.com/urijip-team/urijip-server))를 로컬에서 함께 띄워 둡니다.

```bash
git clone https://github.com/urijip-team/urijip-app.git
cd urijip-app
flutter pub get
flutter run                                                  # iOS 시뮬레이터 (서버 http://localhost:8080)
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080  # 안드로이드 에뮬레이터
```

실제 기기에서는 내 컴퓨터의 IP를 `API_BASE_URL`로 줍니다.

| 명령 | 내용 |
| --- | --- |
| `flutter analyze` | 정적 분석 |
| `flutter test` | 테스트 |
| `dart format lib test` | 코드 형식 맞추기 |

## 폴더 구조

```
lib/
├── main.dart, app.dart
├── core/
│   ├── config/      # 서버 주소(--dart-define)
│   ├── network/     # ApiClient, ApiException, AuthInterceptor(토큰 첨부·재발급)
│   ├── storage/     # TokenStorage
│   ├── router/      # go_router 설정, 로그인 여부에 따른 이동
│   └── providers.dart
└── features/        # 기능마다 data(API) / application(상태) / presentation(화면)
    ├── album/       # 앨범 탭: 앨범, 사진 올리기, 댓글
    ├── auth/        # 로그인, 회원가입, 로그아웃
    ├── calendar/    # 캘린더 탭: 달력, 일정·생일, 할 일
    ├── chat/        # 채팅 탭: STOMP 실시간 연결, 읽음, 사진 보내기
    ├── family/      # 가족 만들기·참여, 우리 가족(초대 코드, 멤버, 내 호칭)
    ├── notice/      # 공지사항
    ├── inquiry/     # 1:1 문의
    ├── profile/     # 내 프로필, 회원 탈퇴
    ├── settings/    # 알림 설정
    └── home/        # 하단 탭, 더보기
```

- 서버를 부를 때는 `ApiClient`를 씁니다. 응답의 `data`만 돌려주고, 실패하면 `ApiException`(`code`, `message`, `statusCode`)을 던집니다.
- Access 토큰이 만료되면(`TOKEN_EXPIRED`) 자동으로 재발급받아 다시 보냅니다. 재발급이 거절되면 로그인 화면으로 돌아갑니다.
- 화면 이동은 `core/router/app_router.dart`의 `appRedirect`가 정합니다. 로그인하지 않았으면 `/login`, 가족이 없으면 `/family-setup`, 둘 다 되면 하단 탭으로 갑니다.
- 화면 테스트에서는 저장소(`xxxRepositoryProvider`)를 가짜로 바꿉니다. 하단 탭까지 가는 테스트는 `test/helpers/fake_family_repository.dart`의 `FakeFamilyRepository`로 가족이 있는 상태를 만듭니다. 더보기의 화면은 `test/helpers/pump_app.dart`의 `openMoreMenu`로 엽니다.
- go_router는 아래 경로로 갈 때 넘긴 `extra`를 위 경로의 화면에도 넘깁니다. 위 경로의 화면은 `extra`를 읽지 않습니다(예: 앨범 이름은 앨범 목록에서 찾음).
- 채팅은 `API_BASE_URL`의 `/ws`로 STOMP 연결합니다(`http`→`ws`, `https`→`wss`). 끊기면 3초 뒤 최근 메시지를 REST로 다시 불러와(토큰도 이때 갱신) 놓친 메시지를 채우고 다시 잇습니다.
- 내 회원 id는 로그인 응답에서, 앱을 다시 켠 경우에는 Access 토큰의 `sub`에서 읽습니다(`myUserIdProvider`).
- 하단 탭 중 지도는 아직 `PlaceholderScreen`입니다. 탭을 만들면 `app_router.dart`의 `_tabRoutes`에 화면을 넣습니다. 기능을 만들 때 `features/`에 폴더를 만들고 `core/router/app_router.dart`에서 바꿉니다.

## 서버 연동

API는 [urijip-server](https://github.com/urijip-team/urijip-server)가 제공합니다. 서버를 로컬에서 띄우면 <http://localhost:8080/swagger-ui.html>에서 API 문서를 볼 수 있습니다.

### REST

- 앱 API는 `/api/...`입니다.
- 로그인하면 Access 토큰(30분)과 Refresh 토큰(14일)을 받습니다. 요청마다 `Authorization: Bearer <Access 토큰>` 헤더를 붙이고, 만료되면 Refresh 토큰으로 다시 발급받습니다.
- 모든 응답은 같은 형식입니다. 실패하면 `error.code`로 원인을 구분합니다.

```json
{ "success": true, "data": { }, "error": null }
{ "success": false, "data": null, "error": { "code": "FAMILY_NOT_MEMBER", "message": "해당 가족의 멤버가 아닙니다." } }
```

### 실시간 (WebSocket · STOMP)

`/ws`로 연결하고, CONNECT 프레임에 `Authorization: Bearer <Access 토큰>` 헤더를 넣습니다. 하트비트는 10초입니다.

| 방향 | 경로 | 내용 |
| --- | --- | --- |
| 보내기 | `/pub/chat` | 채팅 메시지 |
| 보내기 | `/pub/chat/read` | 채팅 읽음 |
| 보내기 | `/pub/location` | 내 위치 |
| 구독 | `/sub/family/{familyId}/chat` | 새 채팅 메시지 |
| 구독 | `/sub/family/{familyId}/read` | 가족의 읽음 위치 |
| 구독 | `/sub/family/{familyId}/location` | 가족의 위치 |
| 구독 | `/sub/family/{familyId}/sos` | SOS |

연결이나 구독이 거절되면 ERROR 프레임의 `message` 헤더에 에러 코드(`INVALID_TOKEN`, `FAMILY_NOT_MEMBER` 등)가 옵니다.

### 푸시 알림

로그인 후 FCM 기기 토큰을 서버에 등록하면 푸시를 받습니다. 앱은 `data.type`을 보고 열 화면을 고릅니다.

| `data.type` | 언제 |
| --- | --- |
| `SOS` | 가족이 SOS를 보냈을 때 |
| `CHAT` | 앱이 꺼져 있을 때 새 채팅 |
| `PLACE` | 가족이 등록한 장소에 도착·출발했을 때 |
| `SCHEDULE` | 일정 전날 20시, 당일 8시 |
| `ALLOWANCE` | 용돈 요청·완료·거절 |
| `INQUIRY` | 문의에 답변이 달렸을 때 |
| `NOTICE` | 공지 |

## 작업 방식

- `main`에 직접 커밋하지 않습니다. 작업마다 `<type>/<짧은-영문-이름>` 브랜치를 만들고 PR로 합칩니다.
- 커밋 메시지와 PR 제목은 `<type>: <한국어 설명>` 형식입니다. type은 `feat`, `fix`, `refactor`, `test`, `docs`, `chore` 중 하나입니다.
- 기능, API, 화면은 노션 기획서(기능명세서, API 명세서)를 따릅니다.
