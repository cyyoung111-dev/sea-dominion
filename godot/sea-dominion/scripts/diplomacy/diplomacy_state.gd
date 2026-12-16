extends RefCounted
var relations: Dictionary = {}
func initialize(nations: Array) -> void:
	relations.clear()
	for a in nations:
		relations[a] = {}
		for b in nations:
			relations[a][b] = "ally" if a == b else "peace"
func relation(a: String, b: String) -> String:
	return relations.get(a, {}).get(b, "neutral")
func change(a: String, b: String, value: String) -> bool:
	if a == b or not relations.has(a) or not relations.has(b) or not value in ["peace", "ally", "war", "truce", "neutral"]:
		return false
	relations[a][b] = value
	relations[b][a] = value
	return true
