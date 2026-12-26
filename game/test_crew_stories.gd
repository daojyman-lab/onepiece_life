extends SceneTree
const Stories=preload("res://crew_stories.gd")
const Voyage=preload("res://voyage.gd")
const Life=preload("res://childhood.gd")

func _initialize():
	var expected=[
		[["gold",25],["heal",8]],[["strength",1],["defense",1]],
		[["owner",6],["heal",10]],[["gold",30],["strength",1]],
		[["captain",4],["owner",7]],[["gold",25],["defense",1]],
		[["captain",4],["owner",6]]
	]
	var names=[]
	assert(Stories.scene(-1)==[] and Stories.scene(7)==[])
	for role in range(Voyage.JOBS.size()):
		var scene=Stories.scene(role)
		assert(scene.size()==4 and scene[0] not in names and Voyage.JOBS[role] in scene[1])
		names.append(scene[0])
		for choice in range(2):
			var t=Voyage.new(Life.new())
			t.roles=[-1,1, -1,role]
			t.page="visit"
			t.port="정비"
			t.maximum=[42,30,0,30]
			t.health=[22,29,0,15]
			var before=var_to_bytes([t.history,t.items,t.decks,t.boons,t.relics,t.journal])
			var pair=expected[role][choice]
			var amount=pair[1]
			assert(str(amount) in scene[2+choice])
			var store=preload("res://checkpoint.gd").new()
			var snapshot=var_to_bytes(store.fields(t))
			for k in [-1,0,2,4]:
				assert(Stories.preview(t,k,choice==0)=={})
			var preview=Stories.preview(t,3,choice==0).duplicate(true)
			assert(snapshot==var_to_bytes(store.fields(t)))
			Stories.apply(t,3,choice==0)
			assert(preview=={"health":t.health,"maximum":t.maximum,"gold":t.gold,"strength":t.strength,"defense":t.defense})
			assert(t.page=="visit" and t.port=="정비")
			assert(before==var_to_bytes([t.history,t.items,t.decks,t.boons,t.relics,t.journal]))
			assert(t.gold==(amount if pair[0]=="gold" else 0))
			assert(t.defense==int(pair[0]=="defense") and t.strength==int(pair[0]=="strength"))
			var mate=amount if pair[0]=="owner" else 0
			var captain=amount if pair[0]=="captain" else 0
			assert(t.maximum==[42+captain,30,0,30+mate])
			if pair[0]=="heal": assert(t.health==[22+amount,30,0,15+amount])
			else: assert(t.health==[22+captain,29,0,15+mate])
			for k in [-1,0,2,4]: Stories.apply(t,k,true)
			assert(t.maximum==[42+captain,30,0,30+mate])
	print("PASS 7 role stories, 14 outcomes, HP caps and isolated mutations")
	quit()
