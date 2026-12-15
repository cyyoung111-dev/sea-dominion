# Campaign scenario expansion (v0.9075 candidate)

Four January snapshots: 1939, 1941, 1943, 1944. Historical initial port control is represented by points, not legal sovereignty or complete borders. 15 verified anchors use historical source links in the briefing; remaining port dots are explicitly game baseline, not verified. Historical guided mode applies anchor ownership before fleet creation; occupied-country starting home ports remain playable; balanced/alliance/free modes and previous saves retain their existing rules. Do not script forced conquest during play.

## Candidate nations (not playable yet)

- Turkey: Black Sea / straits; neutrality and late war entry.
- Spain: western Mediterranean / Atlantic; armed neutrality and trade.
- Portugal: Atlantic routes / Azores; neutrality and base access.
- Argentina: South Atlantic; neutrality and late war entry.
- Denmark: Baltic / occupation; requires exile or surviving port policy.
- South Africa: Cape routes and convoy protection; separate Commonwealth forces.
- Royal Indian Navy: British India, not an independent state in this era; represent as Commonwealth command rather than an independent country.

Do not expand until save validation, country count bounds, geographical graph, naval roster, leadership, economy, national goals, diplomatic timeline and all-country tests are extended together.

Sources: https://www.nationalww2museum.org/war/articles/pacific-strategy-1941-1944 ; https://nzhistory.govt.nz/war/second-world-war/war-in-the-pacific/timeline ; https://encyclopedia.ushmm.org/content/en/article/western-desert-campaign-egypt-and-libya ; https://1997-2001.state.gov/regions/eur/rpt_9806_ng_neutrality.pdf ; https://1997-2001.state.gov/www/policy_remarks/1998/980602_eizenstat_nazigld.html .

## Country-focused campaign selection

All 20 existing countries now have a curated related-country order and a named operational corridor. A default-on setting for national goals uses those countries and prioritizes eligible named ports in the selected size. Explicit manual selection, world size, coalition mode and other goals retain the prior rules. New national saves may include a fixed scope92 objective: major/regional powers count eligible own/allied key ports; small/neutral powers retain starting own key ports. No change to existing goals or saves without scope92. These are designed campaign sea lanes, not legal territorial waters. Related country lists are game-design priorities, not an assertion of historical alliance. Historical diplomacy remains driven by the timeline.

## Registered expansion candidate (not deployed)

27 countries, 187 ports (33 appended; Lisbon and Cape Town reused), 321 ships including neutral, 391 people. Existing 154 port and 379 officer indices remain stable. The migration adds inactive rows to an exact-size legacy save, preserves existing active ports/nations, appends economy placeholders and retains battle/treasury/goal state. Previous saves do not automatically acquire new countries. New states use regional profiles, economy specializations, and two doctrine tracks. For 21–27 participants alliance strength optimization uses bounded integer subset sums; diplomatic tie-break considers one deterministic representative per sum (not exhaustive). Spain 1939, Denmark under occupation and pre-formation South African naval forces are playable abstractions; national flags are simplified illustrations, not exact historical naval ensigns. Existing new-country source catalog lacks complete service-date validation and full historical borders. Argentina and Chile leadership reference: https://www.casarosada.gob.ar/nuestro-pais/presidentes ; https://www.bcn.cl/historiapolitica/presidentes_de_la_republica/index.html . New test matrix requires 108 active outcomes, plus seven-country regional start/reload/migration smoke coverage. Tests added, not executed in this chat.

### Regional map preview

The setup world map now visually emphasizes the prospective participant nations and eligible named operational-port candidates (gold rings). This is a preview, not a promise that every marked port is included in a limited-size campaign. Non-participant ports fade instead of disappearing. The existing country selection refresh already updates the regional list. Toggling the option restores the historical map; the existing historical/approximate provenance distinction remains. Browser checks added for all seven new countries and US.

### Source-reviewed vessel eligibility, 24 expansion records

Turkey: Yavuz uses post-refit return in 1931 as a conservative lower bound, rather than original Ottoman commissioning. The other four ships use 1931–1932 entry. Portugal: 8 records use replacement Douro/Tejo, not the preceding hulls sold abroad. Argentina: 5 records use service/completion and documented withdrawal or striking years; La Argentina was completed on January 31, 1939 and is excluded from the January 1 initial roster and preview. Chile: 6 records use 1920 transfer and 1928–29 destroyer service; uncertain exact end dates remain unbounded. First-excluded-year convention retained; where retirement date and striking date differ this remains a game-year approximation. 9999 means unknown end, not historical indefinite service. Existing saved fleets are not forcibly changed. Other 18 expansion vessel records remain unverified. The country preview now uses the same year eligibility as fresh() rather than an unrestricted representative; it reports available catalogue size, not exact initial fleet size. Sources stored in expansion data. Browser regression added; actual run pending.
