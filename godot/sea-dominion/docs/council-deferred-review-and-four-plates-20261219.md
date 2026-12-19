# 보류 안건 재검토 비교와 삽화 후보 (12/19)
기준: b1eb87c48a634e481f5c4c7dd27e9574250b1696 (#222·#223 공개판). 이 문서는 변경 기준과 사료 출처를 기록한다.

## 재현
영국 1939, 포츠머스→리버풀, 360px 로컬 헤드리스. 1턴에 회의 등록 후 2턴 진입. 비교가 잘 드러나도록 현재 보급 68%, 석유 4,200톤을 격리 데이터에 입력. 기존 카드는 등록값과 현재값(100→68%, 4,500→4,200t)을 라벨 없이 보여 주지만 이동 직후 값(58%, 4,000t)은 '새 조건으로 다시 토론'을 누르기 전 나오지 않음. 기존 이동 준비도와 비용으로 계산한 58%, 4,000t를 격리 복사본에서 실제 명령과 일치 확인. 원래 세션의 읽기 동작은 저장 스냅샷 변경 없음.
석유 100톤이면 실제 '석유 부족', 보급 5%면 '보급 10% 미만'과 적법한 현 위치 선보급 안이 표시되며 이동이 가능하다고 표시하지 않는다.

## 변경 범위
카드에 등록 때, 현재(보류하면 유지), 이동 직후 예상 행을 분리. 기존 값과 이동 준비도 및 비용을 사용하고 막힌 경우 이동 후 숫자는 숨긴다. 출발지·도착지의 현재 공개 조건상 기존 계산에 잡힌 경계 우려가 있을 때만 말해 준다. 기존 선보급·토론·명령 확인·대안 선택·재검증은 유지. 저장 형식, 자원 차감, AI, 정규와 체험 규칙은 변경하지 않는다.

## 삽화 출처
- **Lionel Wells (인물, 500×625)** — 영국 해군 공식 사진가 F. A. Hudson, [IWM A 20918](https://commons.wikimedia.org/wiki/File:The_Royal_Navy_during_the_Second_World_War_A20918.jpg), 스캐퍼플로의 인물 사진 중 왼쪽 제독(오른쪽 부사관은 제외). 원본 3309×2480 육안 확인. Commons 왕실 저작권 만료 표기 및 IWM 비상업 안내의 차이는 원본 재사용 허가로 단정하지 않는다. 인물 외형만 참고한 다른 자세·배경의 그림, 기록사진 미수록.
- **RFA Abbeydale (함정, 650×406)** — [Historical RFA 함정별 기록](https://www.historicalrfa.org/rfa-abbeydale), 대상 함정 원본 사본 500×315 육안 확인. 1937년 취역과 사진 촬영연도는 별개이며 해당 사진 촬영일·재배포 조건은 미확인. 대략적인 상부 구조만 참고한 새로운 민간형 유조선 외관 장면, 기록사진 미수록.
- **마르세유 구항 (항구 상세, 700×438)** — Agence Rol, 1927-04-24, 프랑스 국립도서관 EI-13 (1425) / [Gallica btv1b53178742m](https://gallica.bnf.fr/ark:/12148/btv1b53178742m) / [소장 사진 사본](https://commons.wikimedia.org/wiki/File:Marseille,_24-4-27_(le_Vieux-Port_et_ses_bateaux_avec_vue_sur_le_pont_transbordeur,_et_la_foule_lors_de_la_visite_pr%C3%A9sidentielle)_-_btv1b53178742m.jpg). 8668×6226 사본 확인, 구항·운반교는 1927년 장면의 참고이고 1940년대 실측이나 지도 교체가 아니다. 기존 기본·확장 그림 보존, 기록사진 미수록.

반영시 기존 엄격 출처 검사: Abbeydale 키는 영문 공백 포함 `ukRFA Abbeydale`, 갤러리와 `named_ship_has_reference`의 정확 일치 URL `https://www.historicalrfa.org/rfa-abbeydale`을 함께 반영하고 원본 archive dictionary에는 추가하지 않는다. Wells key는 `Lionel Wells`. 마르세유 키는 `마르세유`이며 기존 창작 항구 그림 `marseille`과 기존 확장·피해 표시 보존.

- **하브만덴 (함정, 650×406)** — 덴마크 해군박물관 Orlogsmuseet 사료를 게재한 [Navalhistory.dk 하브만덴 기록](https://www.navalhistory.dk/Danish/Skibene/H/Havmanden%281938%29.htm) 및 첫 사진(445×282, SHA-256 f18209898e903acecaacc1a04dfc4f225bfea0f6880be45f05a3c2ac19e7e9ed). 1938년 취역과 촬영일은 구별한다. 1943년 침몰 사진은 참고로 혼용하지 않음. 물 위 저상 외형을 참고한 새 물가 삽화로, 선체 설계 도해가 아님. 원본 재사용 허가 미확인이므로 원본 게임 미수록. `dkHavmanden`도 해당 URL만 출처 정확 일치 목록에 추가할 수 있다.
- 보류: [제럴드 디킨스 NPG x89030](https://www.npg.org.uk/collections/search/portrait/mw100600/Sir-Gerald-Charles-Dickens) 소장 기록 및 Elliott & Fry 초상 확인. 전체 파일 직접 응답 403, 정확한 촬영시기 미확인. 그림 묶음에서 제외.
