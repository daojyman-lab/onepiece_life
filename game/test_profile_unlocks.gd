extends SceneTree
const Voyage=preload("res://voyage.gd")
const Life=preload("res://childhood.gd")
const Save=preload("res://checkpoint.gd")
func _initialize():
	seed(2026)
	var life=Life.new()
	for i in range(3): life.choose(i)
	var t=Voyage.new(life)
	var save=Save.new()
	t.page="growth"
	t.advance(true)
	t.enter("선술집")
	var legacy={"version":1,"origin":save.fields(life),"trip":save.fields(t)}
	legacy.origin.erase("crew_level")
	var old=save.decode(legacy)
	assert(old[0].crew_level==1)
	for job in range(7):
		assert(old[1].candidate_profile(job)==job*3+posmod(hash([life.events,life.homes,t.chapter,t.step,job]),3))
	var reached={}
	for level in range(1,14):
		life.crew_level=level
		for sample in range(300):
			t.step=sample
			for job in range(7):
				var id=t.candidate_profile(job)
				assert(Voyage.Profiles.role(id)==job and Voyage.Profiles.level(id)<=level)
				var deck=t.candidate_deck(job)
				assert(deck.size()==8 and deck[0]==Voyage.Combat.ROLE_DECK[job][0])
				assert(Voyage.Profiles.DATA[id][3] in deck)
				reached[id]=true
		assert(reached.size()==mini(100,7*(2+level)))
	t.step=0
	for seed_id in range(100):
		life.events=[seed_id,(seed_id+1)%100]
		if t.candidate_profile(2)>=84: break
	t.candidates=[2]
	t.choose_recruit(2)
	t.sign_on()
	var id=t.boons.profiles[3]
	assert(id>=84)
	var signature=Voyage.Combat.Signatures.ROWS[id][0]
	assert(t.decks[3][5]==signature)
	t.page="inventory"
	t.inventory_owner=3
	t.reserve[3]=["강타"]
	t.bag_slot=0
	t.exchange(5)
	assert(t.decks[3][5]==signature and t.reserve[3]==["강타"])
	t.page="map"
	t.bag_slot=-1
	var snap={"version":1,"origin":save.fields(life),"trip":save.fields(t)}
	assert(save.decode(snap)[1].crew_name(3)==t.crew_name(3))
	var forged=bytes_to_var(var_to_bytes(snap))
	forged.trip.decks[3][5]=Voyage.Combat.Signatures.ROWS[0][0]
	assert(save.decode(forged).is_empty())
	snap.origin.crew_level=1
	assert(save.decode(snap).is_empty())
	print("PASS 13 crew unlock tiers, legacy offers, locked profile validation and persistence")
	quit()
