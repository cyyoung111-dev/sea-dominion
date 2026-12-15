# Historical reference policy

The campaign selector displays year subtitles, January context and later events separately. The guided historical mode displays the actual game matrix for selected participants; no new rules, historical borders, ship statistics or save fields are introduced. Existing year options are preserved.

Sources: USHMM WWII timeline, National Army Museum WWII overview, Naval Encyclopedia (secondary), NHHC DANFS and photo archives, University of Minnesota Historical National Boundaries. See links in the game.

Next: independently verify each date-specific boundary, flag, ship and person record, source URL, attribution and license. Do not copy third-party illustrations or treat in-game ship stats as historical fact. No automatic territorial transfer is introduced by this change.

## January port-control reference

16 named game ports, four supported start years (1939/1941/1943/1944), verified against NHHC, Australian War Memorial and US diplomatic records. Each entry has a source link and distinguishes administrative control or military occupation from sovereignty. The map uses existing game coastlines and coordinates. The historical reference layer uses the same records; no campaign ownership is changed. No claim of a complete historical border map.

- wake: https://www.history.navy.mil/browse-by-topic/wars-conflicts-and-operations/world-war-ii/1941/philippines/defenders-of-wake.html
- early: https://www.history.navy.mil/content/history/nhhc/research/library/online-reading-room/title-list-alphabetically/e/early-raids-pacific-ocean.html
- rabaul: https://www.awm.gov.au/articles/blog/fallofrabaul
- gilbert: https://www.history.navy.mil/research/library/online-reading-room/title-list-alphabetically/b/building-the-navys-bases/buidling-navys-bases-vol-2-chapter-26.html
- saipan: https://www.history.navy.mil/browse-by-topic/wars-conflicts-and-operations/world-war-ii/1944/saipan.html
- kwaj: https://www.history.navy.mil/research/library/online-reading-room/title-list-alphabetically/a/the-assault-on-kwajalein-and-majuro-part-one.html
- europe: https://history.state.gov/historicaldocuments/frus1940v01/d104
- papua: https://www.awm.gov.au/papua-campaign/timeline
- solomons: https://www.history.navy.mil/content/history/nhhc/browse-by-topic/wars-conflicts-and-operations/world-war-ii/1942/guadalcanal/naval-battle-of-guadalcanal/guadalcanal-historical-summary.html

## East and South Asian reference expansion

Adds eight records (24 records total; 17 existing game ports and 7 reference-only locations). Hong Kong changes UK to Japan after December 1941; Macau retains Portuguese neutral administration without adding Portugal to the playable nations. Bombay already exists. Karachi, Calcutta, Madras, Cochin and Visakhapatnam are historical reference-only markers, not naval movement destinations. Cochin has complex princely-state/colonial jurisdiction. Added India and Hong Kong/Macau regional zoom; no change to 154 operational ports or save structure. Operational expansion requires coordinated port-count and save migration work, including economy arrays, selection and campaign goals.

- hongkong: https://www.grs.gov.hk/ws/online/80VWR/en/sec1/index.html
- macau: https://www.cambridge.org/core/books/abs/neutrality-and-collaboration-in-south-china/last-lone-island/F137872583BBED1807D7273EB3A69192
- india: https://indiannavy.gov.in/content/genesis-indian-navy?language=en
- karachi: https://indiannavy.gov.in/sites/default/files/Under%20_Two_Ensigns_The_Indian_Navy_1945-1950.pdf#page=50
- madras: https://www.chennaiport.gov.in/profile-history
- cochin: https://cochinport.gov.in/historytimeline/ZW4~ZIp34I8-
- vizag: https://teluguhistory.org/en/places/visakhapatnam/

## Selective strategic geography expansion

Adds eight references only (32 total), chosen for distinct historical role: Jinhae naval base, Busan port, Takao in colonial Taiwan, Rangoon and Port Blair (control changes in 1942), Trincomalee (Eastern Fleet), Suez and Panama canal zones. Suez is Egyptian territory with British defense obligations, not a UK colony. The Panama entry refers to the then US-administered canal zone, not the entire country. Korean and Taiwanese references describe colonial control, not legitimate sovereignty. Reference-only locations do not change operational ports or enable new combat, movement or trade. Defer other candidate ports unless needed for campaign balance.

- jinhae: https://archive.much.go.kr/data/01/folderView.do?jobdirSeq=1013
- busan: https://www.busan.go.kr/historyoccu
- takao: https://www.govinfo.gov/content/pkg/GOVPUB-N27-931f8e10a666c59829c4d0bad0d8db8c/html/GOVPUB-N27-931f8e10a666c59829c4d0bad0d8db8c.htm
- rangoon: https://www.nam.ac.uk/explore/battle-imphal
- trinco: https://ccf.gov.lk/heritage-sites/trincomalee-fort/
- andaman: https://southandaman.nic.in/history/
- suez: https://www.nam.ac.uk/explore/struggle-north-africa-1940-43
- sueztreaty: https://doi.org/10.1017/S0020743800027616
- panama: https://history.state.gov/milestones/1899-1913/panama-canal

## Basra, Saigon and canal commerce

Basra is Iraqi, with Allied use following 1941; Saigon retains French/Vichy colonial administration while Japanese military presence expands in 1941. Two added reference markers (34 total). Canal commerce models permission by UK/US game relations and embargo, a -2 pp open/+12 pp closed trade risk adjustment, and a 75% detour quantity cap (minimum one). Existing trade settlement, prices, reserve policies, route quantities and save data remain intact. Trade routes use simplified geographic endpoint classification, not real-world sea paths. Fleet passage and playable port additions remain separate work. Reference rendering uses temporary historical metadata, avoiding unintended changes to campaign initialization when integrated with newer expansion branches.

- basra: https://wartimearchive.com/document/the-london-gazette-issue-37685-1946-08-13-pages-4093
- saigon: https://history.state.gov/historicaldocuments/frus1941v05/d270
- indochina: https://www.cambridge.org/core/journals/journal-of-southeast-asian-studies/article/abs/japanese-period-in-indochina-and-the-coup-of-9-march-1945/275B1ABEED60A9B95F85297F68603286

## Integrated expansion candidate

Integrated with v0.9075 chartroom, portrait, 27-country/187-port registry and regional campaign selection. Existing main saves migrate through the expansion registry, with inactive appended records; this change does not add further operational port IDs. The additional historical reference map is collapsible to avoid duplicating the primary campaign briefing. Historical reference-only metadata does not replace scenario starting ownership. The historical regression suite combines original expansion assertions with additional reference checks. Canal commerce tests remain in budget.cjs. Integration requires full CI and visual review before production deployment.

## Operational Asian port expansion

13 appended ports (indices 187–199, total 200): Hong Kong, Macau, Karachi, Calcutta, Madras, Cochin, Visakhapatnam, Jinhae, Busan, Takao, Rangoon, Trincomalee and Port Blair. Existing IDs are unchanged. Historical guided mode uses the same January ownership as the reference map. Generic economy, movement, capture, trade and scenario selection use the appended registry; port size and routes are game abstractions. Basra and Saigon remain references because Iraqi sovereignty and Vichy/Japanese overlapping authority are not independent playable factions. Canals remain separate strategic trade facilities, not ports. The 154- and 187-port exact legacy schema migrates appended ports to inactive rows without changing existing assets, participants or active port IDs. No version bump beyond the unreleased 0.9075 candidate.

## Korean visual regression fix (prepared while integration CI runs)

CI screenshot review found missing Korean glyphs, rather than a confirmed production encoding error. Add Korean platform font fallbacks and install Noto CJK only in screenshot-producing browser and national-goals jobs. Browser regression uses Chromium CDP to confirm actual glyph rendering; no network font fetch at runtime. An isolated local Chromium probe rendered all 8 Hangul glyphs using Noto Sans CJK KR. Full game screenshot and production device checks remain required. No gameplay or save changes.

## Canal naval movement

The existing Alexandria–Aden and New York–San Diego graph links are classified as Suez and Panama crossings, with approximate game route distances 1,650 and 4,500 nautical miles respectively. Other graph links are not classified by broad endpoint region. Closed passage removes only the direct link for the acting nation; actual movement uses existing action, fuel, range, fatigue and cooldown rules. AI uses its own relations rather than the player's; the player's embargo does not apply to AI. No new save fields or port IDs. Regression covers denied movement without state change, friendly movement, actual fuel deduction, AI-specific access and distance symmetry. Full browser CI not yet run for this candidate.

## Landscape command visibility regression

Run 49575903725 browser job confirms Korean glyph rendering at 320, 390, 412 and 891 widths, but the 891x411 landscape attack button is not visible after reload. Compact layout previously required pointer:coarse; short landscape viewport now independently activates compact layout even on hybrid input, with explicit map-only fallback visibility and class reconciliation on render. The actual attack click remains in the test, with layout diagnostics. Root cause is a hypothesis until the new browser run succeeds. No gameplay/save changes in this fix.

## Basra and Saigon operational logistics ports (next candidate)

Append IDs 200 and 201 without renumbering existing ports. Both are merchant ports, not oilfields; Basra supports Persian Gulf logistics and Saigon connects South China Sea/Thailand routes. Historical map sovereignty/administration stays Iraqi and French/Vichy. The separate gameplay ownership model represents military/logistics use: Basra neutral in January 1939/1941 and UK-operated in January 1943/1944, Saigon French in January 1939, neutral in January 1941 to avoid conflating Vichy and Free France, and Japanese operational use in 1943/1944. These are explicit gameplay abstractions, not claims of legal sovereignty. The existing neutral port model remains contestable; protected neutral basing agreements remain future work. Migration recognizes 154-, 187- and 200-port saves, appends inactive entries, preserves existing assets and active IDs. Full game CI is pending. Sources: https://www.usace.army.mil/Media/Fact-Sheets/Fact-Sheets-View/Article/4465518/064-engineer-construction-in-the-persian-gulf-provided-a-key-lifeline-during-wo/ ; https://history.state.gov/historicaldocuments/frus1941v05/d270

## Logistics-port economic differentiation

Basra and Saigon receive independent population, commercial, industrial and naval-facility capacities (150,000/4/2/4 and 300,000/5/3/4 respectively). These values are explicitly game calibration estimates, not historical census statistics. Existing trade and port development systems consume these profiles; neither port is classified as a producing oilfield. Existing 200 port IDs and their profiles are unchanged. Tests verify trade specialization, capacity, non-verified population provenance and preservation of prior saves. This candidate includes the landscape fix, without updating the active PR while its CI is running.

## Peaceful foreign port access (prepared)

Paid six-turn access (40 gold) for a specific port of an active peaceful nation, affinity at least -12 and no embargo. Access does not imply alliance or sovereignty; it is excluded from the home supply network. A stationed idle fleet may spend one action and 12 gold for one supply, not ammo. Expiry, war, embargo or ownership change suspends access. No attack from an active foreign access port. Existing saves default to no agreements; optional records validated. This is a player-side first implementation; AI treaty negotiation, guaranteed neutrality for unrepresented neutral ports, actual full game CI and detailed UI verification remain pending.

## Refinery capacity and fuel reconciliation (prepared)

Healthy refinery capacity retains the existing ceil(total industry/2) rule. Facility damage proportionally reduces effective industry and order below 60 reduces it further; actual conversion is bounded by available oil and capacity. Each converted oil point decreases oil and increases naval fuel by exactly one, with no additional storage fields. The trade forecast uses the same capacity (not a duplicate formula), and its UI distinguishes domestic oil production, base fuel replenishment, refining capacity and current-stock conversion. Existing base fuel supply remains unchanged to avoid untested global balance disruption; refinery investment currently provides oil supply under existing rules. Pure rule checks 9/9 pass; real settlement regression authored, full CI pending. Game calibration, not historical statistics.

## AI recovery investment (prepared)

AI civilian investment evaluates safe routes using the acting nation rather than the player's canal permissions. Every existing six-turn review, an affordable damaged safe home/industrial port repair may take priority over growth (15 gold, damage -15, same development action and cash reserve guard). Existing AI growth frequency, reserve threshold, player assets and win rules are unchanged. Pure decision tests 6/6; game regression authored, not run. AI diplomatic port-access negotiations remain pending.

## v0.9076 integrated release candidate

Preserve the deployed v0.9075 tree and integrate the prepared logistics, port access, refinery and AI recovery changes into one candidate. Update title, save release, export name and future-version checks together without changing schema version 9. Foreign-port departure restrictions continue after access expiry until departure; regression now exercises actual signature, payment, duplicate denial, supply, expiry and ownership. Historical sources for Basra and Saigon checked against US Army Corps of Engineers and US State Department FRUS August 5 1941 (d270); gameplay ownership remains an abstraction. AI treaty negotiation, forced withdrawal after hostile capture, full browser CI and live device verification remain unverified.

## Port access and territorial victory isolation

Review of the integrated v0.9076 candidate identified that movement-friendly ports could unintentionally count as alliance territory in sea, coalition, national and regional victory conditions. All four goal evaluation paths and their progress displays now count only actual owned/allied ports via alliedPort; temporary access remains available for fleet navigation. No victory targets have been lowered. Regression verifies coalition status and owned/allied count before and after signing actual port access. Foreign fleet handling on hostile capture and AI negotiation remain separate unverified lifecycle work.

## Integrated foreign-access lifecycle (prepared, not yet attached)

Existing AI attack resolution excludes player guest ships stationed under a foreign port access record from the host's defending force. On hostile/non-allied transfer, the existing emergency retreat rule returns guest fleets to a player port (existing fallback may be non-adjacent); ownership and remaining ships are preserved when a friendly home exists, action is used, tasks reset and escorts released. War/ownership changes invalidate the access record and trigger reconciliation on turn/AI boundaries. Expired peaceful access remains a departure-only situation. AI diplomatic offers may include nearby peaceful ports with affinity >=20, damage <40 and order >=60; existing truce/trade offers have precedence, and accepting access pays existing 40 gold, not an AI subsidy. This is AI-initiated access offered to the player, not AI-to-AI naval access. Actual browser regression pending; no changes to victory targets.

## Browser font probe reliability and access acceptance

Main post-merge run 49580236026 passed 91/92 jobs but the desktop glyph CDP response was empty after four successful viewport checks. The previously verified PR and deployed tree are identical; this is a rendering-probe timing hypothesis, not proof of a production font failure. Require visible probe, document.fonts.ready, two animation frames and a real element screenshot before the same strict eight-glyph family assertion. Only an empty response receives one further paint-frame observation; a wrong family or glyph count still fails. The combined foreign-access regression now also covers acceptance of a pending AI access offer and the actual 40-gold transfer, ownership, and duplicate denial. These changes are prepared, not executed in CI yet.

## v0.9077 — AI port logistics and visual command layout

AI-controlled countries can independently buy access from a peaceful AI host, with transparent signing and service fees. A contract provides a limited emergency service to the buyer at an adjacent port it already owns: wounded ships or actual dock damage caused by conflict. A dock service cannot repeat after other work in that turn, and minor wear is ineligible. It does not change alliance, territory, victory credit, the player's reserves, or eligibility to launch an attack. Repair priority uses the existing national doctrine; host acceptance considers trade policy, port safety, relations, and available capacity. These are gameplay abstractions, not historical claims. The optional contract ledger is validated when present; older saves do not require it.

The art direction refers to the [publisher's Romance of the Three Kingdoms V screens](https://www.gamecity.ne.jp/sangokushi5/), especially the [command, map, and battlefield compositions](https://www.gamecity.ne.jp/sangokushi5/img/2.png). The retained ideas are map-first composition, readable compact command groupings, and distinct friendly and opposing battle status. No publisher art, portraits, map, or UI assets are included.
