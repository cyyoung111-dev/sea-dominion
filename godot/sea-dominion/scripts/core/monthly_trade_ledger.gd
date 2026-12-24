extends RefCounted
## Read-only receipts for the fictional civilian economy. Keep historical route identity
## independent of the live route list. A missing old record is never a zero receipt.
const MATERIALS := ["steel","food","oil","parts"]
const STATUSES := ["paused","blocked","canal_detour","reserve","shortage","delivered"]
const Balance = preload("res://scripts/core/strategic_balance.gd")

static func whole(v:Variant, low:int, high:int) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v)==floorf(float(v)) and v>=low and v<=high

static func rows(routes:Array, receipts:Array) -> Array:
	if routes.size()!=receipts.size() or routes.size()>4:return []
	var out:Array=[]
	for i:int in range(routes.size()):
		var r:Dictionary=routes[i]
		var x:Dictionary=receipts[i]
		var amount:int=int(x.get("amount",0))
		var price:int=int(x.get("price",0))
		out.append({"peer":r["partner"],"resource":r["resource"],"direction":r["direction"],"origin":int(r["origin"]),"destination":int(r["destination"]),"quantity":int(r["quantity"]),"status":x.get("status",""),"amount":amount,"price":price,"cash":amount*price})
	return out

static func totals(entries:Array) -> Dictionary:
	var paid:int=0
	var received:int=0
	for row:Dictionary in entries:
		if row["direction"]=="buy":paid+=int(row["cash"])
		else:received+=int(row["cash"])
	return {"paid":paid,"received":received}

static func capture(routes:Array,receipts:Array,before:int,after:int) -> Dictionary:
	var entries:=rows(routes,receipts)
	if entries.size()!=routes.size():return {}
	var sum:=totals(entries)
	var delta:int=after-before
	if delta!=int(sum["received"])-int(sum["paid"]):return {}
	return {"routes":entries,"direct_delta":delta}

static func report(game,record:Dictionary) -> Dictionary:
	var raw:Variant=record.get("trade_ledger")
	if not raw is Dictionary:return {}
	var entries:Variant=raw.get("routes")
	if not entries is Array or entries.size()>4 or not whole(raw.get("direct_delta"),-1000000000,1000000000):return {}
	var cleaned:Array=[]
	var identities:Dictionary={}
	for x:Variant in entries:
		if not x is Dictionary:return {}
		if x.get("peer")==game.side or not game.participants.has(x.get("peer")) or x.get("resource") not in MATERIALS or x.get("direction") not in ["buy","sell"] or x.get("status") not in STATUSES:return {}
		for key:String in ["origin","destination","quantity","amount","price","cash"]:
			if not whole(x.get(key),0,1000000000):return {}
		if x["origin"]>=game.ports.size() or x["destination"]>=game.ports.size() or x["quantity"]<1 or x["quantity"]>9999 or x["amount"]>x["quantity"]:return {}
		if (x["amount"]>0)!=(x["status"]=="delivered") or (x["amount"]>0 and x["price"]<=0) or int(x["cash"])!=int(x["amount"])*int(x["price"]):return {}
		var key:String="%s:%s:%s:%d:%d" % [x["peer"],x["resource"],x["direction"],x["origin"],x["destination"]]
		if identities.has(key):return {}
		identities[key]=true
		var r:Dictionary={}
		for field:String in ["peer","resource","direction","status"]:r[field]=str(x[field])
		for field:String in ["origin","destination","quantity","amount","price","cash"]:r[field]=int(x[field])
		cleaned.append(r)
	var sum:=totals(cleaned)
	if int(sum["received"])-int(sum["paid"])!=int(raw["direct_delta"]):return {}
	var treaty:Array=Balance.export_report(game,record)
	var original:Variant=record.get("treaty_exports",[])
	if not original is Array or treaty.size()!=original.size():return {}
	var exports:int=0
	for row:Dictionary in treaty:exports+=int(row["cash"])
	var actual:int=int(record["after"]["gold"])-int(record["before"]["gold"])
	var other:int=actual-int(record["income"])+int(record["upkeep"])-int(sum["received"])+int(sum["paid"])-exports
	return {"routes":cleaned,"paid":sum["paid"],"received":sum["received"],"treaty":exports,"other":other,"net":actual,"exports":treaty}

static func find_route(entries:Array,route:Dictionary) -> Dictionary:
	for r:Dictionary in entries:
		if r["peer"]==route["partner"] and r["resource"]==route["resource"] and r["direction"]==route["direction"] and r["origin"]==route["origin"] and r["destination"]==route["destination"] and r["quantity"]==route["quantity"]:
			return r
	return {}
