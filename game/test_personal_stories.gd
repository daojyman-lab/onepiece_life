extends SceneTree
const Voyage=preload("res://voyage.gd")
const Life=preload("res://childhood.gd")
const Save=preload("res://checkpoint.gd")
const Stories=preload("res://crew_stories.gd")
const Detail=preload("res://archive_detail.gd")

func _initialize():
	assert(Stories.PERSONAL.size()==100)
	var titles=[]
	for id in range(100):
		var scene=Stories.personal(id)
		assert(scene.size()==4 and scene[0] not in titles and Stories.PROFILES[id][0] in scene[1])
		titles.append(scene[0])
		assert(scene[2]!=scene[3] and Stories.PERSONAL[id][4]!=Stories.PERSONAL[id][5])
		for first in [true,false]:
			var t=Voyage.new(Life.new())
			t.roles[1]=Voyage.Profiles.role(id)
			t.boons.profiles={1:id}
			t.boons.hires=[id]
			t.page="visit"
			t.port="정비"
			t.listen(1,first)
			assert(t.boons.conversations[id]==first and t.story_owner()==-1)
			var ending=Stories.PERSONAL[id][4 if first else 5]
			assert(ending in Stories.endings(t.boons.conversations)[0])
			t.finish_port()
			t.page="visit"
			t.port="정비"
			assert(t.story_owner()==-1)
			t.boons.profiles[1]=Voyage.Profiles.role(id)*3+(id+1)%3
			assert(t.story_owner()==1)
	var l=Life.new()
	for i in range(3): l.choose(i)
	var t=Voyage.new(l)
	var c=t.fight()
	c.enemy=0
	t.victory(c)
	t.advance(true)
	for role in [2,3]:
		t.road[t.step]=["선술집"]
		t.enter("선술집")
		t.candidates=[role]
		t.choose_recruit(role)
		t.sign_on()
	t.road[t.step]=["정비"]
	t.enter("정비")
	assert(t.listeners()==[3,4])
	t.select_listener(4)
	var store=Save.new()
	var snap={"version":1,"origin":store.fields(l),"trip":store.fields(t)}
	var restored=store.decode(bytes_to_var(var_to_bytes(snap)))
	assert(restored.size()==3 and restored[1].story_owner()==4)
	var before=t.gold
	t.listen(3,true)
	assert(not t.boons.has("conversations"))
	t.listen(4,true)
	assert(t.gold==before+30 and t.listeners().is_empty())
	var archive={"win":true,"conversations":t.boons.conversations}
	assert("후일담" in " ".join(Detail.lines(archive,0)))
	archive.win=false
	assert("후일담" not in " ".join(Detail.lines(archive,0)))
	snap.trip.boons.conversations[100]=false
	assert(store.decode(snap).is_empty())
	print("PASS 100 individual stories, 200 conclusions, speaker selection, resume and archive")
	quit()
