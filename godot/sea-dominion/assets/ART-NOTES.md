Sea Dominion original Godot artwork. The DD/CL plates depict class archetypes rather than named documentary vessels. Default staff/civil plates are fictional actors; the credited documentary pictures are fetched only via the existing photo button. Harbor panoramas are original created illustrations, with location-oriented Wake, Pearl Harbor, and Manila and developed variants. Northern templates depict regional appearance and not exact locations. Named Enterprise and Nimitz artwork is retained from the existing build.


## Web artwork behavior brought into Godot
- Legacy data basis: `c070824486ce104c74e6cf82eca5c712268db500`: `index.html` (`LEAD04`), `chartroom-v09075.js` (exact vessel and harbor records), `historical-portraits-v09075.js` (credited representative portraits). No photographs added to the repository. The Commons URL is used only when the player opens a record in the detail dialog. No photograph attribution is inferred for variants.
- Harbor staging follows the existing Web review: Pearl Harbor port level 5; monsoon bays commerce 5; northern rocky coast industry 4. Facility count also changes the illustrated quay. Damage 18 or more uses the damaged illustration rather than an intact regional plate.
- Commission stripes and office marks reproduce the visual conventions of the earlier Web graphics review. These are fictional game insignia, not historical rank insignia, nor official national or royal seals. Roster illustrations and the named Nimitz/Enterprise plates remain the default. Named archive coverage is limited to verified entries; unverified portraits are not substituted.

## Daylight artwork and additional historical records

- 16 built-in ImageGen production illustrations: four fictional uniform/civilian portraits; six hull classes; three paired base and expanded harbor settings. All non-photographic. Nimitz’s named illustration, Enterprise and Wake’s location-specific artwork retain their existing treatment. Existing editorial scale and harbor upgrade rules preserved.
- Production artwork uses the captured atlas tiles as individual WebP files under `assets/painted-daylight/`. No original photographs bundled. The prompts used a 1940s painterly maritime-strategy style, readable hull silhouettes, and paired harbor views with an unchanged shore and camera.
- Added records use exact native roster IDs and official archive credits or the source-page attribution. All 17 new thumbnails independently returned an image and decoded on 2026-12-16 (KST). Archive photos still load only on request from details.

| Category | Roster key | Record |
| --- | --- | --- |
| people | Tamon Yamaguchi | [Archive page](https://commons.wikimedia.org/wiki/File:TamonYamaguchi.jpg) · PD-Japan-oldphoto |
| people | Matome Ugaki | [Archive page](https://commons.wikimedia.org/wiki/File:Matome_Ugaki.jpg) · PD-Japan-oldphoto |
| people | Shigeyoshi Inoue | [Archive page](https://commons.wikimedia.org/wiki/File:Inoue_Shigeyoshi.jpg) · PD-Japan-oldphoto |
| people | Dudley Pound | [Archive page](https://commons.wikimedia.org/wiki/File:Dpound.jpg) · PD-UKGov |
| people | Louis Mountbatten | [Archive page](https://commons.wikimedia.org/wiki/File:Admiral_Lord_Louis_Mountbatten%2C_1943._TR1230.jpg) · PD-UKGov; PD-scan |
| ships | deTirpitz | [Archive page](https://commons.wikimedia.org/wiki/File:Tirpitz1940.jpg) · PD-USGov-Military-Navy |
| ships | dePrinz Eugen | [Archive page](https://commons.wikimedia.org/wiki/File:Prinz_Eugen_ONI-204-48.JPG) · PD-USGov-Military-Navy |
| ships | jpYukikaze | [Archive page](https://commons.wikimedia.org/wiki/File:02-Yukikaze.jpg) · PD-Japan-oldphoto |
| ships | jpShigure | [Archive page](https://commons.wikimedia.org/wiki/File:IJN_DD_Shigure_in_1939.jpg) · PD-Japan-oldphoto |
| ships | jpIsokaze | [Archive page](https://commons.wikimedia.org/wiki/File:Isokaze_20191944.png) · PD-Japan-oldphoto |
| ships | auHobart | [Archive page](https://commons.wikimedia.org/wiki/File:HMAS_Hobart.jpg) · Public domain (Commons) |
| ports | 요코스카 | [Archive page](https://commons.wikimedia.org/wiki/File:View_of_the_Yokosuka_Naval_Base%2C_Japan%2C_circa_in_September_1945.jpg) · PD-USGov-Military-Navy |
| ports | 구레 | [Archive page](https://commons.wikimedia.org/wiki/File:Kure_Naval_Arsenal_Panorama_in_Japan_October_1945.jpg) · PD-Japan-oldphoto |
| ports | 웨이크섬 | [Archive page](https://commons.wikimedia.org/wiki/File:Aerial_view_of_Wake_Island_on_3_December_1941.jpg) · PD-USGov-Military-Navy |
| ports | 미드웨이 | [Archive page](https://commons.wikimedia.org/wiki/File:Aerial_view_of_Midway_Atoll_on_24_November_1941_%2880-G-451086%29.jpg) · PD-USGov-Military-Navy |
| ports | 홍콩 | [Archive page](https://commons.wikimedia.org/wiki/File:View_looking_toward_Victoria_Harbour%2C_Hong_Kong%2C_on_10_December_1945_%28NH_95746%29.jpg) · PD-USGov-Military-Navy |
| ports | 마닐라 | [Archive page](https://commons.wikimedia.org/wiki/File:USS_Rigel_%28AR-11%29_at_anchor_in_Manila_Bay%2C_Philippines%2C_in_1945.jpg) · PD-USGov-Military-Navy |

### Named daylight harbor expansion plates
Yokosuka (naval facilities), Kure (industry), Gibraltar (naval facilities), and Cape Town (commerce) have two original generated game illustrations per location. The developed plate appears when the corresponding existing facility reaches level 4; damage at 18 or higher keeps the existing damaged view. The illustrations are geographic interpretations, not archival photographs, exact historical reconstructions, or new gameplay states. Existing archived photos remain confined to the details dialog.

### Daylight role portraits
Fifteen original, fictional role illustrations distinguish military uniforms and civilian suits across four regional palettes, including a dedicated queen role painting. A stable key selects the variant so a promotion preserves the face and updates only the existing rank badge. The named Chester Nimitz illustration, representative office marks and detail-only historical photos are preserved. Role paintings are not historical likenesses or records.

### Additional harbor and hull variants
Dover, Alexandria, Sydney and Hong Kong each have two new daylight development plates, with the threshold one level above their starting facility. Eight new ship paintings add homogeneous-style alternatives across seven hull classes; a stable roster key selects a class illustration, not a historical likeness. The Enterprise named plate and archives are unchanged. Extra portrait palettes are available for Mediterranean and tropical country groups.

### Geographic harbor gallery
Sixteen named ports use their own original daylight basic/expanded illustrations. The gallery metadata binds each port to its existing facility and one development step above its canonical start. Assets with the `.portart` suffix are standard WebP bytes included in the web export and decoded only on selection. A bounded in-memory gallery cache holds up to 12 decoded plates. Damage still uses the established damaged harbor view. These paintings are not archival photos; neither mechanics nor save fields changed.

### Atlantic, European and Indian Ocean harbor additions
New York, Boston, Vancouver, Buenos Aires, Naples, Toulon, Lisbon, Copenhagen, Bombay, Colombo, Fremantle and Auckland have distinct original daylight development pairs. They reuse the existing compact gallery format, stage thresholds and damage fallback. No game state or save fields added.

### Campaign menu illustrations
Painted banners distinguish fleet operations, economy/trade, diplomacy/intelligence, combat and chronicle. The existing dark home title and gameplay navigation order are unchanged. The selected campaign tab gets a warmer border and brighter label; shorter mobile art keeps buttons accessible.

### Harbor expansion batch (20 more locations)
Twenty geographically distinct harbor pairs have been added around the Mediterranean, north Europe, Pacific islands, the American West Coast and Oceania. Each uses the canonical port's starting facility level plus one for its expansion threshold. Added coverage uses the same lazy-decoded compact WebP gallery, does not change shipping routes, combat, or saves, and keeps real photographs within the archive detail view.

### Named ship card gallery
Sixteen roster keys now select dedicated original artistic ship impressions. The paintings emphasize silhouette, bridge shape and lighting; they are not reference-grade reconstructions or archival photos. Historical reference examples: [NHHC USS Iowa BB-61](https://www.history.navy.mil/content/history/nhhc/our-collections/photography/us-navy-ships/alphabetical-listing/i/uss-iowa--bb-61-0.html), [NHHC USS Essex CV-9](https://www.history.navy.mil/content/history/nhhc/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-67000/NH-67736.html), [NHHC USS Fletcher](https://www.history.navy.mil/content/history/nhhc/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-97000/NH-97881.html), [NHHC Yamato](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/naval-subjects-collection/l42--foreign-ships/japanese/l42-09-06-03-yamato.html), and [Biblioteca Nacional Digital: Almirante Latorre](https://www.bibliotecanacionaldigital.gob.cl/bnd/643/w3-article-612901.html). Archival photos are unchanged and remain detail-only. New WebP assets are exported as .shipart and decoded when selected; the cache is bounded to 12. Enterprise and existing class fallback art are unchanged. Fleet card captions now include the selected ship name.

### Source-referenced campaign ship art (24)
Every ship in the 16-card named set was redrawn with explicit genuine archival photographs as image reference, rather than generated from a name or class prompt alone. Eight further ships receive named source-referenced illustrations. The exact reference URL and credit are recorded for each card in named_fleet_gallery.json; render appearance is interpreted and is not technical reconstruction. The fleet card displays only the painted illustration. Newly matched records are available in the existing detail view only. Ship stats, save schema, and the legacy game are unchanged.

### Source-referenced individual portraits
Twelve uniformed officers and four civilian representatives use their own original painted portraits, matched to the archival photograph listed in named_portrait_gallery.json. The source photos remain in the existing detail dialog only; Churchill uses the closer 1940 Cecil Beaton / IWM MH 26392 portrait in details. Promotions keep the underlying face and update the existing rank stripes; civilian clothing never receives military stripes. Office insignia overlay, statutory title and save format are unchanged.

### Historic photographic references for harbor paintings (winter 2026)
- Pearl Harbor (진주만): [U.S. Navy aerial view, c. 1940](https://commons.wikimedia.org/wiki/File:Pearl_Harbor_aerial_view_c1940.jpg), branching shore and low Ford Island.
- Yokosuka (요코스카): [U.S. Navy photograph, c. September 1945](https://commons.wikimedia.org/wiki/File:View_of_the_Yokosuka_Naval_Base,_Japan,_circa_in_September_1945.jpg), working headland and harbor silhouettes.
- Kure (구레): [Asahi Shimbun panorama, 1 October 1945](https://commons.wikimedia.org/wiki/File:Kure_Naval_Arsenal_Panorama_in_Japan_October_1945.jpg), mountain profile, shoreline and yard footprint only; this does not reproduce postwar damage.
- Malta (몰타): [Giorgio Sommer, Grand Harbour and Valletta](https://commons.wikimedia.org/wiki/File:Giorgio_Sommer,_Grand_Harbour_and_Valletta.jpg), historical shoreline, curved limestone quay and bastions; [IWM A 7268](https://commons.wikimedia.org/wiki/File:HMS_Jaguar_entering_Grand_Harbour_Malta_WWII_IWM_A_7268.jpg) informs wartime-era marine traffic. No source photo is bundled. Facility expansion is game illustration, not a claim about an exact historical construction date.
- Existing fictional port art informed new layouts for Maizuru (previous Kure style), Ōminato (previous Yokosuka style) and Bizerte (previous Malta style, without Valletta's buildings). These three are adaptations, not documentary reconstructions or relabeling identical images.


### Additional ship portraits from archival photographs
Card images are painted only. Archival photographs are requested only in the individual vessel detail screen.
- 다이호: [촬영자 미상 · Commons 일본 구사진](https://commons.wikimedia.org/wiki/File:Japanese_aircraft_carrier_Taihou.jpg) · PD-Japan-oldphoto
- 마라트: [Imperial War Museums MH 7](https://commons.wikimedia.org/wiki/File:Soviet_battleship_Marat_at_Spithead_Fleet_Review_1937_IWM_MH_7.jpg) · PD-UKGov
- 하구로: [일본 해군 구사진 · 1941-11-03 · 전경 하구로](https://commons.wikimedia.org/wiki/File:HQj1rdNGKSFt4JVAp3OHvG.png) · PD-Japan-oldphoto
- 진쓰: [일본 해군 구사진 · 1939-11-13](https://commons.wikimedia.org/wiki/File:IJN_cruiser_Jintsu_on_trial_run_in_1939.jpg) · PD-Japan-oldphoto
- USS 니컬러스: [미 해군 NH 49969](https://commons.wikimedia.org/wiki/File:USS_Nicholas_%28DD-449%29_running_trials_in_May_1942_%28NH_49969%29.jpg) · PD-USGov-Military-Navy
- USS 머핸: [미 국립문서기록관리청 19-N-29528](https://commons.wikimedia.org/wiki/File:USS_Mahan_%28DD-364%29_-_19-N-29528.jpg) · PD-USGov-Military-Navy
- HMAS 퍼스: [호주 전쟁기념관 C230856 · 1942](https://commons.wikimedia.org/wiki/File:Perth_in_February_1942.jpg) · PD-Australia
- HMAS 슈롭셔: [호주 전쟁기념관 AWM 123797](https://commons.wikimedia.org/wiki/File:HMAS_Shropshire_%28123797%29.jpg) · PD-Australia


### Romanian sister ships · original 650 × 406 paintings
- [Mărăști, 1944](https://commons.wikimedia.org/wiki/File:Romanian_scout_cruiser_M%C4%83r%C4%83%C8%99ti_at_sea.jpg) informed the off-axis hull silhouette.
- [Mărășești, catalogue date range 1918–1944](https://commons.wikimedia.org/wiki/File:Marasesti1918-1944-2.jpg) informed the broadside silhouette. The painting does not claim an exact date or location.
Both ship photographs are references only; neither is bundled, and the existing class art and other ships are preserved.


### Swedish J5 and J6 · original 650 × 406 paintings
- [HMS Göteborg (J5), Svenska Dagbladet archive](https://commons.wikimedia.org/wiki/File:HMS-G%C3%B6teborg-J5-destroyer-in-the-Swedish-Navy-352042733150.jpg).
- [HMS Stockholm (J6), Swedish Naval Museum, Fo200267](https://commons.wikimedia.org/wiki/File:HMS_Stockholm_port_side.jpg).
The photographs inform the two silhouettes. Neither painting claims an exact scene date and neither source file is included in the game.


### Tejo and Riilahti · original 650 × 406 paintings
- [NRP Tejo, Portuguese Naval Historical Archive](https://commons.wikimedia.org/wiki/File:Contratorpedeiro_Tejo_(5.%C2%BA)_(T)_(D335)_(1933).jpg). The photo's catalogue title and description differ on the year, so only the hull and bow marking were used as reference.
- [Riilahti, SA-kuva 89415, Ragnar Meinander, 23 May 1942](https://commons.wikimedia.org/wiki/File:Miinalaiva_Riilahti_(SA-kuva_89415).jpg).
The paintings are catalog illustrations, not literal reconstructions. Neither source photo is bundled and no previous artwork was replaced.


### Three documentary references for new 650 × 406 ship paintings
- [Năluca, 1919–1944 catalogue range](https://commons.wikimedia.org/wiki/File:Naluca1919-1944.jpg), period hull and geometric camouflage.
- [Regina Maria at sea, 1942](https://commons.wikimedia.org/wiki/File:ReginaMaria1942.tif), the historical destroyer rather than the modern frigate.
- [Douro launch, 17 August 1935](https://commons.wikimedia.org/wiki/File:Contra-torpedeiro_%22Douro%22_(o_3%C2%BA)_(1935)_(D332).jpg), Museu Digital da Marinha record 6280; depicted in launch configuration rather than on patrol.
Only the newly painted cards are included; the archival files and the existing game illustrations are not replaced.

### Additional historical ships · original 650 × 406 plates
- [seDraken](https://commons.wikimedia.org/wiki/File:HMS_Draken_Fo71797A.jpg): Stenbergs Bilder / Sjöhistoriska museet, 1926 launch, Fo71797A (CC BY-SA 4.0); redrawn in color, adapted artwork under CC BY-SA 4.0.
- [seUlven](https://commons.wikimedia.org/wiki/File:HMS_Ulven_Fo200332.jpg): Sjöhistoriska museet Fo200332, 1931 (CC0), reference only.
- [seGripen](https://commons.wikimedia.org/wiki/File:HMS_Gripen_III98.jpg): Marinmuseum III98, surfaced in 1938 (CC0), reference only.
- [deDithmarschen](https://commons.wikimedia.org/wiki/File:USS_Conecuh_(AO-110)_underway_in_October_1946.jpg): U.S. Navy, 1946, recorded as USS Conecuh after transfer (public domain); later markings omitted; hull reference only.
- [brGreenhalgh](https://commons.wikimedia.org/wiki/File:CT_Greenhalgh_D24.jpg): Marinha do Brasil historic D24 photograph catalogued 1944; used only to identify hull and outline; composition is newly drawn.
The archival photographs are not bundled. Draken's color painting is an adaptation shared under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/); the remaining paintings are independent compositions.

### Additional named ship paintings · 650 × 406
- [grSpetsai](https://commons.wikimedia.org/wiki/File:Spetsai_-_Brassey%27s_Naval_Annual_1890.jpg): W. F. Mitchell, Brassey’s Naval Annual, 1890 (public domain); original appearance, not WWII service; reference only.
- [brCabedelo](https://commons.wikimedia.org/wiki/File:NM_Cabedelo_(C-4).jpg): Marinha do Brasil / Serviço de Divulgação da Marinha; attribution-only archive; reference only.
- [clSerrano](https://commons.wikimedia.org/wiki/File:Chilean_destroyer_Serrano_(1928).jpg): Laird shipyard launch postcard, Serrano (1928, second vessel); Public Domain Mark; reference only.
- [suOktyabrskaya Revolutsiya](https://commons.wikimedia.org/wiki/File:Oktyabrskaya_Revolutsiya_interwar.jpg): Finnish military observers, interwar Gulf of Finland (PD Finland); reference only.
- [seEhrensköld](https://commons.wikimedia.org/wiki/File:HMS_Ehrensk%C3%B6ld.jpg): Swedish Naval Museum, off Karlskrona in 1944 (PD Sweden photo); reference only.
These new artworks use the period references above. The Spetsai record is a painting and the Serrano record is an illustrated launch postcard; source images are not included in the game.

### Newly documented naval portraits · 500 × 625
- [Aage H. Vedel](https://commons.wikimedia.org/wiki/File:Vedel_on_USS_Houston_(cropped).jpg): Royal Library, Copenhagen / USIA, 1946; archival likeness only.
- [Henry Burrell](https://commons.wikimedia.org/wiki/File:Henry_M._Burrell.jpg): Australian War Memorial 306783, circa 1950s; face reference only, wartime attire interpreted.
- [Teruhisa Komatsu](https://commons.wikimedia.org/wiki/File:%E5%B0%8F%E6%9D%BE%E8%BC%9D%E4%B9%85%E4%B8%AD%E5%B0%86.jpg): Unknown photographer, Japanese period navy photograph, PD-Japan-oldphoto.
- [Sentarō Ōmori](https://commons.wikimedia.org/wiki/File:SentaroOmori.jpg): Japanese period photograph, date and photographer unconfirmed, PD-Japan in Commons; reference only.
- [Miltos Iatridis](https://commons.wikimedia.org/wiki/File:IATRIDIS-1.jpg): Miltiadis Iatridis, circa 1940, unknown photographer, PD-EU-anonymous in Commons; reference only.
Original artwork; the cited photographs are not bundled. Postwar likeness references do not establish the exact rank or decorations shown.
