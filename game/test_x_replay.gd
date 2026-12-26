extends SceneTree

const Combat=preload("res://combat.gd")

func setup():
	var c=Combat.new()
	c.actor=0
	c.enemy=150
	c.energy=3
	c.hands=[["폭풍 연타"],[],["기억의 파도","재점화"]]
	for i in range(2):
		assert(not c.can_play_at(2,i))
		assert(c.preview_damage(2,c.hands[2][i])==0)
	c.play(0,0)
	assert(c.enemy==138 and c.energy==0 and c.hits==3)
	assert(c.can_play_at(2,0) and not c.can_play_at(2,1))
	assert(c.preview_damage(2,"재점화")==0)
	return c

func replay(slot:int):
	var c=setup()
	var card=c.hands[2][slot]
	if slot==1: c.energy=2
	assert(c.can_play_at(2,slot))
	var before=c.energy
	assert("에너지 %d 지불"%before in c.choice_options(2,slot)[0][1])
	var damage=c.preview_damage(2,card)
	assert(damage==12-slot*4 and c.preview_damage(2,card)==damage)
	assert(c.energy==before and c.enemy==138 and c.hits==3)
	c.play(2,slot)
	assert(c.discard[2].back()==card and c.echoes.plays[card]==1)
	assert(c.enemy==138-damage and c.energy==0 and c.hits==6-slot)
	c.energy=3
	c.hands[2]=["기억의 파도","재점화"]
	for i in range(2):
		assert(not c.can_play_at(2,i) and c.preview_damage(2,c.hands[2][i])==0)
		c.play(2,i)
	assert(c.enemy==138-damage and c.energy==3 and c.hands[2].size()==2)
	c.hands[0]=["폭풍 연타"]
	c.play(0,0)
	assert(c.can_play_at(2,0) and c.preview_damage(2,"기억의 파도")==12)

func checkpoint_case():
	var save=preload("res://checkpoint.gd").new()
	var life=preload("res://childhood.gd").new()
	life.card_level=5
	for i in range(3): life.choose(0)
	var trip=preload("res://voyage.gd").new(life)
	trip.chapter=2
	trip.page="growth"
	trip.advance(true)
	trip.decks[2][0]="만선 포격"
	trip.decks[2][1]="기억의 파도"
	trip.enter("전투")
	var c=trip.fight()
	c.hands[2]=["만선 포격","기억의 파도"]
	c.piles[2]=trip.decks[2].slice(2)
	c.energy=3
	c.play(2,0)
	var snap={"version":1,"origin":save.fields(life),"trip":save.fields(trip),"combat":save.fields(c)}
	var decoded=save.decode(snap.duplicate(true))
	assert(decoded.size()==3)
	var restored=decoded[2]
	assert(restored.can_play_at(2,0))
	restored.play(2,0)
	assert(not restored.echoes.has("replay_source"))
	for pair in [["played",false],["used",0],["plays",{}],["last_x",0],["replay_source","베기"]]:
		var broken=snap.duplicate(true)
		var section=broken.combat if pair[0] in ["played","used"] else broken.combat.echoes
		section[pair[0]]=pair[1]
		assert(save.decode(broken).is_empty())

func _initialize():
	seed(821)
	checkpoint_case()
	replay(0)
	replay(1)
	var c=setup()
	c.end_turn()
	assert(c.turn==2 and c.energy>0)
	assert(c.hands[2]==["기억의 파도","재점화"])
	for i in range(2):
		assert(not c.can_play_at(2,i) and c.preview_damage(2,c.hands[2][i])==0)
	print("PASS X replay payment, original damage, shared lock and turn reset")
	quit()
