extends SceneTree
const C=preload("res://combat.gd")
const P=C.RolePowers
const Voyage=preload("res://voyage.gd")
const Life=preload("res://childhood.gd")
const Save=preload("res://checkpoint.gd")
func _initialize():
	assert(P.ids.size()==63)
	var save=Save.new()
	for id in range(P.ROWS.size()):
		var r=P.ROWS[id]
		var key:String=r[0]
		var job=id/3 if id<27 else (id-27)%9
		var owner=0 if job==7 else (2 if job==8 else 1)
		var life=Life.new()
		for i in range(3): life.choose(i)
		life.card_level=2+id%3 if id<27 else (5 if id<36 else (3 if id<45 else (4 if id<54 else 5)))
		var t=Voyage.new(life)
		t.page="growth"
		t.chapter=life.card_level-1
		t.advance(true)
		if owner==1: t.roles[1]=job
		assert(key not in P.eligible(owner,t.roles,life.card_level-1,t.chapter))
		assert(key not in P.eligible(owner,t.roles,life.card_level,t.chapter-1))
		t.enter("전투")
		var f=t.fight()
		f.enemy=0
		t.reserve[owner]=C.CARDS.keys().filter(func(n): return n!=key)
		t.victory(f)
		t.reserve[owner]=[]
		t.selected=t.offers.find([owner,key])
		assert(t.selected>=0,key)
		t.equip(2)
		t.road[t.step]=["전투"]
		t.enter("전투")
		var c=t.fight()
		c.actor=1 if owner==1 else 0
		c.energy=10
		c.enemy=100
		c.hp=[10,15]
		c.hands=[[],[],[]]
		c.hands[owner]=[key]
		c.play(owner,0)
		assert(c.has_power(key) and not c.echoes.has("fired"),key)
		var source=2 if r[2]=="shared" else c.actor
		var card={"exhaust":"연막","x":"폭풍 연타","tactic":"전투 준비","guard":"버티기","multi":"난무","combo":"난무","skill":"물통"}.get(r[2],"베기")
		c.hands[source]=[card]
		if id>=27:
			c.piles[c.actor]=C.START[0].duplicate()
			c.piles[2]=C.START[2].duplicate()
		if r[2]=="fourth": c.used=3
		if r[2]=="third": c.used=2
		if r[2]=="finish": c.energy=1
		c.weak=1 if r[2]=="weak" else 0
		c.mark=1 if r[2]=="marked" else 0
		c.oil=1 if r[2]=="oil" else 0
		c.wet=1 if r[2]=="wet" else 0
		var energy=c.energy-c.price(source,0)
		var block=c.block[c.actor]+C.CARDS[card][3]+(c.guard if c.actor==0 and r[2]=="guard" else 0)
		if job==6 and card=="난무": block+=3 # 격투가의 3타 방어
		c.play(source,0)
		assert(c.echoes.get("fired",[])==[key],key)
		match r[3]:
			"energy": assert(c.energy==energy+r[4],key)
			"mark","weak": assert(c.get(r[3])==r[4],key)
			"heal": assert(c.hp[0]==10+r[4],key)
			"shield","team": assert(c.block[c.actor]==block+r[4],key)
			"shared": assert(c.hands[2].size()==r[4],key)
			"draw": assert(c.hands[c.actor].size()==r[4]+(3 if card=="전투 준비" else 0),key)
		var snap={"version":1,"origin":save.fields(life),"trip":save.fields(t),"combat":save.fields(c)}
		var loaded=save.decode(bytes_to_var(var_to_bytes(snap)))
		assert(loaded.size()==3 and loaded[2].echoes.fired==[key],key)
		var resumed=loaded[2]
		var before=var_to_bytes(save.fields(resumed))
		P.after(resumed,source,card)
		assert(before==var_to_bytes(save.fields(resumed)),key)
		var invalid=bytes_to_var(var_to_bytes(snap))
		invalid.trip.decks[owner][2]="베기"
		assert(save.decode(invalid).is_empty())
		var duplicate=bytes_to_var(var_to_bytes(snap))
		duplicate.combat.echoes.fired.append(key)
		assert(save.decode(duplicate).is_empty())
		if r[3]=="reserve":
			assert(P.reserved_energy(resumed)==1 and c.energy==energy,key)
			resumed.echoes.erase("fired")
			seed(191)
			resumed.start_turn()
			seed(191)
		c.start_turn()
		if r[3]=="reserve": assert(c.energy==resumed.energy+1 and P.reserved_energy(c)==0,key)
		assert(not c.echoes.has("fired"),key)
	# Mark converts to weakness after the hit. Weakness powers wait for the next card.
	var relay=C.new(null,[],C.START,[-1,3])
	relay.actor=1
	relay.energy=8
	relay.hands=[[],["관절 노리기","탄창 교체 신호","표식탄","삼점 사격","삼점 사격"],[]]
	relay.play(1,0)
	relay.play(1,0)
	relay.play(1,0)
	assert(relay.weak==1 and relay.echoes.fired==["관절 노리기"])
	var energy_before=relay.energy
	relay.play(1,0)
	assert(relay.energy==energy_before and "탄창 교체 신호" in relay.echoes.fired)
	relay.play(1,0)
	assert(relay.energy==energy_before-1)
	var chain=C.new()
	chain.actor=0
	chain.energy=5
	chain.hands=[["함대 일제 전개","폭풍 연타"],[],["기억의 파도"]]
	chain.play(0,0)
	assert(chain.preview_guard(0,0)==[5,5])
	chain.play(0,0)
	assert(chain.preview_guard(2,0)==[5,5])
	assert(chain.block==[5,5])
	chain.play(2,0)
	assert(chain.block==[5,5])
	chain=C.new()
	chain.actor=1
	chain.energy=6
	chain.hands=[[],["검집 속 여력","빚 독촉"],["정리"]]
	chain.play(1,0)
	chain.play(2,0)
	assert(chain.energy==4 and chain.ashes==["빚 독촉"])
	var combo=C.new()
	combo.actor=1
	combo.energy=8
	combo.hands=[[],["쌍검의 박자","난무","난무"],["삼박자 노젓기"]]
	combo.play(1,0)
	combo.play(2,0)
	assert(not combo.echoes.has("fired"))
	var paid=combo.price(1,0)
	combo.play(1,0)
	assert(combo.energy==4-paid+2 and combo.echoes.fired.size()==2)
	var remaining=combo.energy-combo.price(1,0)
	combo.play(1,0)
	assert(combo.energy==remaining)
	print("PASS 63 role powers, rewards, triggers, turn reset and save validation")
	quit()
