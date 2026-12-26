extends RefCounted
const ROWS=preload("res://signatures_a.gd").ROWS+preload("res://signatures_b.gd").ROWS+preload("res://recruits_e.gd").SKILLS+preload("res://recruits_f.gd").SKILLS+preload("res://recruits_g.gd").SKILLS+preload("res://recruits_h.gd").SKILLS+preload("res://recruits_i.gd").SKILLS
const CONDITIONS={"spent_pile":"개인 버린 더미 3장 이상","thin_pile":"개인 뽑을 더미 2장 이하","shared_spent":"공용 버린 더미 2장 이상","early":"첫 2턴","late":"4턴부터","last_ally":"다른 생존 아군 체력 절반 이하","both_spent":"개인·공용 버린 더미에 각각 1장 이상","armored":"적 방어 보유","wounded_foe":"적 체력 절반 이하","exposed":"적 취약","after_shared":"공용 카드 직후","after_personal":"개인 카드 직후","tactic":"전술 직후","ashes":"소멸 더미 보유","full":"손패 합계 7장 이상","fifth":"다섯 번째 카드부터","empty_guard":"자신 방어 0","shared_hand":"공용 손패 2장 이상","many_hits":"이미 4타 이상","low_hand":"손패 합계 3장 이하","stored":"적용 중인 지속 카드 보유","always":"","wet":"적 젖음","weak":"적 약화","marked":"적 표식","oil":"적 기름","combo":"공격 직후","open":"첫 카드","third":"세 번째 카드","hurt":"자신 부상","guarded":"자신 방어 보유","finish":"끝맺음","chain":"이미 2타 이상"}
const EFFECTS={"reserve":"다음 턴 에너지 +%d","draw":"개인 %d장 뽑기","shared":"공용 %d장 뽑기","energy":"에너지 +%d","shield":"자신 방어 +%d","team":"전원 방어 +%d","heal":"현재 체력 최저 아군 %d 회복","mark":"표식 %d턴","wet":"젖음 %d턴","weak":"약화 %d턴","oil":"기름 %d턴"}
const Skills=preload("res://role_skills.gd")
static var ids=index_cards()
const Training=preload("res://skill_training.gd")
static var specs=build_specs()

static func build_specs():
	var data={}
	for row in ROWS+Skills.ROWS: data[row[0]]=row
	for row in Skills.ROWS: data[row[0]+"+"]=Training.upgrade(row)
	return data

static func index_cards():
	var data={}
	for i in range(ROWS.size()): data[ROWS[i][0]]=i
	return data

static func catalog(base):
	var data=base.duplicate()
	for row in specs.values(): data[row[0]]=row.slice(1,5)
	return data

static func describe(card):
	var r=specs[card]
	var parts=[]
	if r[2]: parts.append("피해 %d"%r[2]+("×%d"%r[3] if r[3]>1 else ""))
	if r[4]: parts.append("방어 %d"%r[4])
	parts.append(("" if r[5]=="always" else CONDITIONS[r[5]]+" → ")+EFFECTS[r[6]]%r[7])
	return " · ".join(parts)

static func active(c,card,paid):
	if card not in specs: return false
	match specs[card][5]:
		"spent_pile": return c.discard[c.actor].size()>=3
		"thin_pile": return c.piles[c.actor].size()<=2
		"shared_spent": return c.discard[2].size()>=2
		"both_spent": return not c.discard[2].is_empty() and not c.discard[c.actor].is_empty()
		"early": return c.turn in [1,2]
		"late": return c.turn>=4
		"last_ally": return c.living().any(func(k): return k!=c.actor and c.hp[k]*2<=c.max_hp[k])
		"armored": return c.armor>0
		"wounded_foe": return c.enemy_max>0 and c.enemy*2<=c.enemy_max
		"exposed": return c.vulnerable
		"after_shared": return c.echoes.get("previous_shared",false)
		"after_personal": return not c.echoes.get("previous_shared",true)
		"tactic": return c.echoes.get("previous_tactic",false)
		"ashes": return not c.ashes.is_empty()
		"full": return c.hands[c.actor].size()+c.hands[2].size()>=7
		"fifth": return c.used>=4
		"empty_guard": return c.block[c.actor]==0
		"shared_hand": return c.hands[2].size()>=2
		"many_hits": return c.hits>=4
		"low_hand": return c.hands[c.actor].size()+c.hands[2].size()<=3
		"stored": return c.echoes.get("powers",{}).keys().any(func(key):return c.has_power(key))
		"always": return true
		"wet": return c.wet>0
		"weak": return c.weak>0
		"marked": return c.mark>0
		"oil": return c.oil>0
		"combo": return c.previous_attack
		"open": return c.used==0
		"third": return c.used==2
		"hurt": return c.hp[c.actor]<c.max_hp[c.actor]
		"guarded": return c.block[c.actor]>0
		"finish": return paid>0 and paid==c.energy
		"chain": return c.hits>=2
	return false

static func apply(c,card,owner):
	var row=specs[card]
	apply_effect(c,owner,row[6],row[7])

static func apply_effect(c,owner,effect,amount):
	match effect:
		"draw": c.draw(c.actor,amount,true)
		"shared": c.draw(2,amount,true)
		"energy": c.energy+=amount
		"shield": c.grant_defense(owner,c.actor,amount)
		"team":
			for k in c.living(): c.grant_defense(owner,k,amount)
		"heal":
			var k=0
			for ally in c.living():
				if c.hp[ally]<c.hp[k]: k=ally
			c.recover([k],amount,false,owner)
		"mark": c.mark=maxi(c.mark,amount)
		"wet": c.wet=maxi(c.wet,amount)
		"weak": c.weak=maxi(c.weak,amount)
		"oil": c.oil=maxi(c.oil,amount)

const SETUPS={"메스":"sick","쇠약 가루":"sick","물통":"wet","빈틈 만들기":"exposed","돌파 명령":"exposed","밑간":"oil","비구름":"wet","물대포":"wet","밀물 강타":"wet","표식탄":"mark","연막":"weak","안개 장막":"weak"}

# A hint describes the current hand only. Never simulate a play or consume RNG.
static func reward_hint(decks:Array,owner:int,slot:int,card:String) -> String:
	if card not in specs: return ""
	var rule=specs[card][5]
	if rule not in ["exposed","wet","weak","oil","marked"]: return ""
	var needed="mark" if rule=="marked" else rule
	var helpers=PackedStringArray()
	for source in range(decks.size()):
		if owner!=2 and source!=owner and source!=2: continue
		for j in range(decks[source].size()):
			if source==owner and j==slot: continue
			var name=decks[source][j]
			var label="공용 " if source==2 else "개인 "
			if SETUPS.get(name)==needed: label+=name
			elif name in specs and specs[name][6]==needed:
				label+=name+(" (조건부)" if specs[name][5]!="always" else "")
			else: continue
			if label not in helpers: helpers.append(label)
	return CONDITIONS[rule]+" 연계 후보 · "+("없음" if helpers.is_empty() else ", ".join(helpers))

static func hand_hint(c,owner,index,source=null):
	var key=c.hands[owner][index]
	if key not in specs:
		if c.basic_rules(key).is_empty(): return ""
		return plan_hint(c,owner,index,key,"",source).strip_edges()
	var row=specs[key]
	var rule=row[5]
	if rule=="always": return ""
	var ready=active(c,key,c.price(owner,index))
	var text=("연계 충족" if ready else "연계 대기")+" · "+CONDITIONS[rule]
	match rule:
		"early","late": text+=" (현재 %d턴)"%c.turn
		"thin_pile": text+=" (남은 카드 %d장)"%c.piles[c.actor].size()
		"spent_pile","shared_spent","both_spent": text+=" (개인 %d장 · 공용 %d장)"%[c.discard[c.actor].size(),c.discard[2].size()]
		"armored": text+=" (현재 방어 %d)"%c.armor
		"wounded_foe": text+=" (체력 %d 이하)"%floori(c.enemy_max*0.5)
		"chain","many_hits": text+=" (현재 %d타)"%c.hits
		"fifth","third","open": text+=" (다음 %d번째)"%(c.used+1)
		"shared_hand": text+=" (현재 %d장)"%c.hands[2].size()
		"low_hand","full": text+=" (현재 %d장)"%(c.hands[c.actor].size()+c.hands[2].size())
		"finish": text+=" (비용 %d / 에너지 %d)"%[c.price(owner,index),c.energy]
		"stored": text+=" · 지속 카드를 먼저 설치하세요" if not ready else ""
	if ready: return text
	return plan_hint(c,owner,index,key,text,source)

static func plan_hint(c,owner,index,key,text,source):
	var plan=c.chain_plan(owner,index,true)
	if plan.is_empty(): return text
	var setup=c.hands[plan.owner][plan.index]
	var line=setup+" → "+key
	if plan.shortfall>0: return text+"\n"+line+" · 에너지 %d 부족"%plan.shortfall
	if source!=null:
		source.slot=Vector2i(plan.owner,plan.index)
		source.ending=plan.get("ending",{})
	if plan.has("damage"): line+="\n연계 피해 %d · 잔여 에너지 %d"%[plan.damage,plan.energy]
	if plan.get("poison",0)>0: line+=" · 중독 3 × %d턴"%plan.poison
	return text+"\n지금 연계 가능 · "+line
