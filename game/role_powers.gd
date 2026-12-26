extends RefCounted
const S=preload("res://signatures.gd")
const ROWS=preload("res://powers_sea.gd").ROWS+preload("res://powers_deck.gd").ROWS+preload("res://powers_command.gd").ROWS+preload("res://powers_final.gd").ROWS+preload("res://powers_link.gd").ROWS+preload("res://powers_reserve.gd").ROWS
const WHEN={"weak":"적 약화","exhaust":"카드 소멸","x":"X 공격 또는 그 복제","fourth":"네 번째 카드","tactic":"전술 카드","attack":"공격 카드","multi":"다단 공격","guard":"기본 방어가 있는 카드","skill":"기술 카드","shared":"공용 카드","third":"세 번째 카드","wet":"적 젖음","hurt":"행동자 부상","finish":"에너지 0","marked":"적 표식","oil":"적 기름","combo":"이번 턴 누적 2타 이상"}
static var ids=index_cards()
static func index_cards():
	var d={}
	for i in range(ROWS.size()): d[ROWS[i][0]]=i
	return d

static func job_of(index:int) -> int:
	return index/3 if index<27 else (index-27)%9

static func required(index:int) -> int:
	if index>=36: return 3+(index-36)/9
	return 2+index%3 if index<27 else 5

static func flags(base):
	var result=base.duplicate()
	for card in ids: result[card]=job_of(ids[card])!=8
	return result

static func catalog(base):
	for r in ROWS: base[r[0]]=[r[1],0,0,0]
	return base

static func eligible(owner,roles,level,chapter):
	var job=7 if owner==0 else (8 if owner==2 else roles[owner])
	var result=[]
	for i in range(ROWS.size()):
		if job_of(i)==job and mini(level,chapter)>=required(i): result.append(ROWS[i][0])
	return result

static func clue(card):
	var i=ids[card]
	return "항해 레벨 %d · %d장부터 %s 전투 보상"%[required(i),required(i),S.Skills.NAMES[job_of(i)]]

static func describe(card):
	var r=ROWS[ids[card]]
	return "%s · 지속 외 카드 사용 후 %s → %s · 턴당 1회"%["개인" if job_of(ids[card])!=8 else "해적단",WHEN[r[2]],S.EFFECTS[r[3]]%r[4]]

static func matches(c,owner,card,key):
	var stats=c.CARDS[card]
	match key:
		"exhaust": return c.exhausts(card) or card=="정리"
		"x": return card in c.X_CARDS or card in c.REPLAYS
		"fourth": return c.used==4
		"tactic": return c.category_of(card)=="전술"
		"attack": return stats[1]>0
		"multi": return stats[1]>0 and (c.echoes.get("last_x",0) if card in c.X_CARDS else stats[2])>1
		"guard": return stats[3]>0
		"skill": return c.category_of(card)=="기술"
		"shared": return owner==2
		"third": return c.used==3
		"wet": return c.wet>0
		"weak": return c.weak>0
		"hurt": return c.hp[c.actor]<c.max_hp[c.actor]
		"finish": return c.energy==0
		"marked": return c.mark>0
		"oil": return c.oil>0
		"combo": return c.hits>=2
	return false

static func after(c,owner,card):
	var pending=[]
	for key in c.echoes.get("powers",{}):
		if key not in ids or not c.has_power(key) or key in c.echoes.get("fired",[]): continue
		if matches(c,owner,card,ROWS[ids[key]][2]): pending.append(key)
	for key in pending:
		if not c.echoes.has("fired"): c.echoes.fired=[]
		c.echoes.fired.append(key)
		var r=ROWS[ids[key]]
		if r[3]=="reserve": continue
		S.apply_effect(c,c.actor if job_of(ids[key])!=8 else 2,r[3],r[4])

# Fired powers are already stored in the checkpoint. Derive the next-turn
# bonus before clearing them, even if the die selects a different actor.
static func reserved_energy(c):
	var amount=0
	for key in c.echoes.get("fired",[]):
		if key in ids and ROWS[ids[key]][3]=="reserve":
			amount+=ROWS[ids[key]][4]
	return amount
