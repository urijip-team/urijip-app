# urijip-app

가족 안전 + 소통 앱 '우리집'의 모바일 앱입니다. 가족끼리 위치를 나누고, SOS를 보내고, 채팅·일정·사진·용돈을 함께 관리합니다.

> 개발 준비 중입니다. 프로젝트를 세팅하면 이 문서를 함께 채웁니다.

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

- Flutter
- Firebase Cloud Messaging (푸시 알림)
- STOMP over WebSocket (채팅·위치·SOS 실시간 수신)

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
