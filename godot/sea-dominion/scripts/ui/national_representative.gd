extends RefCounted

const ARCHIVE = preload("res://data/web_entity_archive.json")
const PAINTINGS = preload("res://data/named_portrait_gallery.json")
const UNIFORMED = [
	"장제스", "샤를 드골", "카를 되니츠", "카를 구스타프 만네르헤임",
	"프란시스코 프랑코", "오스카르 카르모나", "페드로 파블로 라미레스",
	"에델미로 파렐", "얀 스뮈츠", "크리스티안 10세", "도조 히데키",
]

static func at_date(side: String, date_code: int) -> Array:
	var active: Array = []
	for row in ARCHIVE.data["leaders"].get(side, []):
		if date_code >= int(row[0]):
			active = row
	return active

static func portrait_key(name: String) -> String:
	return "Karl Dönitz" if name == "카를 되니츠" else name

static func civilian(name: String) -> bool:
	var painting: Dictionary = PAINTINGS.data.get(portrait_key(name), {})
	return bool(painting.get("civilian", not name in UNIFORMED))

static func dress_label(name: String) -> String:
	if name == "다마스키노스":
		return "성직자 복장"
	return "민간 복장" if civilian(name) else "제복"

static func office_mark(side: String, title: String) -> String:
	for term in ["국왕", "여왕", "천황", "황제"]:
		if term in title and not ("총리" in title or "섭정" in title):
			return "royal"
	if "대통령" in title or "총통" in title or "국가원수" in title:
		return "state-us" if side == "us" else "state"
	# This is a role symbol, not a claim to reproduce the historic coat of arms.
	return "government"

const CABINET = preload("res://data/cabinet_leadership.json")

static func leadership(side: String, date_code: int) -> Dictionary:
	var representative: Array = at_date(side,date_code)
	var cabinet: Array = []
	if date_code >= 193901 and date_code <= 194512:
		var fixed: Array = CABINET.data["fixed_head"].get(side,[])
		if not fixed.is_empty():
			representative = [193901,fixed[0],fixed[1]]
		for row: Array in CABINET.data["cabinet"].get(side,[]):
			if date_code >= int(row[0]):
				cabinet = row
	if not cabinet.is_empty() and not representative.is_empty() and cabinet[1] == representative[1]:
		cabinet = []
	return {"head":representative,"cabinet":cabinet}
