extends RefCounted

static func scaled_health(chapter:int,base:int) -> int:
	return roundi(base*[1.0,1.0,1.25,1.75,1.35,1.6][chapter]) if chapter in range(2,6) else base

static func cutoff(maximum:int,percent:int) -> int:
	return maximum*percent/100

static func milestones(chapter:int,maximum:int) -> String:
	var points=[]
	for percent in thresholds(chapter): points.append(str(cutoff(maximum,percent)))
	return "단계 전환 체력 "+ " / ".join(points) if not points.is_empty() and maximum>0 else ""

static func thresholds(chapter:int) -> Array:
	match chapter:
		2,3: return [50]
		4,5: return [65,30]
	return []

static func _phase(c) -> int:
	if not c.echoes.get("boss_resist",false): return 0
	var limits=thresholds(c.chapter)
	if limits.is_empty(): return 0
	return clampi(c.echoes.get("phase",1),1,1+limits.size())

# Only the turn boundary commits phase changes. Never recalculate a shown attack.
static func pending(c) -> int:
	var phase=_phase(c)
	if phase==0 or c.enemy_max<=0: return phase
	var limits=thresholds(c.chapter)
	while phase<=limits.size() and c.enemy<=cutoff(c.enemy_max,limits[phase-1]):
		phase+=1
	return phase

static func advance(c) -> void:
	var phase=pending(c)
	if phase>0: c.echoes.phase=phase

static func modify(c,action:Array) -> Array:
	var result=action.duplicate()
	var phase=_phase(c)
	if phase<=1 or result[1]<=0: return result
	result[2]+=phase-1
	if phase==3 and c.turn%3==1: result[0]=2
	return result

static func detail(c) -> String:
	var phase=_phase(c)
	if phase==0: return ""
	var limits=thresholds(c.chapter)
	var text="보스 %d/%d단계" % [phase,limits.size()+1]
	if phase<=limits.size():
		text+=" · 다음 단계 체력 %d%% 이하" % limits[phase-1]
		if c.enemy_max>0: text+=" (%d)"%cutoff(c.enemy_max,limits[phase-1])
	else: text+=" · 최종 단계"
	var upcoming=pending(c)
	if upcoming>phase: text+=" · 다음 턴 %d단계"%upcoming
	return text

static func brief(chapter:int) -> String:
	match chapter:
		2,3: return "체력 50% 이하 · 다음 턴부터 타격당 피해 +1"
		4,5: return "체력 65%·30% 이하 · 다음 턴부터 타격당 +1·+2 · 3단계는 주기 첫 공격도 전원 대상"
	return ""
