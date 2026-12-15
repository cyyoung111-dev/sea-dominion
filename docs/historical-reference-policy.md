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
