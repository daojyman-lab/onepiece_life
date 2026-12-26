extends RefCounted

const NAMES={2:"부두 경비정",3:"사막의 방패병",4:"빙벽 수호대",5:"기함 호위선"}

static func setup(c) -> void:
	if c.chapter in NAMES and not c.echoes.has("trial_id") and not c.echoes.has("support_hp"):
		c.echoes.support_hp=-1

static func advance(c) -> void:
	if c.echoes.get("support_hp",0)==-1 and c.echoes.get("phase",1)>=2:
		c.echoes.support_hp=c.chapter

static func attack(c) -> void:
	if c.echoes.get("support_hp",0)<=0: return
	c.echoes.support_hp-=1
	if c.echoes.support_hp==0: c.energy+=1

static func armor(c) -> int:
	return c.chapter+2 if c.echoes.get("support_hp",0)>0 else 0

static func valid(c) -> bool:
	if not c.echoes.has("support_hp"): return true
	if c.chapter not in NAMES or c.echoes.has("trial_id") or c.get("kind") in ["전투","강적"]: return false
	var hp=c.echoes.support_hp
	var phase=c.echoes.get("phase",1)
	if not hp is int or not phase is int or phase<1 or phase>(2 if c.chapter<4 else 3): return false
	if phase==1: return hp==-1
	return hp>=0 and hp<=c.chapter

static func detail(c) -> String:
	if not c.echoes.has("support_hp") or c.chapter not in NAMES: return ""
	var hp=c.echoes.support_hp
	if hp<0: return brief(c.chapter)
	if hp==0: return NAMES[c.chapter]+" 격퇴 완료"
	return "%s %d/%d · 적 방어 +%d · 공격 카드 1장당 −1 · 격퇴 시 에너지 +1"%[NAMES[c.chapter],hp,c.chapter,armor(c)]

static func brief(chapter:int) -> String:
	if chapter not in NAMES: return ""
	return "2단계에 %s 합류 · 적 방어 +%d · 공격 카드 %d장으로 격퇴 시 에너지 +1"%[NAMES[chapter],chapter+2,chapter]
