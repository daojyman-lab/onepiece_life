extends RefCounted
const Combat=preload("res://combat.gd")

static func _target(k:int) -> String:
	if k==0: return "선장"
	if k==2: return "전원"
	return "동료 %d" % (1 if k==1 else k-1)

static func _attack(c) -> String:
	var action=c.plan()
	var who=_target(action[0])
	var amount=str(action[2]) if action[1]==1 else "%d×%d" % [action[2],action[1]]
	var dodgers=[]
	var mist=[]
	for k in c.living():
		if c.will_dodge(k): dodgers.append(k)
		elif action[0] in [k,2] and c.mist_ready(k):
			c.echoes.mist_spent.append(k)
			if action[0]==2 or action[1]>1:
				mist.append("%s 첫 타격 %d" % [_target(k),maxi(0,action[2]-6)])
	if not mist.is_empty(): amount+=" (%s)" % ", ".join(mist)
	if not dodgers.is_empty():
		c.echoes.dodged.append_array(dodgers)
		if action[2]==0: return who+" 회피"
		var names=PackedStringArray()
		for k in dodgers: names.append(_target(k))
		amount+=" (%s 회피)" % ", ".join(names)
	return who+" "+amount

static func _tip(c) -> String:
	match c.kind:
		"폭풍핵": return "매 턴 연타 · 약화로 타격마다 피해를 줄이세요."
		"산호성": return "행동 후 방어 %d 획득 · 관통과 빙결로 방어를 돌파하세요."%c.enemy_guard_gain()
		"검은달": return "주기 두 번째 공격 뒤 선장 체력 −5 (최소 1) · 방어를 무시합니다."
		"백야": return "세 번째 공격 뒤 체력 16 회복 · 그 전에 공격을 집중하세요."
		"분신 방어": return "매 턴 방어 %d 획득 · 관통 공격으로 체력을 노리세요." % c.enemy_guard_gain()
		"연격": return "2턴에 세 번 공격합니다. 약화로 타격마다 피해를 줄이세요."
		"포격": return "3턴에 에너지 2를 남겨 포격을 약화하세요."
		"강공","낙뢰": return "3턴 피해에 +5가 반영됩니다. 직전에 약화를 거세요."
		"독무": return "3턴마다 선장 체력 −3 (최소 1) · 방어로 막을 수 없습니다."
		"갈증": return "회복량 −2 · 방어를 먼저 확보하세요."
		"한파": return "2턴과 3턴은 전원 공격입니다. 공동 방어를 준비하세요."
		"흡수": return "행동 후 체력 5 회복 · 공격을 한 턴에 집중하세요."
		"광역": return "3턴에 전원 공격 · 공동 방어와 약화를 준비하세요."
	return "공격 대상에 맞춰 방어하세요."

static func lines(t) -> Array:
	if t.chapter<2 or t.chapter>5 or t.boss.size()<3: return []
	# No shuffle or random actor draw with empty piles and just one eligible actor.
	var c=Combat.new(null,[1,0],[[],[],[]])
	c.chapter=t.chapter
	c.kind=t.boss[2]
	c.hp=t.health.duplicate()
	c.echoes={"haki":t.boons.get("haki",{}).duplicate(true),"dodged":[],
		"fruits":t.boons.get("fruits",{}).duplicate(true),"mist_spent":[]}
	c.echoes.boss_resist=true
	if t.get("life"): c.echoes.ascension=t.life.ascension
	var attacks=PackedStringArray()
	for phase in range(1,4):
		c.turn=phase
		attacks.append(_attack(c))
	return [
		"%s   ·   체력 %d   ·   %s" % [t.boss[0],t.boss[1],c.kind],
		"첫 3턴 예고   %s   ·   3턴 주기" % " → ".join(attacks)+(" · 매 4턴 전원 공격" if c.echoes.get("ascension",0)>=9 else ""),
		_tip(c),
		"빙결 저항   젖음 + 얼음 → 방어 −5, 약화 1턴 · 보스는 계속 행동합니다."
	]
