extends RefCounted
const HIGH=30

static func valid(stats) -> bool:
	if not stats is Dictionary: return false
	for chapter in stats:
		if not chapter is int or chapter not in range(1,6): return false
		var row=stats[chapter]
		if not row is Dictionary: return false
		for key in ["turns","total","peak","high"]:
			if not row.get(key) is int or row[key]<0: return false
		if row.turns<1 or row.high>row.turns or row.peak>row.total: return false
		if (row.peak>=HIGH)!=(row.high>0): return false
	return true

static func merge(stats,chapter,row):
	if not stats.has(chapter): stats[chapter]={"turns":0,"total":0,"peak":0,"high":0}
	var dest=stats[chapter]
	dest.turns+=row.turns
	dest.total+=row.total
	dest.high+=row.high
	dest.peak=maxi(dest.peak,row.peak)

static func valid_combos(combos,stats) -> bool:
	if not combos is Dictionary or not valid(stats): return false
	for stage in combos:
		var combo=combos[stage]
		if not stats.has(stage) or not combo is Dictionary: return false
		if not combo.get("damage") is int or combo.damage!=stats[stage].peak or combo.damage<=0: return false
		if not combo.get("turn") is int or combo.turn<1 or combo.turn>stats[stage].turns: return false
		if not combo.get("foe") is String or not combo.get("cards") is Array or combo.cards.is_empty(): return false
		for name in combo.cards:
			if not name is String or name.is_empty(): return false
	return true

static func victory(t,c):
	if not c.echoes.has("turn_damage") or c.echoes.has("partial_damage"): return
	var row={"turns":c.turn,"total":0,"peak":0,"high":0}
	for damage in c.echoes.turn_damage.values():
		row.total+=damage
		row.peak=maxi(row.peak,damage)
		row.high+=int(damage>=HIGH)
	if not t.boons.has("damage_stats"): t.boons.damage_stats={}
	merge(t.boons.damage_stats,t.chapter,row)
	if not row.peak or row.peak<t.boons.damage_stats[t.chapter].peak: return
	var combos=t.boons.get("peak_combos",{})
	if combos.get(t.chapter,{}).get("damage",0)==row.peak: return
	combos.erase(t.chapter)
	var turn=c.echoes.turn_damage.find_key(row.peak)
	var cards=c.echoes.get("turn_cards",{}).get(turn,[])
	if not cards.is_empty() and not c.echoes.has("partial_combo"):
		combos[t.chapter]={"turn":turn,"damage":row.peak,"cards":cards.duplicate(),"foe":t.foe[0]}
	t.boons.peak_combos=combos

static func chapter_summary(t) -> String:
	var row=t.boons.get("damage_stats",{}).get(t.chapter)
	if not row or row.turns<1: return ""
	return "%d장 승리 전투 · %d턴    |    카드 피해 평균 %.1f    ·    최고 %d    ·    %d 이상 %.1f%%"%[t.chapter,row.turns,float(row.total)/row.turns,row.peak,HIGH,100.0*row.high/row.turns]

static func recap(c) -> Dictionary:
	if c.echoes.has("partial_damage"): return {}
	var result={"turns":c.turn,"high":0,"remaining":maxi(0,c.enemy),"total":0,"peak":0,"peak_turn":0,"cards":[]}
	var damage=c.echoes.get("turn_damage",{})
	for n in damage:
		var value=damage[n]
		result.total+=value
		result.high+=int(value>=HIGH)
		if value>result.peak or (value>0 and value==result.peak and n<result.peak_turn):
			result.peak=value
			result.peak_turn=n
	if result.peak_turn and not c.echoes.has("partial_combo"):
		result.cards=c.echoes.get("turn_cards",{}).get(result.peak_turn,[]).duplicate()
	return result

static func recap_lines(result) -> Array:
	if not result is Dictionary: return []
	for key in ["turns","remaining","total","peak","peak_turn"]:
		if not result.get(key) is int or result[key]<0: return []
	var lines=["%d턴 · 적 남은 체력 %d · 카드 피해 합계 %d"%[result.turns,result.remaining,result.total]]
	if result.peak>0:
		lines.append("최고 피해 %d · %d턴"%[result.peak,result.peak_turn])
		if result.get("cards") is Array and not result.cards.is_empty():
			lines.append(" → ".join(result.cards))
	return lines
