extends SceneTree

const Achievements=preload("res://achievements.gd")

func visit(id:int,a:int,b:int,won:bool):
	var first=69+id
	var second=76+id
	return {"win":won,"events":[first,second],"event_choices":{first:a,second:b}}

func check(entries:Array,audience:int,memories:int):
	var rows=Achievements.evaluate(entries)
	var harbor=rows.filter(func(row): return row.category=="항구")
	assert(harbor.size()==2 and rows.slice(-2)==harbor)
	assert(harbor[0].title=="단골 관객" and harbor[0].target==7 and harbor[0].current==audience)
	assert(harbor[1].title=="네 갈래 추억" and harbor[1].target==4 and harbor[1].current==memories)

func _initialize():
	var entries=[]
	check(entries,0,0)
	entries.append({"win":true,"events":[69],"event_choices":{69:1}})
	entries.append({"win":true,"events":[76],"event_choices":{76:2}})
	check(entries,0,0)
	var loss=visit(0,1,2,false)
	entries.append_array([loss,loss])
	check(entries,1,0)
	var first=visit(0,1,1,true)
	entries.append_array([first,first,visit(1,2,1,true)])
	check(entries,2,1)
	for id in range(2,6): entries.append(visit(id,1,2,false))
	check(entries,6,1)
	var seventh=visit(6,2,2,false)
	assert(Achievements.new_titles(entries,seventh)==["단골 관객"])
	entries.append(seventh)
	check(entries,7,1)
	assert(Achievements.new_titles(entries,seventh).is_empty())
	entries.append_array([visit(0,2,1,true),visit(0,2,2,true)])
	check(entries,7,3)
	assert(Achievements.new_titles(entries,loss).is_empty())
	var last=visit(0,1,2,true)
	assert(Achievements.new_titles(entries,last)==["네 갈래 추억"])
	entries.append(last)
	check(entries,7,4)
	assert(Achievements.new_titles(entries,last).is_empty())
	print("PASS harbor achievements, paired visits, unique winning memories and new titles")
	quit()
