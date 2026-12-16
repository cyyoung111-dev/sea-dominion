# 해양패권 Godot 시험판

기존 HTML/JS 게임은 변경하지 않는다. 이 디렉터리는 별도의 Godot 4.8 Stable / GDScript / Compatibility 시험판이다. 현재 시험판은 27개국·6개 시작 연도·202개 항구, 참가국 범위 및 난이도 선택, 월별 캠페인, 4종 목표, 항구 개발, 교역, 함대 이동·점령·보급·수리·편성·건조, 외교·정보·참모, 자동/직접 전투와 Godot 자체 저장·복구를 제공한다. 기존 HTML 저장 및 Supabase 연동은 아직 지원하지 않으며 운영판과 동등하지 않다.

## 자동 빌드
- `godot-prototype` 브랜치의 Godot 관련 변경 push 시 Actions에서 자동 실행.
- 공식 Godot 릴리스 및 일치하는 export templates 다운로드, SHA-256 검증.
- Headless 리소스 import, 실제 씬과 명령 버튼 smoke test, 전 국가·연도 및 기능 통합 시험, 단일 스레드 Web release export.
- Actions 실행 결과의 `sea-dominion-godot-web` artifact를 내려받아 압축을 풀고 HTTP 서버로 확인한다.
- 기존 Pages 배포나 Supabase, 저장 데이터에는 접근하지 않는다.

## 로컬 실행 (선택)
Godot 4.8 Stable 에디터가 있으면:
```sh
godot --path godot/sea-dominion --editor
godot --headless --path godot/sea-dominion --import
godot --headless --path godot/sea-dominion --quit-after 120 -- --smoke-test
godot --headless --path godot/sea-dominion --script res://scripts/tests/functional_suite.gd
```

Web artifact는 압축을 푼 디렉터리에서 `python3 -m http.server 8000` 실행 후 브라우저로 http://localhost:8000 접속. 파일을 직접 여는 방식은 지원되지 않는다.
