# 해양패권 Godot 시험판

기존 HTML/JS 게임은 변경하지 않는다. 이 디렉터리는 별도의 Godot 4.8 Stable / GDScript / Compatibility 시험판이다. 현재 시험판은 27개국·6개 시작 연도·202개 항구, 참가국 범위 및 난이도 선택, 월별 캠페인, 4종 목표, 항구 개발, 교역, 함대 이동·점령·보급·수리·편성·건조, 외교·정보·참모, 자동/직접 전투와 Godot 자체 저장·복구를 제공한다. 기존 HTML 저장은 읽지 않으며, 독립 Supabase 저장 클라이언트는 서버 스키마 설치 후 사용 가능하다. 기존 운영판과 기능이 완전히 동등하지는 않다.

## 자동 빌드
- `godot-prototype` 브랜치의 Godot 관련 변경 push 시 Actions에서 자동 실행.
- 공식 Godot 릴리스 및 일치하는 export templates 다운로드, SHA-256 검증.
- Headless 리소스 import, 실제 씬과 명령 버튼 smoke test, 전 국가·연도 및 기능 통합 시험, 단일 스레드 Web release export.
- Actions 실행 결과의 `sea-dominion-godot-web` artifact를 내려받아 압축을 풀고 HTTP 서버로 확인한다.
- 검증 후 main의 godot/ 배포 파일만 갱신한다. 기존 웹 루트 및 Supabase 저장 데이터에는 접근하지 않는다.

## 로컬 실행 (선택)
Godot 4.8 Stable 에디터가 있으면:
```sh
godot --path godot/sea-dominion --editor
godot --headless --path godot/sea-dominion --import
godot --headless --path godot/sea-dominion --quit-after 120 -- --smoke-test
godot --headless --path godot/sea-dominion --script res://scripts/tests/functional_suite.gd
```

Web artifact는 압축을 푼 디렉터리에서 `python3 -m http.server 8000` 실행 후 브라우저로 http://localhost:8000 접속. 파일을 직접 여는 방식은 지원되지 않는다.

## 독립 배포 및 클라우드
- Godot 시험판의 공개 경로: https://cyyoung111-dev.github.io/sea-dominion/godot/ (빌드·Pages 배포 성공 후 사용).
- 검증을 통과한 Web 패키지만 main의 godot/ 하위에 복사한다. 기존 웹 루트의 파일은 변경하지 않는다. GITHUB_TOKEN push가 Pages를 기동하지 않는 경우 별도 정상 Pages 빌드가 필요하다.
- Supabase의 기존 계정 인증을 재사용하되 저장은 별도 sea_godot_campaigns 테이블과 sea_godot_save 함수만 사용한다.
- 서버 관리자가 cloud-godot-schema.sql을 SQL Editor에서 1회 실행해야 한다. 기존 웹 저장은 읽거나 변경하지 않는다.
- 클라우드는 수동 로그인·업로드·불러오기를 사용하며 revision 불일치 시 덮어쓰기 금지. 인증 정보는 메모리에만 유지한다.
- 대체역사 정보 작전은 캠페인 시작에서 허용한 경우에만 사용 가능하며 실제 역사 모드와 분리된다.

## 추가 이식
- 함대별 승조원 경험·사기·피로, 훈련·휴식 비용 및 턴 제한, 전투력 반영. 기존 Godot 저장은 선택적 필드로 호환.
- 첫 라운드의 균형/탐색/공격/방어 방침. 기존 웹의 탐지 개념은 Godot 격자 사거리로 조정.
- 해역별 국가 선택, 지도/작전 메뉴 빠른 이동, 전투 버튼 개선.
- 함종 도해, 항만 수준별 도해, 참모 승진 계급장 도해. 기존 두 삽화를 유지하며 실제 역사 인물 초상과 혼동하지 않도록 표기.
- 미완료: 기존 웹의 전체 세부 기능·역사 사진 아카이브 대조 및 실기기 검증, Supabase 서버 실제 설치/인증/왕복 검증.

## 경제·외교 추가 이식
- 교역 계약 중지/재개, 균형·장기·재정 안정 비축 정책 및 예비자금, 계약 상한 표시.
- 항만 피해 복구, 신규 휴전 6턴 및 만료 3턴 이내 연장. 이전 저장의 미기록 휴전 만료일은 생성하지 않는다.
- 실제 턴 정산의 전후 자원·함대·항구 변화 최근 12턴 저장 및 기록 탭 표시. 기존 저장은 누락 기록을 추정하지 않는다.
