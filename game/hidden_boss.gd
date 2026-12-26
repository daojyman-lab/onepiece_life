extends RefCounted

const BOSSES = [
	["폭풍을 삼킨 가오리",650,"폭풍핵","5장 보스 격파"],
	["산호성의 문지기",690,"산호성","유물 5개 보유"],
	["달그늘의 추적자",670,"검은달","재회 기록 2개 확보"],
	["새벽을 잊은 등대지기",710,"백야","서로 다른 사건 5개 경험"]
]

static func eligible(t) -> Array:
	if t.chapter!=5 or t.port!="보스" or t.page!="ending": return []
	if t.boons.has("trial_id") or t.boons.has("trial_result"): return []
	var ids=[]
	for victory in t.victories:
		if victory[0]==5 and victory[3]:
			ids.append(0)
			break
	if t.relic_count()>=5: ids.append(1)
	if t.journal.size()>=2: ids.append(2)
	var events={}
	for id in t.boons.get("visited_events",[]): events[id]=true
	if events.size()>=5: ids.append(3)
	return ids

static func start(t,id:int) -> bool:
	if id not in eligible(t): return false
	t.boons.trial_id=id
	t.boons.trial_health=t.health.duplicate()
	t.boons.trial_foe=t.foe.duplicate()
	t.foe=BOSSES[id].slice(0,3)
	t.health=t.maximum.duplicate()
	t.page="fight"
	return true

static func finish(t,c) -> bool:
	if t.page!="fight" or t.chapter!=5 or t.port!="보스" or c==null: return false
	var id=t.boons.get("trial_id",-1)
	if id not in range(BOSSES.size()) or t.boons.has("trial_result"): return false
	if not t.boons.has("trial_health") or not t.boons.has("trial_foe"): return false
	# A voluntary retreat counts as the run's single trial attempt.
	t.boons.trial_result=[id,c.enemy<=0 and c.hp[0]>0,c.turn]
	t.health=t.boons.trial_health
	t.foe=t.boons.trial_foe
	for key in ["trial_id","trial_health","trial_foe"]: t.boons.erase(key)
	t.page="ending"
	return true
