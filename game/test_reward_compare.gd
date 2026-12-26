extends SceneTree
const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")
const Combat=preload("res://combat.gd")
const Save=preload("res://checkpoint.gd")
var store=Save.new()

func snapshot(t):
	return var_to_bytes([store.fields(t.life),store.fields(t)])

func preview(t,index:int,slot:int):
	var before=snapshot(t)
	var result=t.reward_preview(index,slot)
	assert(result==t.reward_preview(index,slot))
	assert(snapshot(t)==before)
	return result

func _initialize():
	seed(913)
	var l=Life.new()
	l.begin(0)
	for i in range(3): l.choose(0)
	l.gift=""
	var t=Voyage.new(l)
	t.page="growth"
	t.advance(true)
	t.port="전투"
	var signature=Combat.Signatures.ROWS[0][0]
	t.decks[0][0]="베기"
	t.decks[0][1]="불면"
	t.decks[1][1]=signature
	t.decks[1][2]="버티기"
	t.decks[2][0]="엄호"
	var offers=[[0,"강타"],[1,"발도"],[2,"물통"],[0,"불면"],[1,signature],[-1,"베기"],[3,"베기"]]
	t.offers=offers.duplicate(true)
	assert(preview(t,0,0)=={})
	t.page="reward"
	t.selected=2
	for pair in [[-1,0],[offers.size(),0],[0,-1],[0,t.decks[0].size()],[1,0],[0,1],[1,1],[3,0],[4,2],[5,0],[6,0]]:
		assert(preview(t,pair[0],pair[1])=={},str(pair))
	for spec in [[0,0,1,false],[1,2,-1,true],[2,0,-1,false]]:
		var k=spec[0]
		var slot=spec[1]
		t.page="reward"
		t.offers=offers.duplicate(true)
		t.selected=-1
		if k==1:
			while t.reserve[k].size()+t.decks[k].size()<12: t.reserve[k].append("속공")
		if k==2:
			for i in range(20): t.reserve[k].append("엄호")
		var result=preview(t,k,slot)
		assert(result.old==t.decks[k][slot] and result.card==offers[k][1])
		assert(result.delta is int and result.delta==spec[2])
		assert(result.full is bool and result.full==spec[3])
		t.selected=k
		assert(preview(t,k,slot)==result)
		if result.full:
			var before=snapshot(t)
			t.equip(slot)
			assert(snapshot(t)==before)
		t.equip(slot,0 if result.full else -1)
		assert(t.page=="map" and t.decks[k][slot]==result.card and t.reserve[k].back()==result.old)
		assert(Combat.CARDS[t.decks[k][slot]][0]-Combat.CARDS[t.reserve[k].back()][0]==result.delta)
	print("PASS reward previews, locked slots, full and shared decks, unchanged data and equip parity")
	quit()
