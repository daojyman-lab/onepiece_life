extends SceneTree
const V=preload("res://voyage.gd")
const Save=preload("res://checkpoint.gd")
func _initialize():
	seed(401)
	var life=preload("res://childhood.gd").new()
	for i in range(3): life.choose(i)
	var t=V.new(life)
	for key in V.Relics.Relay.CATALOG:
		assert(V.Relics.grant(t,key) and V.Relics.group(key)=="손패")
	var c=t.fight()
	c.actor=0
	c.energy=6
	c.enemy=100
	c.hands=[["베기","베기"],[],["엄호"]]
	c.piles[0]=["버티기"]
	c.piles[2]=["엄호"]
	c.play(0,0)
	var before=c.block[0]
	assert(c.preview_guard(2,0)[0]==before+11)
	c.play(2,0)
	assert(c.block[0]==before+11 and c.hands[0]==["베기","버티기"])
	var store=Save.new()
	var snap={"version":1,"origin":store.fields(life),"trip":store.fields(t),"combat":store.fields(c)}
	var restored=store.decode(bytes_to_var(var_to_bytes(snap)))
	assert(restored.size()==3)
	c=restored[2]
	var energy=c.energy
	c.play(0,0)
	assert(c.energy==energy and c.hands[2]==["엄호"])
	c.play(2,0)
	assert(c.hands[0]==["버티기"] and c.echoes.switches==3)
	c.play(0,0)
	assert(c.hands[2].is_empty())
	c.start_turn()
	for key in ["belt_used","shelf_used","switches"]: assert(not c.echoes.has(key))
	snap.combat.echoes.switches=5
	assert(store.decode(snap).is_empty())
	print("PASS relay relics, saved handoff, guard prediction and turn resets")
	quit()
