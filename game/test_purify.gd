extends SceneTree
const Voyage=preload("res://voyage.gd")
const Life=preload("res://childhood.gd")
const Save=preload("res://checkpoint.gd")

func _initialize():
	seed(373)
	var life=Life.new()
	for i in range(3): life.choose(i)
	var save=Save.new()
	for id in range(54,62):
		var t=Voyage.new(life)
		t.page="growth"
		t.advance(true)
		t.road[0]=["사건"]
		t.events=[id]
		t.enter("사건")
		t.decks[0].append_array(["심해의 낙인","후유증","불면","빚 독촉"])
		t.boons.pacts=["심해의 낙인","후유증","불면","빚 독촉"]
		t.boons.aftershock=2
		t.gold=9
		var before=var_to_bytes(save.fields(t))
		assert("불면" in Voyage.Events.preview(t))
		t.resolve(true)
		assert(before==var_to_bytes(save.fields(t)))
		t.gold=10
		t.resolve(true)
		assert(t.page=="map" and t.gold==0 and t.boons.aftershock==2)
		assert(t.decks[0].slice(-3)==["심해의 낙인","후유증","빚 독촉"])
		assert("불면" in t.history.back() and "불면" in t.boons.pacts)
		var snap={"version":1,"origin":save.fields(life),"trip":save.fields(t)}
		assert(save.decode(snap)[1].boons.event_choices[id]==1)
		var entry=preload("res://settlement.gd").build(t,false)
		assert(entry.event_choices[id]==1)
		snap.trip.boons.event_choices[id]=4
		assert(save.decode(snap).is_empty())
		assert(entry.event_choices[id]==1)
	print("PASS eight purification events, fee, priority, protected curses and restored history")
	quit()
