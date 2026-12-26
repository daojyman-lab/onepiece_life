extends SceneTree
const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")

func snapshot(t):
	return var_to_bytes([t.page,t.step,t.decks,t.reserve,t.boons,t.gold,t.history,t.offers,t.selected])

func _initialize():
	seed(901)
	var l=Life.new()
	l.begin(0)
	for i in range(3): l.choose(0)
	l.background=1
	l.talent=0
	l.gift=""
	for extra in [-1,0,3]:
		for k in [0,1]:
			for fruit in [false,true]:
				var t=Voyage.new(l)
				var limit=15 if k==0 else 12
				assert(t.card_limit(k)==limit)
				t.reserve[k]=["불면","불꽃 주먹","속공"]
				while t.decks[k].size()+t.reserve[k].size()<limit+extra: t.reserve[k].append("강타")
				assert(t.full_deck(k)==(extra>=0))
				assert(not t.can_forget(k,0) and not t.can_forget(k,1) and t.can_forget(k,2))
				assert(not t.can_forget(-1,0) and not t.can_forget(k,-1))
				var slot=1
				if fruit:
					t.page="visit"
					t.port="상점"
					t.boons.fruit_offer="shell"
					t.gold=89
					slot=t.fruit_slot(k)
					var unpaid=snapshot(t)
					t.eat_fruit(k,2 if extra>=0 else -1)
					assert(snapshot(t)==unpaid)
					t.gold=90
				else:
					t.page="reward"
					t.offers=[[k,"전투 준비"]]
					t.selected=0
				var before=snapshot(t)
				var old=t.decks[k][slot]
				for invalid in [-2,0,1,99,-1 if extra>=0 else 2]:
					if fruit: t.eat_fruit(k,invalid)
					else: t.equip(slot,invalid)
					assert(snapshot(t)==before)
				var forget=2 if extra>=0 else -1
				if fruit:
					t.eat_fruit(k,forget)
					assert(t.gold==0 and t.boons.purchased and t.decks[k][slot]=="갑각 방벽")
				else:
					t.equip(-1,forget)
					if k==1: t.equip(0,forget)
					assert(snapshot(t)==before)
					t.equip(slot,forget)
					assert(t.decks[k][slot]=="전투 준비")
				assert(t.page=="map" and t.reserve[k].back()==old)
				assert(("속공" in t.reserve[k])==(extra<0))
				assert(t.decks[k].size()+t.reserve[k].size()==limit+maxi(extra,0))
	var t=Voyage.new(l)
	for i in range(30): t.reserve[2].append("엄호")
	assert(t.card_limit(2)==0 and not t.full_deck(2))
	t.page="reward"
	t.offers=[[2,"물통"]]
	t.selected=0
	t.equip(1,0)
	assert(t.page=="reward")
	t.equip(1)
	assert(t.page=="map" and t.reserve[2].size()==31)
	print("PASS reserve limits, atomic reward and shop replacement, protected cards, overfull and shared decks")
	quit()
