extends RefCounted

const Combat=preload("res://combat.gd")

static func available(t,owner:int) -> bool:
	return t.life.talent==92 and not t.boons.has("awakening_used") and owner!=2 and owner in range(t.decks.size())

static func preview(t,owner:int) -> Dictionary:
	if not available(t,owner): return {}
	var priority=[owner]
	for k in [0,2]+range(t.decks.size()):
		if k<t.decks.size() and k not in priority: priority.append(k)
	for k in priority:
		for slot in range(t.decks[k].size()):
			var card=t.decks[k][slot]
			if card.ends_with("+") or not Combat.CARDS.has(card+"+"): continue
			return {"owner":k,"slot":slot,"card":card,"upgraded":card+"+"}
	return {}

static func apply(t,owner:int) -> String:
	if not available(t,owner): return ""
	var result=preview(t,owner)
	t.boons.awakening_used=1
	if result.is_empty(): return ""
	t.decks[result.owner][result.slot]=result.upgraded
	return result.upgraded
