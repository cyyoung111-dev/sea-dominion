extends RefCounted
# Abstract game economy only: monthly civilian/industrial demand and a
# bounded civilian goods exchange, not measured real-world fuel forecasts.
const KEYS := ["steel","food","oil","parts"]
const TARGETS := {"steel":110,"food":125,"oil":60,"parts":85}
const PRICES := {"steel":3,"food":2,"oil":4,"parts":4}
const SALE_CAP := 8
const MONTH_CAP := 24

static func demand(ports:Array, side:String, fleet_lengths:Array) -> Dictionary:
	var owned:int=0
	var levels:int=0
	for port:Dictionary in ports:
		if port["owner"]!=side:continue
		owned+=1
		levels+=int(port.get("size",1))
	var ships:float=0.0
	for length in fleet_lengths:
		ships+=maxf(0.0,float(length))
	# Fleet lengths are game hull ratings, not physical ships or engineering units.
	var scale:int=ceili(ships/8.0)
	return {"steel":owned+ceili(levels*0.4)+scale,"food":owned*3+levels+scale,
		"oil":ceili(owned/5.0)+scale,"parts":owned+scale}

static func consume(economy, wanted:Dictionary) -> Dictionary:
	var used:Dictionary={};var unmet:Dictionary={}
	for key:String in KEYS:
		var ask:int=maxi(0,int(wanted.get(key,0)))
		var paid:int=mini(ask,maxi(0,int(economy.resources[key])))
		economy.resources[key]=int(economy.resources[key])-paid
		used[key]=paid;unmet[key]=ask-paid
	return {"demand":wanted.duplicate(),"used":used,"unmet":unmet}

static func player_port_cap(game) -> int:
	# A visible turn-level loss ceiling in the fictional game; AI other
	# actions and AI-vs-AI changes remain available. Do not count neutral ports.
	var n:int=game.ports.filter(func(p):return p["owner"]==game.side).size()
	var max_loss:int=int({"easy":2,"normal":3,"hard":4,"expert":5}.get(game.ai.difficulty,3))
	if game.economy.strategy_balance_v2:
		var ceiling:int=int({"easy":1,"normal":2,"hard":3,"expert":4}.get(game.ai.difficulty,2))
		return maxi(1,mini(ceiling,ceili(n*0.10)))
	return maxi(1,mini(max_loss,ceili(n*0.15)))

static func treaty_quote(game,peer:String,remaining:int=SALE_CAP) -> Dictionary:
	if not game.ai.economies.has(peer) or not game.diplomacy.relation(game.side,peer) in ["ally","peace","truce"]:return {}
	if not game.ports.any(func(p):return p["owner"]==game.side) or not game.ports.any(func(p):return p["owner"]==peer):return {}
	var buyer=game.ai.economies[peer]
	var target_usage:Dictionary=demand(game.ports,peer,game.naval.lengths(peer))
	var seller_usage:Dictionary=demand(game.ports,game.side,game.naval.lengths(game.side))
	var offer:Dictionary={}
	for key:String in KEYS:
		# Explicit player routes take priority, even paused routes. A treaty
		# provides bounded surplus exports only; never incurs a new player purchase.
		if game.trade.routes.any(func(r):return r["partner"]==peer and r["resource"]==key):continue
		var reserve:int=maxi(int(game.trade.limits(key)[0]),int(seller_usage[key])*2)
		var available:int=maxi(0,int(game.economy.resources[key])-reserve)
		var target:int=maxi(int(TARGETS[key]),int(target_usage[key])*3)
		var gap:int=maxi(0,target-int(buyer.resources[key]))
		var price:int=PRICES[key]
		var amount:int=mini(mini(SALE_CAP,remaining),mini(available,mini(gap,mini(9999-int(buyer.resources[key]),maxi(0,floori(float(buyer.gold-75)/price))))))
		if amount<=0:continue
		var cash:int=amount*price
		if offer.is_empty() or cash>int(offer["cash"]):
			offer={"peer":peer,"resource":key,"amount":amount,"price":price,"cash":cash,"reserve":reserve}
	return offer

static func treaty_exports(game) -> Array[Dictionary]:
	var result:Array[Dictionary]=[]
	var remaining:int=MONTH_CAP
	var peers:Array=game.government.treaties.duplicate();peers.sort()
	for peer:String in peers:
		if remaining<=0:break
		var offer:=treaty_quote(game,peer,remaining)
		if offer.is_empty():continue
		var buyer=game.ai.economies[peer]
		var key:String=offer["resource"];var amount:int=offer["amount"];var cash:int=offer["cash"]
		game.economy.resources[key]-=amount
		buyer.resources[key]+=amount
		buyer.gold-=cash;game.economy.gold+=cash
		remaining-=amount
		result.append(offer)
	return result

static func resource_report(record:Dictionary) -> Dictionary:
	var raw:Variant=record.get("resource_usage")
	if not raw is Dictionary:return {}
	var out:Dictionary={}
	for section:String in ["demand","used","unmet"]:
		var row:Variant=raw.get(section)
		if not row is Dictionary or row.size()!=KEYS.size():return {}
		out[section]={}
		for key:String in KEYS:
			var v:Variant=row.get(key)
			if not (v is int or v is float) or not is_finite(float(v)) or v!=floorf(float(v)) or v<0 or v>9999:return {}
			out[section][key]=int(v)
	for key:String in KEYS:
		if out["demand"][key]!=out["used"][key]+out["unmet"][key]:return {}
	return out

static func export_report(game,record:Dictionary) -> Array[Dictionary]:
	var raw:Variant=record.get("treaty_exports")
	var out:Array[Dictionary]=[]
	if not raw is Array or raw.size()>game.participants.size():return out
	var peers:Dictionary={};var total:int=0
	for row:Variant in raw:
		if not row is Dictionary:return []
		var peer:Variant=row.get("peer");var key:Variant=row.get("resource")
		if not peer is String or peer==game.side or not game.participants.has(peer) or peers.has(peer) or key not in KEYS:return []
		for field:String in ["amount","price","cash","reserve"]:
			var v:Variant=row.get(field)
			if not (v is int or v is float) or not is_finite(float(v)) or v!=floorf(float(v)) or v<0 or v>9999:return []
		var amount:int=int(row["amount"]);var price:int=int(row["price"])
		if amount<1 or amount>SALE_CAP or price!=int(PRICES[key]) or int(row["cash"])!=amount*price:return []
		total+=amount
		if total>MONTH_CAP:return []
		peers[peer]=true
		out.append({"peer":peer,"resource":key,"amount":amount,"price":price,"cash":amount*price,"reserve":int(row["reserve"])})
	return out
