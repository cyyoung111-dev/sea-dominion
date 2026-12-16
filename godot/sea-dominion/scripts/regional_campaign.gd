extends RefCounted

const DATA = preload("res://data/regional_campaign.json")

static func profiles() -> Dictionary:
	return DATA.data["profiles"]

static func participants(side: String, count: int, available: Array) -> Array:
	var result: Array = []
	var profile: Dictionary = profiles().get(side, {})
	if profile.is_empty() or count <= 0:
		return result
	var candidates: Array = [side]
	candidates.append_array(profile["related_nations"])
	candidates.append_array(available)
	for key in candidates:
		if key in available and not key in result:
			result.append(key)
			if result.size() == count:
				break
	return result
