# 해양패권 Godot 시험판

기존 HTML/JS 게임은 변경하지 않는다. 이 디렉터리는 별도의 Godot 4.8 Stable / GDScript / Compatibility 시험판이다. 현재 씬은 엔진 및 턴 버튼 검증용이며 기존 게임 기능이나 저장 데이터를 이식한 상태가 아니다.

## 자동 빌드
- `godot-prototype` 브랜치의 Godot 관련 변경 push 시 Actions에서 자동 실행.
- 공식 Godot 릴리스 및 일치하는 export templates 다운로드, SHA-256 검증.
- Headless 리소스 import, 실제 씬 초기화 및 턴 버튼 smoke test, 단일 스레드 Web release export.
- Actions 실행 결과의 `sea-dominion-godot-web` artifact를 내려받아 압축을 풀고 HTTP 서버로 확인한다.
- 기존 Pages 배포나 Supabase, 저장 데이터에는 접근하지 않는다.

## 로컬 실행 (선택)
Godot 4.8 Stable 에디터가 있으면:
```sh
godot --path godot/sea-dominion --editor
godot --headless --path godot/sea-dominion --import
godot --headless --path godot/sea-dominion --quit-after 120 -- --smoke-test
```

Web artifact는 압축을 푼 디렉터리에서 `python3 -m http.server 8000` 실행 후 브라우저로 http://localhost:8000 접속. 파일을 직접 여는 방식은 지원되지 않는다.
