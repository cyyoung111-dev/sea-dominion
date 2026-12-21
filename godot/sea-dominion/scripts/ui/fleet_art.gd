extends RefCounted
# Original low-resolution schematic illustrations. No fabricated historical likeness.
static func _rect(image: Image, x: int, y: int, w: int, h: int, color: String) -> void:
	image.fill_rect(Rect2i(x,y,w,h),Color(color))
static func _base() -> Image:
	var image := Image.create_empty(144,64,false,Image.FORMAT_RGBA8)
	image.fill(Color("#142b36"))
	for i in range(6):
		_rect(image,0,40+i*4,144,1,"#355766")
	return image
static func ship(spec: Dictionary) -> Texture2D:
	var image := _base()
	var kind: String = spec["abbr"]
	var width: int = 68 + int(spec["len"])*9
	var x: int = (144-width)/2
	_rect(image,x+5,42,width-10,5,"#101e26")
	_rect(image,x,37,width,6,"#879392")
	_rect(image,x+5,34,width-10,4,"#c0b9a0")
	if kind == "CV":
		_rect(image,x,29,width,6,"#756f59")
		_rect(image,x+7,30,width-14,1,"#ddcf9e")
		_rect(image,x+width-27,20,12,10,"#9ca39a")
		for offset in range(12,width-30,15):
			_rect(image,x+offset,25,7,2,"#b8c5bd")
			_rect(image,x+offset+2,23,2,6,"#b8c5bd")
	elif kind == "SS":
		_rect(image,x+6,32,width-12,9,"#4e6267")
		_rect(image,x+width/2-8,27,16,8,"#82918a")
		_rect(image,x+width/2,22,2,5,"#b1b9ad")
	elif kind == "AO":
		for off in range(10,width-27,15):
			_rect(image,x+off,28,12,7,"#818e82")
			_rect(image,x+off+2,26,8,2,"#c0b9a0")
		_rect(image,x+width-24,18,13,17,"#aeb5a3")
		_rect(image,x+width-18,13,4,8,"#625d50")
	else:
		var heavy: bool = kind in ["BB","CA"]
		var tower: int = 18 if heavy else 12
		var center: int = x + width/2
		_rect(image,center-15,35-tower,30,tower,"#8d9a97")
		_rect(image,center-6,28-tower,9,9,"#c1bda5")
		_rect(image,center-2,20-tower,1,9,"#d3c9a9")
		_rect(image,center+8,22,5,12,"#bdad8f")
		if kind in ["BB","CA","CL"]:
			_rect(image,center+15,21,4,12,"#bdad8f")
		var turrets: Array = [10,22,width-22,width-34] if kind == "BB" else ([10,22,width-22] if kind == "CA" else [12,width-22])
		for off in turrets:
			var y: int = 26 if off in [22,width-34] else 30
			_rect(image,x+off,y,10,5,"#a7ad9e")
			_rect(image,x+off-6 if off < width/2 else x+off+9,y+1,7,2,"#c3bfa9")
	_rect(image,0,49,144,1,"#66868a")
	return ImageTexture.create_from_image(image)

const DAYLIGHT_DIR = "res://assets/painted-daylight/"
const DAYLIGHT_PORT = ["oahu","oahu-expanded","monsoon","monsoon-expanded","north","north-expanded"]
const NAMED_HARBORS = {
	"진주만":["oahu","port",5],
	"요코스카":["yokosuka","port"],
	"구레":["kure","industry"],
	"지브롤터":["gibraltar","port"],
	"케이프타운":["cape-town","commerce"],
	"도버":["dover","port",3],
	"알렉산드리아":["alexandria","port",4],
	"시드니":["sydney","industry",4],
	"홍콩":["hong-kong","commerce",3]
}
const HARBOR_GALLERY = preload("res://data/harbor_gallery.json")
const GALLERY_DIR = "res://assets/harbor-gallery/"
const NAMED_FLEET = preload("res://data/named_fleet_gallery.json")
const NAMED_FLEET_DIR = "res://assets/named-fleet-gallery/"
const NAMED_PORTRAITS = preload("res://data/named_portrait_gallery.json")
const NAMED_PORTRAIT_DIR = "res://assets/named-portrait-gallery/"
const DAYLIGHT_HULL = ["CV","BB","CA","DD","SS","AO"]

const FLEET_VARIANTS = ["BB","CL","DD","FF","SS","AO"]

static func ship_painting(spec: Dictionary, key: String = "") -> String:
	var hull: String = str(spec.get("abbr",""))
	if not key.is_empty() and key != "usEnterprise":
		if hull == "CV":
			return "res://assets/fleet-daylight/cv-%d.webp" % posmod(key.hash(),2)
		if hull in FLEET_VARIANTS and posmod(key.hash(),2) == 1:
			return "res://assets/fleet-daylight/%s-alt.webp" % hull.to_lower()
	if hull in DAYLIGHT_HULL:
		return DAYLIGHT_DIR+"ship-"+hull.to_lower()+".webp"
	if hull == "CL":
		return "res://assets/roster/light-cruiser.webp"
	if hull == "FF":
		return "res://assets/web_parity/ff.jpg"
	return ""

static func harbor_painting(scene: String) -> String:
	if scene in DAYLIGHT_PORT or _is_named_harbor_scene(scene):
		return DAYLIGHT_DIR+"port-"+scene+".webp"
	return "res://assets/harbor/"+scene+".webp"

static var harbor_cache: Dictionary = {}
static var gallery_cache: Dictionary = {}
static var ship_gallery_cache: Dictionary = {}
static var portrait_cache: Dictionary = {}
const HARBOR_DAMAGE_THRESHOLD := 18
const RANK_NAMES = ["장교","함장","준장","제독"]
const RANK_INKS = ["#a8bac1","#b5d5e5","#e4c181","#f5d890"]

static func _is_named_harbor_scene(scene: String) -> bool:
	for entry in NAMED_HARBORS.values():
		if scene == entry[0] or scene == entry[0]+"-expanded":
			return true
	return false

static func _named_harbor_profile(title: String) -> Array:
	return HARBOR_GALLERY.data.get(title,NAMED_HARBORS.get(title,[]))

static func uses_repurposed_harbor_art(port: Dictionary) -> bool:
	var profile: Array = _named_harbor_profile(str(port.get("name","")))
	return profile.size() > 3 and profile[3] == "reused"

static func uses_archive_harbor_reference(port: Dictionary) -> bool:
	var profile: Array = _named_harbor_profile(str(port.get("name","")))
	return profile.size() > 3 and profile[3] == "archive-reference"

static func named_harbor_development(port: Dictionary) -> String:
	var entry: Array = _named_harbor_profile(str(port.get("name","")))
	if entry.is_empty():
		return ""
	return "확장" if int(port.get(entry[1],0)) >= (int(entry[2]) if entry.size() > 2 else 4) else "기본"

static func named_harbor_stage(port: Dictionary) -> String:
	var development := named_harbor_development(port)
	if not development.is_empty() and int(port.get("damage",0)) >= HARBOR_DAMAGE_THRESHOLD:
		return "피해 상태"
	return development

static func harbor_scene(port: Dictionary) -> String:
	var title: String = str(port.get("name",""))
	var kind: String = str(port.get("kind",""))
	var named: Array = _named_harbor_profile(title)
	if not named.is_empty():
		if named_harbor_development(port) != "확장":
			return named[0]
		return str(named[4]) if named.size()>4 else str(named[0])+"-expanded"
	if int(port.get("damage",0)) >= HARBOR_DAMAGE_THRESHOLD:
		return ""
	if "웨이크" in title:
		return "wake"
	if "진주만" in title or "하와이" in title:
		return "oahu-expanded" if int(port.get("port",0)) >= 5 else "oahu"
	for name in ["마닐라","바타비아","싱가포르"]:
		if name in title:
			return "monsoon-expanded" if int(port.get("commerce",0)) >= 5 else "monsoon"
	for name in ["스캐퍼","베르겐","트론헤임","나르비크","아이슬란드","알류산","앵커리지","더치하버","레위캬비크"]:
		if name in title:
			return "north-expanded" if int(port.get("industry",0)) >= 4 else "north"
	if "군항" in kind or "거점" in kind:
		return "base"
	if "무역" in kind or "상업" in kind:
		return "trade"
	if "전초" in kind:
		return "outpost"
	return ""

static func harbor(port: Dictionary) -> Texture2D:
	var key := "%s:%s:%s:%s:%s:%s:%s" % [port.get("name",""),port.get("kind",""),port.get("commerce",0),port.get("industry",0),port.get("port",0),port.get("fort",0),int(port.get("damage",0)) >= HARBOR_DAMAGE_THRESHOLD]
	if harbor_cache.has(key):
		return harbor_cache[key]
	if harbor_cache.size() >= 96:
		harbor_cache.erase(harbor_cache.keys()[0])
	var plate: String = harbor_scene(port)
	if plate.is_empty():
		harbor_cache[key] = _harbor_diagram(port)
		return harbor_cache[key]
	var title: String = str(port.get("name",""))
	if not _named_harbor_profile(title).is_empty():
		var art: Texture2D = _gallery_texture(plate) if HARBOR_GALLERY.data.has(title) else load(harbor_painting(plate)) as Texture2D
		if art == null:
			harbor_cache[key] = _harbor_diagram(port)
			return harbor_cache[key]
		if int(port.get("damage",0)) < HARBOR_DAMAGE_THRESHOLD:
			return art
		# Render a subdued damage state from the current development artwork, never the archive photo.
		# Explicitly duplicate the image so CPU-backed textures cannot share mutable pixel data.
		var damaged: Image = art.get_image().duplicate()
		if damaged.is_compressed() and damaged.decompress() != OK:
			return art
		damaged.convert(Image.FORMAT_RGBA8)
		damaged.adjust_bcs(0.80,0.92,0.35)
		harbor_cache[key] = ImageTexture.create_from_image(damaged)
		return harbor_cache[key]
	var art := load(harbor_painting(plate)) as Texture2D
	var image: Image = art.get_image()
	if image.is_compressed() and image.decompress() != OK:
		return art
	image.convert(Image.FORMAT_RGBA8)
	var w: int = image.get_width()
	var h: int = image.get_height()
	# Keep the original shoreline painting; build the facility silhouettes onto the quay.
	for g in range(3):
		var field: String = ["commerce","industry","port"][g]
		var step: int = maxi(8,w/41)
		var baseline: int = h-13
		for i in range(clampi(int(port.get(field,0)),0,5)):
			var x: int = w/2 + w*g/6 + i*step
			var height: int = 9 + (i%3)*3
			_rect(image,x,baseline-height,step-3,height,["#c1aa83","#99a9a1","#6c8b96"][g])
			_rect(image,x,baseline-height-2,step-3,3,"#ded0a7")
			_rect(image,x+3,baseline-4,3,2,"#374844")
			if g == 1:
				_rect(image,x+step-6,baseline-height-7,2,6,"#c3b18a")
			elif g == 2:
				_rect(image,x+1,baseline+2,step-4,2,"#c2b49a")
	harbor_cache[key] = ImageTexture.create_from_image(image)
	return harbor_cache[key]

# The web export includes these files as compact WebP bytes. Decode only the selected harbor.
static func _gallery_texture(scene: String) -> Texture2D:
	if gallery_cache.has(scene):
		return gallery_cache[scene]
	var texture := _read_compact_texture(GALLERY_DIR + scene + ".portart")
	if texture == null:
		return null
	if gallery_cache.size() >= 12:
		gallery_cache.erase(gallery_cache.keys()[0])
	gallery_cache[scene] = texture
	return texture

const PAPANIKOLIS_DECK_SOURCE := "https://www.iwm.org.uk/collections/item/object/205147007"
const PAPANIKOLIS_DECK := "res://assets/named-fleet-gallery/papanikolis-1942-deck.shipart"

const KOUNTOURIOTIS_AERIAL := "res://assets/named-fleet-gallery/kountouriotis-aerial-detail.shipart"
const KOUNTOURIOTIS_SOURCE := "https://www.searchculture.gr/aggregator/edm/ELIA/000100-22_463327?language=en"
const SHIP_DETAIL_ART := {
	"grPapanikolis":{"art":PAPANIKOLIS_DECK,"source":PAPANIKOLIS_DECK_SOURCE,"title":"갑판 삽화","caption":"함정 전체가 아닌 선수·갑판 장면 · 기록 사진 참고 창작 삽화\nImperial War Museums A 13738 · 1942"},
	"grKountouriotis":{"art":KOUNTOURIOTIS_AERIAL,"source":KOUNTOURIOTIS_SOURCE,"title":"항공 장면 삽화","caption":"항공 사진 참고 창작 삽화 · 기록 사진이나 함정 제원 도해가 아닙니다.\nE.L.I.A. / MIET 463327 · 출처 사진 CC BY 4.0","license_url":"https://creativecommons.org/licenses/by/4.0/"}
}

const RECORD_DETAIL_ART := {
	"port:콘스탄차":{"art":GALLERY_DIR+"ro-constanta-quay-1937.portart","title":"콘스탄차 부두 · 1937년 기록 참고","source":"https://www.landesarchiv-bw.de/plink/?f=5-204344-1","caption":"Willy Pragher / Landesarchiv Baden-Württemberg, Staatsarchiv Freiburg W 134 Nr. 012173 (CC BY 4.0)의 항만 기록을 참고한 독립 창작 장면. 원본 사진 미수록, 기존 기본·개발 장면과 별도.","license_url":"https://creativecommons.org/licenses/by/4.0/"},
	"port:팔마":{"art":GALLERY_DIR+"es-palma-detail.portart","title":"팔마 항만 · 전간기 창작 상세","source":"https://www.portsdebalears.com/sites/default/files/libros/cronica_balears_cat_v2.pdf#page=137","caption":"발레아레스 항만공사 역사 자료와 1919년 팔마 항만 풍경을 참고한 창작 삽화. 기본·확장 그림과 별도입니다."},
	"port:툴롱":{"art":GALLERY_DIR+"toulon-bonnot-rade-detail.portart","title":"툴롱 항만 · 1870–1900년 지형 참고","source":"https://commons.wikimedia.org/wiki/File:Gezicht_op_de_haven_van_Toulon,_RP-F-F19913.jpg","caption":"Lina Bonnot / Rijksmuseum RP-F-F19913 (CC0) 지형을 참고한 창작 삽화. 전시 사진이 아니며 기존 기본·확장과 별도입니다.","license_url":"https://creativecommons.org/publicdomain/zero/1.0/"},
	"port:발파라이소":{"art":GALLERY_DIR+"valparaiso-1930s-harbor.portart","title":"발파라이소 부두 · 1930년 무렵","source":"https://www.fotografiapatrimonial.cl/Fotografia/Detalle/18926","caption":"Einar Altschwager / Fotografía Patrimonial PFB-103 자료를 참고한 창작 삽화. 기존 기본·확장 그림과 별도입니다."},
	"port:트롬쇠":{"art":GALLERY_DIR+"tromso-atelier-kk-harbor-detail.portart","title":"트롬쇠 부두 · 1930–1933년 자료 참고","source":"https://marcus.uib.no/instance/postcard/ubb-bs-pkn-01310.html","caption":"Atelier KK / 베르겐 대학교 도서관 UBB-BS-PKN-01310 소장 엽서 참고 창작 삽화. 기존 기본·확장 그림과 별도입니다."},
	"port:트론헤임":{"art":GALLERY_DIR+"trondheim-1930s-river-view.portart","title":"트론헤임 강변 · 1930–1936년 자료 참고","source":"https://commons.wikimedia.org/wiki/File:211_Trondheim_-_no-nb_digifoto_20150623_00300_bldsa_PK16775.jpg","caption":"노르웨이 국립도서관 PK16775, 촬영자 불명. 시가지와 강을 참고한 창작 조망이며 군항 기록 사진이 아닙니다."},
	"port:크리스티안산":{"art":GALLERY_DIR+"kristiansand-historic-quay.portart","title":"크리스티안산 부두 · 1900–1915년 자료 참고","source":"https://marcus.uib.no/instance/photograph/ubb-bros-01479.html","caption":"Lauritz Johan Bekker Larsen / 베르겐 대학교 도서관 UBB-BROS-01479 기록 참고 창작 삽화. 전시 사진이 아니며 기존 기본·확장 그림과 별도입니다."},
	"port:베르겐":{"art":GALLERY_DIR+"bergen-vagen-atk-5085.portart","title":"베르겐 내항 · 1935–1939년 기록 참고","source":"https://marcus.uib.no/instance/photograph/ubb-kk-pk-5085.html","caption":"Vågen 수면에서 본 내항 · Atelier KK / 베르겐 대학교 도서관 UBB-KK-PK-5085 기록을 참고한 창작 삽화. 기존 기본·확장 그림과 별도입니다."},
	"port:마르세유":{"art":GALLERY_DIR+"marseille-vieux-port-1927.portart","title":"마르세유 구항 · 1927년 기록 참고","source":"https://gallica.bnf.fr/ark:/12148/btv1b53178742m","caption":"마르세유 구항과 운반교 · 1927년 Agence Rol 기록을 참고한 창작 삽화. 프랑스 국립도서관 EI-13 (1425)."},
	"ship:ukRFA Abbeydale":{"art":NAMED_FLEET_DIR+"rfa-abbeydale.shipart","title":"애비데일 외관 삽화","source":"https://www.historicalrfa.org/rfa-abbeydale","caption":"Historical RFA 사진 참고 창작 삽화 · 원본 사진 촬영일 미상."},
	"ship:dkHavmanden":{"art":NAMED_FLEET_DIR+"havmanden-period.shipart","title":"하브만덴 외관 삽화","source":"https://www.navalhistory.dk/Danish/Skibene/H/Havmanden%281938%29.htm","caption":"Orlogsmuseet 기록 사진 참고 창작 삽화 · 원본 사진이나 제원 도해가 아닙니다."},
	"port:리스본":{"art":GALLERY_DIR+"lisbon-cais-das-colunas-period.portart","title":"리스본 부두 삽화","source":"https://commons.wikimedia.org/wiki/File:Embarca%C3%A7%C3%B5es_no_Tejo_junto_ao_Cais_das_Colunas_1939_Foto_n%C3%A3o_identificada_1.jpg","caption":"카이스 다스 콜루나스 · 1939년 이전 기록 사진을 참고한 창작 삽화. 리스본 시립기록관 PT/AMLSB/ACU/000465."},
	"person:Ioannis Toumbas":{"art":NAMED_PORTRAIT_DIR+"toumbas-later-life-bio.personart","title":"툼바스 말년 삽화","source":"https://www.searchculture.gr/aggregator/edm/ELIA/000100-22_429955","caption":"말년 민간 복장 참고 삽화 · 전시 초상이 아닙니다. 원본: 안토니오스 파차보스 / E.L.I.A.–MIET (CC BY 4.0).","license_url":"https://creativecommons.org/licenses/by/4.0/"},
	"ship:dkDragen":{"art":NAMED_FLEET_DIR+"dragen-period-ship.shipart","title":"드라겐 외관 삽화","source":"https://www.navalhistory.dk/Danish/Skibene/D/Dragen%281930%29.htm","caption":"Orlogsmuseet 기록 사진을 참고한 창작 삽화 · 기록 사진이나 함정 제원 도해가 아닙니다."}
}

static func record_detail_entry(kind: String, key: String) -> Dictionary:
	var entry: Dictionary = RECORD_DETAIL_ART.get(kind+":"+key,{})
	return entry if not entry.is_empty() and FileAccess.file_exists(entry["art"]) else {}

static func record_detail_texture(kind: String, key: String) -> Texture2D:
	var entry := record_detail_entry(kind,key)
	return null if entry.is_empty() else _read_compact_texture(entry["art"])

static func ship_detail_entry(key: String) -> Dictionary:
	var entry: Dictionary = SHIP_DETAIL_ART.get(key,{})
	return entry if not entry.is_empty() and FileAccess.file_exists(entry["art"]) else {}

static func ship_detail_texture(key: String) -> Texture2D:
	var entry := ship_detail_entry(key)
	return null if entry.is_empty() else _read_compact_texture(entry["art"])

static func papanikolis_deck_available() -> bool:
	return FileAccess.file_exists(PAPANIKOLIS_DECK)

static func papanikolis_deck() -> Texture2D:
	return _read_compact_texture(PAPANIKOLIS_DECK)

static func named_ship_has_reference(key: String) -> bool:
	var profile: Variant = NAMED_FLEET.data.get(key,{})
	if not profile is Dictionary:
		return false
	var reference := str(profile.get("reference",""))
	var verified_refs := {"deZ23":"https://ts.archivfuehrer-kolonialzeit.de/index.php/tabellarische-beschreibungen-der-schiffe-der-deutschen-marinen-seit-dem-17-jahrhundert-sonstige-schiffe", "deZ24":"https://ts.archivfuehrer-kolonialzeit.de/index.php/tabellarische-beschreibungen-der-schiffe-der-deutschen-marinen-seit-dem-17-jahrhundert-sonstige-schiffe", "deZ25":"https://ts.archivfuehrer-kolonialzeit.de/index.php/tabellarische-beschreibungen-der-schiffe-der-deutschen-marinen-seit-dem-17-jahrhundert-sonstige-schiffe", "deU-96":"https://sammlung.buchheimmuseum.de/werk/sw_01107_3", "deU-99":"https://www.bild.bundesarchiv.de/dba/de/search/?query=Bild+101II-MW-0951-24A", "itDa Vinci":"https://www.marina.difesa.it/media-cultura/editoria/bollettino/Documents/2011/dicembre/manzari_i_sommergibili_italiani.pdf#page=84", "dkRota":"https://navalhistory.dk/Danish/Skibene/R/Rota%281920%29.htm", "itTarvisio":"https://www.marina.difesa.it/noi-siamo-la-marina/pilastro-operativo/mezzi/mezzi-storici/Pagine/naviglio_ausiliario/tarvisio.aspx", "grKatsonis":"https://www.hmmuseum.gr/en-us/Activities/Publications/Printed-Publications/ArticleID/555/-1---Submarine-Y1-Lambros-Katsonis", "esHuesca":"https://armada.defensa.gob.es/archivo/rgm/2006/200604.pdf#page=76","esTeruel":"https://armada.defensa.gob.es/archivo/rgm/2006/200604.pdf#page=77","frLot":"https://www.servicehistorique.sga.defense.gouv.fr/sites/default/files/2019-09/SHDAA_REP_5I_NO_960_1854_1954.pdf#page=14","zaParktown":"https://navalheritagetrust.co.za/digests/","noGyller":"https://krigsseilerregisteret.no/skip/946122","zaSouthern Maid":"https://ditsong.org.za/en/model-of-the-minesweeper-hmsas-southern-barrier/","zaSouthern Isles":"https://ditsong.org.za/en/model-of-the-minesweeper-hmsas-southern-barrier/","clOrella":"https://www.armada.cl/tradicion-e-historia/unidades-historicas/o/destructor-orella-2","clRiquelme":"https://www.armada.cl/tradicion-e-historia/unidades-historicas/r/destructor-riquelme","clHyatt":"https://www.armada.cl/tradicion-e-historia/unidades-historicas/h/destructor-hyatt-2","ptLima":"https://arquivohistorico.marinha.pt/details?detailsType=Description&ht=registo&id=33148","ukRFA Abbeydale":"https://www.historicalrfa.org/rfa-abbeydale","dkHavmanden":"https://www.navalhistory.dk/Danish/Skibene/H/Havmanden%281938%29.htm","dkDragen":"https://www.navalhistory.dk/Danish/Skibene/D/Dragen%281930%29.htm","dkHvalen":"https://navalhistory.dk/Danish/Skibene/H/Hvalen%281931%29.htm","noÆger":"https://krigsseilerregisteret.no/en/skip/32863","usEnterprise":"https://www.archives.gov/research/military/navy-ships/aircraft-carriers.html","brTupi":"https://repositoriodphdm.marinha.mil.br/handle/ripcmb/847393", "brMarcílio Dias":"https://www.marinha.mil.br/dphdm/sites/www.marinha.mil.br.dphdm/files/MarcilioDiasContratorpedeiro1943-1965.pdf", "brCarioca":"https://www.marinha.mil.br/dphdm/sites/www.marinha.mil.br.dphdm/files/CariocaNavioMineiroCorveta1939-1960.pdf", "grVasilefs Georgios":"https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-89000/NH-89019.html", "grPsara":"https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-89000/NH-89019.html", "noUredd":"https://www.krigsseilerregisteret.no/en/skip/315499", "grHydra":"https://laskaridisfoundationarchives.org/omeka/pdfs/navagia/HYDRA.pdf#page=6", "nlPiet Hein": "https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-80000/NH-80907.html", "grVasilissa Olga": "https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-89000/NH-89012.html"}
	verified_refs["thMaeklong"] = "https://www.navy.mi.th/ijdo2"
	verified_refs["suSteregushchy"] = "https://www.rgakfd.ru/funds/25/steregushchiy-eskadrennyy-minonosec-krasnoznamennogo-baltiyskogo-flota-1939"
	verified_refs["zaSouthern Seas"] = "https://www.sandefjordshistorie.no/shipping/ship/12048"
	verified_refs["zaProtea"] = "https://krigsseilerregisteret.no/skip/434759"
	verified_refs["grKountouriotis"] = "https://eaan.gr/wp-content/uploads/2024/10/m182.pdf#page=18"
	verified_refs["suGnevny"] = "https://guides.rusarchives.ru/funds/25/gnevnyy-eskadrennyy-minonosec-krasnoznamennogo-baltiyskogo-flota-1938"
	verified_refs["suParizhskaya Kommuna"] = "https://navalmuseum.ru/collection/special/documspetz?id=526"
	verified_refs["suShch-304"] = "https://guides.rusarchives.ru/terms/25/2403/shch"
	verified_refs["suL-3"] = "https://victorymuseum.ru/about/museum-collection/armament/rubka-podvodnoy-lodki-minnogo-zagraditelya-l-3-frunzovets-ii-serii/"
	verified_refs["suS-13"] = "https://collectionerus.ru/collections/transport-calendar/7547/"
	verified_refs["suLeningrad"] = "https://1418museum.ru/eksponaty/24_exb-0202/"
	verified_refs["suSoobrazitelny"] = "https://russiainphoto.ru/photos/181696/"
	verified_refs["thPhlai Chumphon"] = "https://nac1.navy.mi.th/ze7mlrdkni7l"
	verified_refs["grPapanikolis"] = "https://www.searchculture.gr/aggregator/edm/DigWAR/000181-1173/files/173"
	return (verified_refs.has(key) and reference == verified_refs[key]) or reference.begins_with("https://commons.wikimedia.org/wiki/File:") or (key == "clAldea" and reference == "https://arhisar.infodi.cl/items/show/16803") or (key == "nzMoa" and reference == "https://navymuseum.co.nz/explore/by-collections/ships/kiwi-moa/") or (key == "nzKiwi" and reference == "https://nzhistory.govt.nz/media/photo/hmnzs-kiwi") or (key == "auKurumba" and reference == "https://www.awm.gov.au/collection/300934")

static func named_ship_uses_historical_record(key: String) -> bool:
	var profile: Variant = NAMED_FLEET.data.get(key,{})
	return profile is Dictionary and profile.get("source_scope","") == "historical_record" and named_ship_has_reference(key)

static func named_ship_uses_sister_reference(key: String) -> bool:
	var profile: Variant = NAMED_FLEET.data.get(key,{})
	return profile is Dictionary and profile.get("source_scope","") == "sister_ship"

static func named_ship_illustration(key: String) -> Texture2D:
	var profile: Variant = NAMED_FLEET.data.get(key,"")
	var slug: String = str(profile.get("slug","")) if profile is Dictionary else str(profile)
	if slug.is_empty():
		return null
	if ship_gallery_cache.has(slug):
		return ship_gallery_cache[slug]
	var texture := _read_compact_texture(NAMED_FLEET_DIR + slug + ".shipart")
	if texture == null:
		return null
	if ship_gallery_cache.size() >= 12:
		ship_gallery_cache.erase(ship_gallery_cache.keys()[0])
	ship_gallery_cache[slug] = texture
	return texture

static func _read_compact_texture(path: String) -> Texture2D:
	if not FileAccess.file_exists(path):
		return null
	var image := Image.new()
	if image.load_webp_from_buffer(FileAccess.get_file_as_bytes(path)) != OK:
		return null
	return ImageTexture.create_from_image(image)

static func documented_portrait_path(key: String, civilian: bool) -> String:
	var entry: Dictionary = NAMED_PORTRAITS.data.get(key,{})
	if entry.is_empty() or bool(entry.get("civilian",false)) != civilian:
		return ""
	var path: String = NAMED_PORTRAIT_DIR + str(entry["slug"]) + ".personart"
	return path if FileAccess.file_exists(path) else ""

static func portrait_basis(key: String, civilian: bool) -> String:
	if documented_portrait_path(key,civilian).is_empty():
		return "역할 삽화"
	if NAMED_PORTRAITS.data.get(key,{}).get("art_basis","") == "service_record":
		return "복무 기록 참고 창작 초상"
	return "실물 사진 참고 삽화"

static func portrait_painting(key: String, civilian: bool, side: String = "") -> String:
	if key == "Chester Nimitz":
		return "res://assets/nimitz-panel.webp"
	if civilian and key == "빌헬미나":
		return "res://assets/portrait-daylight/civil-royal.webp"
	var region := "west"
	if side in ["jp","cn"]:
		region = "east"
	elif side in ["it","es","pt","tr","gr"]:
		region = "med"
	elif side == "th":
		region = "tropic"
	var dress := "civil" if civilian else "naval"
	# Stable per person: promotions change insignia, not the pictured face.
	var variant: int = 0 if civilian and region in ["med","tropic"] else posmod(key.hash(),2)
	return "res://assets/portrait-daylight/%s-%s-%d.webp" % [dress,region,variant]

static func portrait(key: String, civilian: bool, rank: int = 0, office: String = "", side: String = "", show_rank: bool = true) -> Texture2D:
	rank = clampi(rank,0,3)
	var documented := documented_portrait_path(key,civilian)
	var asset := documented if not documented.is_empty() else portrait_painting(key,civilian,side)
	var cache_key := "%s:%s:%s:%s" % [asset,rank,office,show_rank]
	if portrait_cache.has(cache_key):
		return portrait_cache[cache_key]
	var base := _read_compact_texture(documented) if not documented.is_empty() else load(asset) as Texture2D
	if base == null:
		base = load(portrait_painting(key,civilian,side)) as Texture2D
	var image := base.get_image()
	if image.is_compressed() and image.decompress() != OK:
		return base
	image.convert(Image.FORMAT_RGBA8)
	if key == "Chester Nimitz" and documented.is_empty():
		# The existing Web portrait uses the left panel of this two-panel artwork.
		image = image.get_region(Rect2i(0,0,image.get_width()/2,image.get_height()))
	var width: int = image.get_width()
	var height: int = image.get_height()
	if not civilian and show_rank:
		var y: int = height-35
		var offset: int = width/2-58
		_rect(image,offset,y-2,116,28,"#a99571")
		_rect(image,offset+1,y-1,114,26,"#203844")
		for n in range(rank+1):
			_rect(image,width/2-(rank+1)*11+22*n,y+8,17,5 if rank < 2 else 8,RANK_INKS[rank])
	if not office.is_empty():
		var mark := load("res://assets/roster/office-%s.svg" % office) as Texture2D
		if mark != null:
			var badge: Image = mark.get_image()
			badge.convert(Image.FORMAT_RGBA8)
			badge.resize(44,44,Image.INTERPOLATE_LANCZOS)
			image.blend_rect(badge,Rect2i(0,0,44,44),Vector2i(12,12))
	portrait_cache[cache_key] = ImageTexture.create_from_image(image)
	return portrait_cache[cache_key]

static func _harbor_diagram(port: Dictionary) -> Texture2D:
	var image := _base()
	var seed: int = absi(str(port.get("name","")).hash())
	var kind: String = port.get("kind","")
	# Distant coastline, layered docks, ripples and individual windows.
	for x in range(0,144,4):
		var ridge: int = 8 + int((sin(float(x+seed%31)*0.11)+1)*6)
		_rect(image,x,24-ridge,4,ridge+8,"#414f4d")
		_rect(image,x,28-ridge/2,4,ridge/2+5,"#697366")
	_rect(image,0,32,144,9,"#777c61")
	_rect(image,0,38,144,3,"#b3a688")
	_rect(image,0,41,144,2,"#545f55")
	var level: int = clampi(int(port.get("port",port.get("size",1))),1,5)
	for i in range(level):
		var x: int = 9+i*25
		var h: int = 8+(seed+i*7)%9
		_rect(image,x,35-h,18,h,"#abb1a0")
		_rect(image,x+13,35-h,5,h,"#667b76")
		_rect(image,x-2,32-h,21,3,"#b9986d")
		for dx in [3,8]:
			_rect(image,x+dx,37-h,3,4,"#30474c")
		_rect(image,x+7,41,5,12,"#aa9c81")
		_rect(image,x+10,43,1,10,"#dae1c0")
		_rect(image,x+2,53,15,2,"#566b64")
	for i in range(clampi(int(port.get("commerce",1)),1,5)):
		_rect(image,8+i*10,36,7,2,"#c7a577")
	if kind == "유전":
		for x in [22,60,100]:
			_rect(image,x,17,2,19,"#b8a77e")
			_rect(image,x-5,27,12,2,"#b8a77e")
			_rect(image,x-2,21,6,2,"#d1c09a")
			_rect(image,x-6,31,14,4,"#876e50")
	elif kind == "전초기지":
		_rect(image,103,13,18,20,"#a5a892")
		_rect(image,100,12,24,3,"#6f7967")
		_rect(image,112,6,2,8,"#b8b19b")
		_rect(image,114,6,8,3,"#c6b177")
	else:
		for i in range(clampi(int(port.get("industry",1)),1,5)):
			var x: int = 12+i*26
			_rect(image,x,12,2,21,"#bc9d69")
			_rect(image,x,12,12,2,"#bc9d69")
			_rect(image,x+10,14,1,8,"#bc9d69")
		if kind == "조선소":
			_rect(image,46,45,43,9,"#8e8873")
			_rect(image,51,46,33,4,"#343f43")
		if kind == "무역항":
			for i in range(5):
				_rect(image,84+i*8,35,6,3,["#a96b52","#b4a776","#687f79"][i%3])
	for i in range(clampi(int(port.get("fort",0)),0,3)):
		_rect(image,6+i*12,29,10,6,"#59645e")
		_rect(image,9+i*12,27,5,3,"#b1aa8b")
		_rect(image,13+i*12,28,5,1,"#d1c7a5")
	for i in range(28):
		var x: int = (i*47+seed%79)%136
		var y: int = 45+(i*7)%18
		_rect(image,x,y,4+i%4,1,"#62828a")
	if int(port.get("damage",0)) >= 40:
		for i in range(3):
			var x: int = 23+i*39
			_rect(image,x,23,10,7,"#504e45")
			_rect(image,x+2,18,7,6,"#797468")
			_rect(image,x+4,13,4,5,"#a18b6e")
	return ImageTexture.create_from_image(image)

# Original overhead naval tokens, with alpha and recognisable class silhouettes.
static func tactical_icon(spec: Dictionary) -> Texture2D:
	var image := Image.create_empty(30,18,false,Image.FORMAT_RGBA8)
	var kind: String = spec["abbr"]
	var length: int = 14+int(spec["len"])*3
	var start: int = (30-length)/2
	_rect(image,start+2,4,length-4,10,"#52656a")
	_rect(image,start,7,length,4,"#667d83")
	_rect(image,start+3,5,length-6,8,"#bbc7be")
	_rect(image,start+4,6,length-8,6,"#8e9d94")
	if kind == "CV":
		_rect(image,start+2,4,length-4,10,"#b5a98b")
		_rect(image,start+3,8,length-6,1,"#fff2b7")
		_rect(image,start+length-9,4,5,3,"#d1d9c9")
	elif kind == "SS":
		_rect(image,start+2,7,length-4,4,"#5e767b")
		_rect(image,13,6,5,6,"#d2d6c4")
	elif kind == "AO":
		for i in range(3):
			_rect(image,start+3+i*5,6,4,6,"#d8d0a7")
	else:
		_rect(image,12,6,6,6,"#eef0c9")
		for x in [start+5,start+length-8]:
			_rect(image,x,7,4,4,"#d7dabe")
			_rect(image,x-2,8,5,1,"#e9eacb")
		if kind == "BB":
			_rect(image,8,5,4,3,"#d7dabe")
	return ImageTexture.create_from_image(image)

static func insignia(key: String, rank: int) -> Texture2D:
	var image := _base()
	var tint: String = ["#3c545b","#455448","#4d5269","#5c4d41"][absi(key.hash())%4]
	_rect(image,22,13,100,39,"#ad9d79")
	_rect(image,24,15,96,35,tint)
	for i in range(clampi(rank+1,1,4)):
		_rect(image,33+i*20,23,14,17,"#e5c98d")
		_rect(image,36+i*20,26,8,11,"#8c754a")
		_rect(image,39+i*20,29,2,5,"#f0deb2")
	return ImageTexture.create_from_image(image)
