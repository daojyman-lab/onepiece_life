extends RefCounted

const NAMES={2:"포갑판 조준경",3:"지휘탑 신호등",4:"철갑 회전축",5:"기함의 동력핵"}

static func _durability(chapter:int) -> int:
	return 2 if chapter<4 else 3

static func setup(c) -> void:
	if c.chapter not in NAMES or c.echoes.has("part_hp"): return
	c.echoes.part_hp=_durability(c.chapter)

static func can_strike(c) -> bool:
	return c.echoes.get("part_hp",0)>0 and c.enemy>0 and c.hp[0]>0 and c.energy>=1 and c.echoes.get("part_turn",-1)!=c.turn

static func strike(c) -> bool:
	if not can_strike(c): return false
	c.energy-=1
	c.echoes.part_hp-=1
	c.echoes.part_turn=c.turn
	return true

static func modify(c,action:Array) -> Array:
	var result=action.duplicate()
	if c.echoes.get("part_hp",-1)==0 and result[1]>0 and result[2]>0:
		result[2]=maxi(1,result[2]-2)
	return result

static func valid(c) -> bool:
	if not c.echoes.has("part_hp"): return not c.echoes.has("part_turn")
	if c.chapter not in NAMES or c.echoes.has("trial_id") or c.get("kind") in ["전투","강적"]: return false
	var remaining=c.echoes.part_hp
	var maximum=_durability(c.chapter)
	if not remaining is int or remaining<0 or remaining>maximum: return false
	if remaining==maximum: return not c.echoes.has("part_turn")
	var last=c.echoes.get("part_turn")
	return last is int and last>=maximum-remaining and last<=c.turn

static func detail(c) -> String:
	if not c.echoes.has("part_hp") or c.chapter not in NAMES: return ""
	var name=NAMES[c.chapter]
	if c.echoes.part_hp==0: return name+" 파괴 · 적 타격당 피해 −2 (최소 1)"
	var state="이번 턴 타격 완료" if c.echoes.get("part_turn",-1)==c.turn else "공격 가능" if can_strike(c) else "에너지 부족"
	return "%s 내구도 %d/%d · %s"%[name,c.echoes.part_hp,_durability(c.chapter),state]

static func brief(chapter:int) -> String:
	if chapter not in NAMES: return ""
	return "%s · 턴당 한 번 에너지 1로 타격 · %d회 타격 시 적 타격당 피해 −2 (최소 1)"%[NAMES[chapter],_durability(chapter)]
