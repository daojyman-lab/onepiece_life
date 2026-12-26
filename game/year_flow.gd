extends RefCounted
const Training=preload("res://year_training.gd")
const FEE=15
const DUEL=["등대지기의 훈련선",88,"재회전"]
const CHALLENGE=["등대지기의 장갑 훈련선",180,"재회전"]
const GOAL=4
const SITES=["","절벽 훈련장","해안 사원"]

static func begin(t,attack):
	if t.page!="growth" or t.chapter!=3 or t.boons.has("year"): return
	t.advance(attack)
	t.page="growth"
	var cause=["밀수선의 추격을 피하려고 작은 배로 갈아탔다.","폭풍이 돛을 찢었다. 파도 너머로 동료들의 목소리가 멀어졌다.","구조 신호가 세 곳에서 동시에 울렸다. 우리는 뱃길을 나눴다."]
	var branch=t.life.memories[0].branch if not t.life.memories.is_empty() else 1
	t.boons.year_log=[cause[branch]]
	t.boons.year={"site":0,"paid":false,"index":0,"income":0}
	t.history.append("15세 · 이별 · "+cause[branch])

static func valid(t):
	var guards=t.boons.get("year_guard",[])
	if not guards is Array: return false
	for k in guards:
		if not k is int or k not in t.crew() or guards.count(k)!=1: return false
	var log=t.boons.get("year_log",[])
	if not log is Array or log.size()>9: return false
	for line in log:
		if not line is String: return false
	if t.boons.has("return_index"):
		var index=t.boons.return_index
		return index is int and index in range(t.crew().size()) and t.page=="growth" and t.chapter==4 and t.step==0 and not t.boons.has("year") and log.size()==t.crew().size()+2
	if t.port=="재회전":
		return t.page=="fight" and t.foe in [DUEL,CHALLENGE] and t.chapter==4 and t.step==0 and not t.boons.has("year") and log.size()==t.crew().size()+2
	if not t.boons.has("year"): return true
	var y=t.boons.year
	return t.chapter==4 and t.page=="growth" and t.step==0 and y is Dictionary and y.get("site") is int and y.site in range(3) and y.get("paid") is bool and y.get("index") is int and y.index in range(t.crew().size()+1) and y.get("income") is int and y.income in range(0,10*y.index+1,10) and log.size()==y.index+1

static func select_site(t,site):
	if not t.boons.has("year") or site not in [1,2]: return
	var y=t.boons.year
	if y.index<t.crew().size(): y.site=site

static func invest(t):
	if not t.boons.has("year") or t.gold<FEE: return
	var y=t.boons.year
	if y.paid or y.site==0 or y.index>=t.crew().size(): return
	t.gold-=FEE
	y.paid=true

static func choose(t,index,store_only=false):
	if not t.boons.has("year"): return
	var y=t.boons.year
	if y.site==0 or y.index>=t.crew().size() or index not in range(3 if y.paid else 2): return
	var k=t.crew()[y.index]
	var option=Training.options(t,k,y.site)[index]
	var key=option[0].get_slice(":",0)
	var value=option[0].get_slice(":",1)
	if store_only and key!="skill": return
	match key:
		"hp","reserve":
			var amount=3 if key=="hp" else 2
			t.health[k]+=amount
			t.maximum[k]+=amount
			if key=="reserve": y.income+=10
		"guard":
			if not t.boons.has("year_guard"): t.boons.year_guard=[]
			t.boons.year_guard.append(k)
		"skill":
			var skill=option[0].get_slice(":",2)
			if store_only: t.reserve[k].append(skill)
			else: t._replace_card(k,value.to_int(),skill,-1)
		"upgrade": t.decks[k][value.to_int()]+="+"
		"haki":
			if not t.boons.has("haki"): t.boons.haki={}
			if not t.boons.haki.has(k): t.boons.haki[k]=[]
			t.boons.haki[k].append(value)
		"fruit":
			if not t.boons.has("fruit_paths"): t.boons.fruit_paths={}
			t.boons.fruit_paths[k]=value
			var upgraded=preload("res://awakening.gd").apply(t,k)
			if upgraded!="": t.history.append("잠재력 · "+upgraded+" 강화")
		_: return
	var who="선장" if k==0 else t.crew_name(k)
	var line=who+"    ·    "+SITES[y.site]+"    ·    "+option[1]+(" (보관)" if store_only else "")
	t.history.append(line)
	t.boons.year_log.append(line)
	y.index+=1
	y.site=0
	y.paid=false

static func reunite(t):
	if not t.boons.has("year") or t.boons.year.index!=t.crew().size(): return
	t.gold+=t.boons.year.income
	t.boons.year_log.append("17세 · 약속한 등대에서 전원 재회")
	t.history.append(t.boons.year_log.back())
	t.boons.erase("year")
	t.boons.return_index=0

static func welcome(t,challenge=false):
	if not t.boons.has("return_index") or t.page!="growth": return
	t.boons.return_index+=1
	if t.boons.return_index<t.crew().size(): return
	t.boons.erase("return_index")
	t.port="재회전"
	t.foe=(CHALLENGE if challenge else DUEL).duplicate()
	t.page="fight"

static func prepare(c):
	# Surface a trained skill without creating cards or changing hand size.
	for k in c.living():
		for n in c.piles[k]:
			if not n.ends_with("+"): continue
			if k==c.actor:
				var slot=c.hands[k].find_custom(func(card): return card not in c.CURSES and not card.ends_with("+"))
				if slot<0: break
				c.piles[k].erase(n)
				c.piles[k].push_front(c.hands[k][slot])
				c.hands[k][slot]=n
			else:
				c.piles[k].erase(n)
				c.piles[k].append(n)
			break

static func grade(c) -> String:
	if c.hp[0]<=0: return "훈련 종료"
	if c.enemy>0: return "진행 중"
	if c.enemy_max!=CHALLENGE[1]: return "승리"
	return "목표 달성" if c.turn<=GOAL else "완주"

static func finish_duel(t,c):
	if t.page!="fight" or t.port!="재회전" or c.kind!="재회전" or not c.finished(): return
	var mode="심화 모의전" if t.foe==CHALLENGE else "등대 모의전"
	var line="%s    ·    %s    ·    %d턴"%[mode,grade(c),c.turn]
	t.boons.year_log[-1]+="    /    "+line
	t.history.append(line)
	t.port=""
	t.page="map"
