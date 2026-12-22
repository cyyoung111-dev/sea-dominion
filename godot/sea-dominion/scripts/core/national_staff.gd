extends RefCounted
# Game appointments are inferred from the existing sourced roster; only exact
# documented office/period matches are described as historical offices.
const ROSTER = preload("res://data/naval_roster.json")
const SPECIALISTS = preload("res://data/council_specialists.json")
const NETWORK = preload("res://data/historic_opening_network.json")
const ROLES := ["operations","finance","diplomacy","logistics","administration","intelligence","shipyard"]
const SKILLS := {"operations":["command","maneuver"],"finance":["publicFinance","politics"],"diplomacy":["diplomacy","politics"],"logistics":["logistics","command"],"administration":["politics","logistics"],"intelligence":["intel","command"],"shipyard":["navalEngineering","logistics"]}

# Start-of-month interpretation, conservative at transitions. Official naval
# history / museum and archive records, not game-rating evidence.
const OFFICE_TERMS := [
	["us","operations","Harold Stark",193908,194204,"해군작전부장","https://www.history.navy.mil/browse-by-topic/people/chiefs-of-naval-operations/admiral-harold-r--stark.html"],
	["us","operations","Ernest King",194204,194512,"해군작전부장","https://www.history.navy.mil/browse-by-topic/people/chiefs-of-naval-operations/fleet-admiral-ernest-j--king.html"],
	["uk","operations","Dudley Pound",193907,194309,"제1해군경","https://www.rmg.co.uk/collections/objects/rmgc-object-208352"],
	["uk","operations","Andrew Cunningham",194311,194601,"제1해군경","https://www.rmg.co.uk/collections/objects/rmgc-object-14115"],
	["de","operations","Erich Raeder",193601,194302,"해군총사령관","https://www.bundesarchiv.de/im-archiv-recherchieren/archivgut-recherchieren/nach-themen/schwere-und-mittlere-kampfschiffe-der-reichs-und-kriegsmarine-1919-1945/"],
	["de","operations","Karl Dönitz",194302,194505,"해군총사령관","https://www.bundesarchiv.de/themen-entdecken/online-entdecken/themenbeitraege/die-welt-klagt-an-ns-verbrecher-vor-gericht/"],
	["it","operations","Domenico Cavagnari",193507,194012,"해군참모총장","https://www.marina.difesa.it/media-cultura/editoria/marivista/Documents/supplementi/Una_storia_Strategica.pdf#page=128"],
	["it","operations","Arturo Riccardi",194101,194308,"해군참모총장","https://www.marina.difesa.it/media-cultura/editoria/marivista/Documents/supplementi/Supplemento_n_8_9_del_1989.pdf#page=129"],
	["it","operations","Raffaele de Courten",194308,194607,"해군참모총장","https://www.marina.difesa.it/noi-siamo-la-marina/organizzazione/csm/csmm/Pagine/RaffaeleDeCOURTEN.aspx"],
	["su","operations","Nikolai Kuznetsov",193909,194601,"해군인민위원","https://www.prlib.ru/history/2075675"],
	["ar","diplomacy","Segundo Storni",194307,194310,"외무장관","https://www.cancilleria.gob.ar/es/institucional/patrimonio/archivo-historico-de-cancilleria/atencion-usuarios/cancilleres"],
	["pt","operations","Américo Tomás",194410,194501,"해군장관","https://www.museu.presidencia.pt/pt/conhecer/presidentes-da-republica-biografias/presidentes-da-ditadura/americo-tomas/"] ]

static func known(person: String, side: String) -> bool:
	return (ROSTER.data["people"]+SPECIALISTS.data["people"]).any(func(p):return p["en"]==person and p["side"]==side)

static func specialist(person: String, side: String, year: int, month: int = 0) -> Dictionary:
	for p: Dictionary in SPECIALISTS.data["people"]:
		if p["en"]!=person or p["side"]!=side or not ROLES.has(p["expertise"]):continue
		var start:int=int(p["start"]);var end:int=int(p["end"])
		if (month>0 and year*100+month>=start and year*100+month<end) or (month==0 and year*100+12>=start and year*100+1<end):
			return p
	return {}

static func entry(person: String, side: String, year: int, month: int = 0) -> Dictionary:
	if person=="Dudley Pound" and side=="uk" and (year>1943 or (year==1943 and month>=11)):return {}
	for p: Dictionary in ROSTER.data["people"]:
		if p["en"]!=person or p["side"]!=side:continue
		var born:int=int(ROSTER.data["birth_years"].get(person,0))
		var dates:Array=ROSTER.data["person_dates"].get(person,[born,9999])
		if year>=maxi(int(dates[0]),born+18) and year<int(dates[1]):return p
	return specialist(person,side,year,month)

static func candidates(side: String, date: Array) -> Array:
	var people:Array=[];var seen:Dictionary={}
	for p: Dictionary in ROSTER.data["people"]+SPECIALISTS.data["people"]:
		var key:String=p["en"]
		if p["side"]!=side or seen.has(key):continue
		var available:=entry(key,side,int(date[0]),int(date[1]))
		if available.is_empty():continue
		seen[key]=true;people.append(available)
	return people

static func allowed(person: String, side: String, date: Array, role: String) -> bool:
	if not ROLES.has(role):return false
	var p:=entry(person,side,int(date[0]),int(date[1]))
	if p.is_empty():return false
	# A specialist outside the regular roster is only eligible for their own
	# documented professional category; do not turn a minister into an admiral.
	if p.has("office") and ROLES.has(p.get("expertise","")):return p["expertise"]==role
	if not p.has("command") and p.get("expertise","")!=role:return false
	return true

static func historical(side: String, date: Array, role: String, person: String = "") -> Dictionary:
	var key: String="%04d%02d:%s" % [int(date[0]),int(date[1]),side]
	var rule:Dictionary=NETWORK.data["starts"].get(key,{})
	for row:Array in rule.get("staff",[]):
		if row[0]==role and (person.is_empty() or row[1]==person):
			return {"person":row[1],"office":row[2],"source":NETWORK.data["sources"].get(row[3],[])}
	var code:int=int(date[0])*100+int(date[1])
	for term:Array in OFFICE_TERMS:
		if term[0]==side and term[1]==role and (person.is_empty() or term[2]==person) and code>=int(term[3]) and code<int(term[4]):
			return {"person":term[2],"office":term[5],"source":["공식 기관 재임 기록",term[6]]}
	for p:Dictionary in SPECIALISTS.data["people"]:
		if p["side"]==side and p["expertise"]==role and p.has("office") and (person.is_empty() or p["en"]==person) and code>=int(p["start"]) and code<int(p["end"]):
			return {"person":p["en"],"office":p["office"],"source":["공식 기관 재임 기록",p["source"]]}
	return {}

static func pick(side: String, date: Array, role: String, occupied: Array, skip: String = "") -> String:
	var exact:=historical(side,date,role)
	var name:String=exact.get("person","")
	if name!=skip and not name.is_empty() and not occupied.has(name) and allowed(name,side,date,role):return name
	var best:float=-1;var result:=""
	for p:Dictionary in candidates(side,date):
		name=p["en"]
		if name==skip or occupied.has(name) or not allowed(name,side,date,role):continue
		var s:=specialist(name,side,int(date[0]),int(date[1]))
		var keys:Array=SKILLS[role]
		var rating:float=float(p.get(keys[0],p.get("politics",50)))*0.7+float(p.get(keys[1],50))*0.3
		if s.get("expertise","")==role:rating+=200.0
		elif ROSTER.data["person_dates"].has(name):rating+=15.0
		elif ROSTER.data["birth_years"].has(name):rating+=5.0
		if rating>best or (rating==best and name<result):best=rating;result=name
	return result

static func opening(side: String, date: Array) -> Dictionary:
	var assignments:Dictionary={}
	# Reserve exact historical/specialist appointments before game-score fills.
	for role:String in ROLES:
		var name:String=historical(side,date,role).get("person","")
		if not name.is_empty() and not assignments.values().has(name) and allowed(name,side,date,role):assignments[role]=name
	for role:String in ROLES:
		if assignments.has(role):continue
		for p:Dictionary in SPECIALISTS.data["people"]:
			var name:String=p["en"]
			if p["side"]==side and p["expertise"]==role and not assignments.values().has(name) and allowed(name,side,date,role):
				if not specialist(name,side,int(date[0]),int(date[1])).is_empty():assignments[role]=name;break
	for role:String in ROLES:
		if assignments.has(role):continue
		var name:=pick(side,date,role,assignments.values())
		if not name.is_empty():assignments[role]=name
	return assignments

static func office_row(side: String, date: Array, role: String, person: String) -> Dictionary:
	var p:=entry(person,side,int(date[0]),int(date[1]))
	if p.is_empty():return {"role":role,"person":"","name":"대행 · 실명 미확인","basis":"vacant"}
	var exact:=historical(side,date,role,person)
	var s:=specialist(person,side,int(date[0]),int(date[1]))
	return {"role":role,"person":person,"name":p["name"],"basis":"historical" if not exact.is_empty() else ("specialist" if s.get("expertise","")==role else ("game" if ROSTER.data["person_dates"].has(person) else "period_unverified")),"office":exact.get("office",""),"source":exact.get("source",[]) if not exact.is_empty() else s.get("source","")}

static func sanitize(raw: Variant, side: String, date: Array) -> Dictionary:
	var result:Dictionary={}
	if not raw is Dictionary:return result
	for role:String in ROLES:
		var person:Variant=raw.get(role,"")
		if person is String and not result.values().has(person) and allowed(person,side,date,role):result[role]=person
	return result
