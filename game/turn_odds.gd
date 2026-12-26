extends RefCounted

const CrewStatus=preload("res://crew_status.gd")

static func reason(c) -> String:
	if c.finished(): return "전투가 끝났습니다."
	if CrewStatus.frozen(c): return "선장이 빙결 상태입니다."
	if c.played: return "카드 사용 전에만 재굴림할 수 있습니다."
	if not c.reroll: return "재굴림 횟수를 모두 사용했습니다."
	if c.living().size()<2: return "교대할 수 있는 동료가 없습니다."
	return ""

static func waited(c,k:int,reroll:bool) -> int:
	var count=c.wait_turns.get(k,0)
	if reroll: return count
	return 0 if k==c.actor else count+1

static func weight(c,k:int,reroll:bool) -> float:
	return 1.0+0.5*waited(c,k,reroll)

static func pick(c,candidates:Array) -> int:
	if candidates.size()==1: return candidates[0]
	var total=0
	for k in candidates: total+=2+c.wait_turns.get(k,0)
	var ticket=randi_range(0,total-1)
	for k in candidates:
		ticket-=2+c.wait_turns.get(k,0)
		if ticket<0: return k
	return candidates.back()

# Assumes the current survivors are still alive when the die is rolled.
static func odds(c,reroll:bool) -> Dictionary:
	if c.finished() or (reroll and reason(c)!=""): return {}
	var candidates=c.living()
	if reroll: candidates.erase(c.actor)
	var chances={}
	var total=0.0
	for k in candidates: total+=weight(c,k,reroll)
	for k in candidates: chances[k]=weight(c,k,reroll)/total
	return chances

static func echo_finishes(c,k:int) -> bool:
	return k!=c.actor and c.echoes.get("powers",{}).get("잔향",-2) in [-1,k] and c.echoes.get("echo_used",0)<2 and floori(c.echoes.get("last_attack_loss",0)*0.5)>=c.enemy

# Personal cards received, including held cards. Do not simulate the enemy turn.
static func draws(c,k:int,reroll:bool) -> int:
	if not odds(c,reroll).has(k): return 0
	var powers=c.echoes.get("powers",{})
	if echo_finishes(c,k): return 0
	var available=c.piles[k].size()+c.discard[k].size()
	var kept=c.held[k].size()
	# On a normal turn held slots follow the actor. Other cards, including
	# borrowed cards, return to their source deck on either transition.
	for i in range(c.hands[c.actor].size()):
		if not reroll and i in c.retained:
			if k==c.actor: kept+=1
		elif c.source_deck(c.actor,i)==k:
			available+=1
	var capacity=maxi(0,10-c.hands[2].size())
	var requested=maxi(0,4-kept)
	if powers.get("긴 호흡",-2) in [-1,k]:
		requested+=1
		if c.talent==27 and not c.echoes.has("talent_draw"): requested+=1
	var fresh=mini(available,requested)
	var received=mini(capacity,kept+fresh)
	if not reroll and c.echoes.has("talent_survival"):
		var shared=mini(maxi(0,2-c.hands[2].size()),c.piles[2].size()+c.discard[2].size())
		received+=mini(mini(2,available-fresh),maxi(0,capacity-received-shared))
	return received
