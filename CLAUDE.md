# 롤가다 사이트 — 작업 안내

https://lolgada.netlify.app · 롤 내전 커뮤니티 사이트 (시즌 내전 기록·통계 + 팀 대항전).
운영자와는 한국어로 대화한다. 운영자는 개발자가 아니니 결과를 쉬운 말로 설명한다.

## 꼭 지킬 규칙
- **배포(=main에 push)는 매번 운영자에게 허락받고 한다.** main에 push하면 Netlify가 바로 실제 사이트에 배포한다. 한 번 허락이 다음 배포까지 이어지지 않는다.
- 운영진 PIN·비밀번호·API 키·토큰은 대신 입력하지 않는다. PIN이 필요하면 운영자가 직접 넣는다.
- 커밋 작성자는 저장소 설정의 `MINTAX98` 그대로 쓴다. 운영자 개인 이메일을 쓰지 않는다.
- 커밋 메시지 끝: `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`
- 디스코드 웹훅 같은 비밀값은 Netlify 환경변수에만. 채팅·클라이언트 코드에 넣지 않는다.
- 사이트에 운영자 전화번호는 넣지 않는다. 입금 계좌(카카오뱅크 79795290691 이용성)는 운영자 요청으로 팀 대항전 규정에 표시 중.

## 구조
- 배포 폴더는 `public/` 뿐 (`netlify.toml`). 저장소 루트의 `index.html`·`games.js`·`draft.js`·`board.js`는 예전 업로드본이라 **쓰지 않는다 — 고치지 말 것**.
- 프레임워크 없는 단일 페이지 앱.
  - `public/index.html` — 전역 상태 `S`, 화면 상태 `UI`, `render()`, `commit()`(운영진 저장), `canEdit()/isAdmin()`, `modal()/ask()/toast()`, 이벤트 맵 `ACT`(클릭)·`CHG`·`INP`, Firebase 핸들 `fb`. 팀 대항전·공지·설정 화면.
  - `public/members.js` — 👥 멤버 탭 (티어·1~5지망·불가 포지션).
  - `public/games.js` — 경기 기록·통계, 멤버 roster 동기화.
  - `public/draft.js` — 🎲 팀 뽑기.
  - `netlify/functions/extract.mjs` — 결과 스크린샷 판독(Claude API), `lps-daily.mjs` — 매일 승률 갱신.
- 데이터: Firestore 프로젝트 `lolgada2-2c086` (무료 Spark 요금제). 규칙이 `allow read, write: if true`라 편집 권한은 클라이언트 PIN 확인뿐이다.
  - 메인 상태: `lolgadaCenter/season4` 문서 `{json, by, at}` (팀 대항전 전체). `normalize()`가 버전(`v`, 현재 6)별로 옛 데이터를 맞춘다.
  - 팀 대항전 시즌: `S.ts = {cur:'s2', list, arch}`. 마감 시즌은 `arch`에 `AF` 필드만 보관, `inView()`로 그 시즌을 볼 때 S를 잠시 바꿔 끼운다.
  - 멤버 탭의 티어·포지션은 `syncRoster()`가 render 때 팀 대항전 참가자(`S.players`)에 덮어씌운다.
  - 공지사항 글 `lolgadaCenter/notice_posts/posts`(운영진만), 게시판 `lolgadaCenter/notice_board/posts`(누구나).
  - 팀 등록은 누구나 가능 — `rgsave`가 서버 최신 문서에 트랜잭션으로 팀만 추가한다(팀원 중복이면 거절). 수정·삭제는 운영진.

## 팀 대항전 점수 (시즌2)
- 출전 점수 = (티어점수 + 운영진 보정) × 주포지션 보정, **소수점 둘째 자리부터 버림** (`t1()`, `pScore()`, `totalBase()`).
- 티어점수: 마스터 1200LP+ 9 · 800~1199 8 · 400~799 7 · 0~399 6 · 다이아 4 · 에메랄드 3 · 플래티넘 2 · 골드 이하 1.
- 주포지션 보정 `S.posB`: 주 정글이 정글 출전 ×1.2, 주 미드가 미드 출전 ×1.1, 주 서폿은 어느 자리든 ×0.9.
- 운영진 보정: 선수별 `p.ex`, 0.5점 단위, ±5.
- 팀 총점 = 5명 합. 캡 `S.cap` 0 = 미정(검사 안 함). 2026-11-30 기준 아직 미정.

## 로컬 테스트
- node·python이 없을 수 있다. `tools/serve.ps1`로 `public/`을 띄운다 (포트 8787). `.claude/launch.json` 예:
  `{"version":"0.0.1","configurations":[{"name":"lolgada-dev","runtimeExecutable":"powershell.exe","runtimeArgs":["-NoProfile","-ExecutionPolicy","Bypass","-File","tools/serve.ps1"],"port":8787}]}`
- ⚠️ localhost에서도 **메인 상태(`season4`)와 일반내전 문서(`season4_casual`)는 실제 데이터**를 읽고 쓴다. 테스트 전에 브라우저 콘솔에서 저장을 막는다:
  `queuePush=()=>{};pushNow=async()=>{};queuePushC=()=>{}` (페이지를 새로고침하면 다시 막아야 함)
- 운영진 화면 흉내: `S.pinHash=S.pinHash||'t';UI.admin=true;render()` — 저장을 막은 뒤에만.
- localhost에서는 경기 기록·roster·팀 뽑기·게시판·공지사항이 `_dev` 컬렉션을 쓴다 (실제 데이터와 분리).
- 실제 저장 흐름(트랜잭션 등)을 시험할 땐 임시 문서(예: `lolgadaCenter/season4_regtest_dev`)에 `fb.ref`를 잠깐 바꿔 끼우고, 끝나면 지우고 원래대로 돌린다.

## 배포 절차 (허락받은 뒤)
1. `git add <바꾼 파일>` → 커밋 → `git push origin main`
2. 1분쯤 뒤 실제 사이트 HTML에 새 코드가 들어갔는지 확인하고, 바뀐 화면을 실제 사이트에서 읽기만 해서 확인한다.
3. 운영자에게 "운영진 화면은 새로고침해야 반영"이라고 알려 준다.

## 남은 일 (2026-11-30 기준)
- 팀 총점 캡 결정: 전원 25명·5팀이면 균형 팀 평균 약 28 → 캡 29, 상위 20명·4팀이면 평균 약 32 → 캡 33. 운영자는 참가자 확정 뒤 "참가자 점수 합 ÷ 팀 수 + 1" 방식을 검토 중.
- 마스터 구간 개편 때 자동 이동한 6명 티어 재확인: 부엉부엉, 순한 양머리, 뭉실몽쉘, 정신병자, 아이린 (옛 200~499 → 0~399), 그저희망 (옛 1000+ → 1200+).
- 아이디어: 팀 구성에서 팀 이름이 비어 있으면 "팀 이름을 입력해 주세요" 안내 (지금은 버튼만 회색).
- 공지사항 글은 아직 수정 기능 없음 (삭제 후 다시 쓰기).
