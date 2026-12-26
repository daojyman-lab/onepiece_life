extends RefCounted

static func snapshot(c) -> Dictionary:
	return {
		"hp":c.hp.duplicate(), "block":c.block.duplicate(),
		"enemy":c.enemy, "armor":c.armor, "energy":c.energy, "actor":c.actor
	}

static func _health(events:Array,owner:int,delta:int) -> void:
	if delta!=0:
		events.append([owner,"heal" if delta>0 else "hit",absi(delta)])

static func changes(before:Dictionary,c) -> Array:
	var events=[]
	if before.is_empty(): return events
	_health(events,-1,c.enemy-before.enemy)
	var armor_delta=c.armor-before.armor
	if armor_delta!=0:
		events.append([-1,"block" if armor_delta>0 else "break",absi(armor_delta)])
	for k in range(mini(before.hp.size(),c.hp.size())):
		if k==2: continue
		_health(events,k,c.hp[k]-before.hp[k])
		var gain=c.block[k]-before.block[k]
		if gain>0: events.append([k,"block",gain])
	return events
