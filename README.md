# KokoaTalk 🍫

> KakaoTalk 클론 메신져 앱 — Flutter + GoLang + AWS Serverless

---

## 아키텍처 개요

```
┌─────────────────────────────────────────────────────────────────┐
│                        KokoaTalk                               │
│                                                                 │
│  Flutter App (Cross-platform)                                   │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐          │
│  │  채팅탭   │ │대화상대탭 │ │  발견탭   │ │내프로필탭 │         │
│  └────┬─────┘ └────┬─────┘ └────┬─────┘ └────┬─────┘         │
│       │            │             │             │                │
│  ┌────▼────────────▼─────────────▼─────────────▼────────────┐  │
│  │              Services Layer                               │  │
│  │  AuthService  │  ApiService  │  ChatService (UDP)         │  │
│  └───────┬───────┴──────┬───────┴──────┬────────────────────┘  │
└──────────┼──────────────┼──────────────┼──────────────────────┘
           │              │              │
           │     HTTPS    │         UDP (AES-256-CBC)
           │              │              │
  ┌────────▼──────────────▼────┐   ┌─────▼──────────────────────┐
  │  AWS API Gateway           │   │  GoLang UDP Chat Server     │
  │  (REST API)                │   │  :9000                      │
  │  ┌─────────────────────┐   │   │  ┌─────────────────────┐   │
  │  │  Lambda Functions   │   │   │  │  AES-256-CBC Encrypt │   │
  │  │  - /auth/register   │   │   │  │  HMAC-SHA256 Auth    │   │
  │  │  - /auth/login      │   │   │  │  Room Key Exchange   │   │
  │  │  - /auth/logout     │   │   │  │  Heartbeat/Presence  │   │
  │  │  - /users/*         │   │   │  └──────────┬──────────┘   │
  │  │  - /rooms/*         │   │   │             │               │
  │  │  - /posts/*         │   │   │  DynamoDB   │               │
  │  └──────────┬──────────┘   │   │  Persist    │               │
  └─────────────┼──────────────┘   └─────────────┼───────────────┘
                │                                │
  ┌─────────────▼────────────────────────────────▼───────────────┐
  │                    AWS DynamoDB                               │
  │  kokoa-users  │  kokoa-chat-rooms  │  kokoa-messages  │  kokoa-posts │
  └───────────────────────────────────────────────────────────────┘
```

---

## 프로젝트 구조

```
cacaotalk/
├── flutter_app/          # Flutter 프론트엔드 (모든 플랫폼)
│   ├── lib/
│   │   ├── main.dart               # 앱 진입점
│   │   ├── app.dart                # MaterialApp 설정
│   │   ├── config/
│   │   │   ├── theme.dart          # KokoaTalk 테마 (노란색 계열)
│   │   │   └── constants.dart      # API URL, 서버 주소 등
│   │   ├── models/
│   │   │   ├── user.dart
│   │   │   ├── message.dart
│   │   │   ├── chat_room.dart
│   │   │   └── post.dart
│   │   ├── screens/
│   │   │   ├── home_screen.dart    # 4탭 네비게이션
│   │   │   ├── auth/               # 로그인/회원가입
│   │   │   ├── chat/               # 채팅 탭 + 채팅방
│   │   │   ├── contacts/           # 대화상대 탭
│   │   │   ├── discover/           # 발견 탭
│   │   │   └── profile/            # 내 프로필 탭
│   │   ├── services/
│   │   │   ├── api_service.dart    # HTTP REST (Dio)
│   │   │   ├── auth_service.dart   # JWT 인증
│   │   │   └── chat_service.dart   # UDP 암호화 채팅
│   │   └── widgets/
│   │       └── chat_bubble.dart    # 채팅 말풍선
│   └── pubspec.yaml
│
├── chat_server/          # GoLang UDP 채팅 서버
│   ├── main.go                     # 서버 진입점
│   ├── server/
│   │   ├── server.go               # UDP 서버, 클라이언트 관리
│   │   └── handler.go              # 패킷 처리 로직
│   ├── encryption/
│   │   └── crypto.go               # AES-256-CBC + HMAC-SHA256
│   ├── models/
│   │   └── message.go              # 데이터 모델
│   ├── config/
│   │   └── config.go               # 환경 설정
│   └── go.mod
│
└── backend/              # AWS Serverless (Lambda + DynamoDB)
    ├── serverless.yml              # Infrastructure as Code
    ├── package.json
    ├── layers/common/nodejs/
    │   └── utils.js                # 공통 유틸리티 (DynamoDB, JWT, HTTP)
    └── functions/
        ├── auth/                   # register, login, logout, refresh, authorizer
        ├── users/                  # getMe, updateMe, search, getById
        ├── rooms/                  # create, list, get, delete, messages
        └── posts/                  # create, list, like
```

---

## 4개 탭 상세

### 1. 채팅탭 💬
- 채팅 중인 전체 채팅룸 리스트
- 미읽음 카운트 배지 (빨간 원)
- 상단 고정, 알림 끄기, 나가기 옵션
- 채팅방 클릭 → 채팅 화면 (KakaoTalk 스타일 말풍선 UI)
- 메시지 전송 상태 표시 (전송중/전송/수신/읽음)

### 2. 대화상대탭 👥
- 초성/알파벳별 그룹 친구 목록
- 최상단: 친구 추가, 그룹 채팅, QR 코드, 추천 친구 숏컷
- 온라인 상태 표시 (초록 점)
- 친구 프로필 바텀시트 (채팅, 음성, 영상, 더보기)

### 3. 발견탭 🔭
- 상단 메뉴: 라이브, 음악, 쇼핑, 게임, 뉴스, 영상, 음식
- 피드 탭: 팔로워 포스팅, 좋아요, 댓글
- 라이브 탭: 실시간 스트리밍 카드 그리드
- 음악 탭: 현재 재생 위젯, 인기 차트

### 4. 내프로필탭 👤
- 프로필 사진, 표시 이름, 상태 메시지
- 나와의 채팅, 프로필 편집, QR 코드
- 코코아페이 (페이, 선물, 쇼핑, 송금)
- 즐겨찾기
- 설정 (계정, 채팅, 알림, 보안, 테마 등)

---

## UDP 채팅 프로토콜

```
KokoaTalk UDP Packet Format:
[2 bytes]  Magic: 0x4B 0x4B ("KK")
[1 byte]   Version: 1
[1 byte]   PacketType
           0x01 = 메시지
           0x02 = ACK
           0x03 = 하트비트 (30초 간격)
           0x04 = 채팅방 입장
           0x05 = 채팅방 퇴장
           0x06 = 키 교환
[4 bytes]  Sequence Number (big-endian uint32)
[16 bytes] AES-256 IV (매 패킷마다 새로 생성)
[32 bytes] HMAC-SHA256 서명
[N bytes]  AES-256-CBC 암호화 JSON 페이로드
```

**보안 특징:**
- 채팅방별 독립 AES-256 키 생성 (`crypto/rand`)
- HMAC-SHA256으로 패킷 무결성 검증
- HMAC 키는 암호화 키에서 파생하여 키 재사용 방지
- PKCS7 패딩

---

## AWS DynamoDB 테이블 설계

| 테이블 | PK | GSI |
|--------|-----|-----|
| kokoa-users | `id` | `phone-index`, `username-index` |
| kokoa-chat-rooms | `id` | `userId-index` |
| kokoa-messages | `id` | `roomId-createdAt-index` |
| kokoa-posts | `id` | `authorId-createdAt-index` |

---

## 배포

### Flutter 앱
```bash
cd flutter_app
flutter pub get
flutter run              # 개발
flutter build apk        # Android
flutter build ios        # iOS
flutter build web        # Web
```

### GoLang 채팅 서버
```bash
cd chat_server
go mod download
go build -o chat-server .
./chat-server -addr :9000 -region ap-northeast-2
```

### AWS Serverless 백엔드
```bash
cd backend
npm install
serverless deploy --stage dev
```

### 환경 설정
`flutter_app/lib/config/constants.dart` 수정:
- `baseApiUrl`: AWS API Gateway URL
- `chatServerHost`: GoLang 서버 호스트
- `chatServerPort`: UDP 포트 (기본 9000)

---

## 기술 스택

| 레이어 | 기술 |
|--------|------|
| 프론트엔드 | Flutter 3.x (iOS/Android/Web/Windows/macOS) |
| 채팅 서버 | GoLang 1.21 + UDP + AES-256-CBC + HMAC-SHA256 |
| API 서버 | AWS Lambda (Node.js 18) + API Gateway REST |
| 데이터베이스 | AWS DynamoDB (PAY_PER_REQUEST) |
| 인증 | JWT (jsonwebtoken) + bcryptjs (12 rounds) |
| 상태 관리 | Provider + ChangeNotifier |
| HTTP 클라이언트 | Dio |
| 로컬 스토리지 | SharedPreferences + flutter_secure_storage |
