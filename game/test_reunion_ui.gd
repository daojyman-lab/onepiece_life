extends SceneTree

const Voyage=preload("res://voyage.gd")
const Reunions=preload("res://reunion_effects.gd")

func check_choice(branch:int,first:bool):
	var ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	var life=ui.life
	life.events=[0,99]
	for index in [0,branch,2]: life.choose(index)
	var t=Voyage.new(life)
	ui.trip=t
	t.page="growth"
	t.advance(true)
	t.step=2
	assert(t.links[t.step].id==0 and t.links[t.step].branch==branch)
	ui.arrive("인연")
	ui.render()
	assert(t.page=="visit" and t.port=="인연" and t.journal.is_empty())
	var childhood=life.data.stories[0][2][branch][0]
	var labels=ui.find_children("*","Label",true,false)
	assert(labels.any(func(label): return childhood in label.text),str(childhood))
	var buttons=ui.find_children("*","Button",true,false)
	var toggle=buttons.filter(func(b):return b.text=="그날 돌아보기").front()
	var memory=labels.filter(func(n):return n.text==life.data.stories[0][1]).front()
	assert(not memory.visible)
	toggle.button_pressed=true
	assert(memory.visible and t.journal.is_empty())
	toggle.button_pressed=false
	assert(not memory.visible)
	var choices={}
	for side in [true,false]:
		var option=Reunions.option(t,side)
		var matches=buttons.filter(func(b): return b.text==option and not b.disabled)
		assert(matches.size()==1,str(option))
		choices[side]=matches.front()
	assert(choices[true]!=choices[false])
	var expected=Reunions.Book.entry(life,t.links[t.step],first)
	choices[first].pressed.emit()
	assert(t.page=="map" and t.step==3)
	assert(t.journal==[expected])
	ui.queue_free()

func check_all_memories():
	var ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	var life=ui.life
	for index in [0,0,2]: life.choose(index)
	var t=Voyage.new(life)
	ui.trip=t
	t.page="growth"
	t.advance(true)
	t.step=2
	t.page="visit"
	t.port="인연"
	t.gold=0
	t.health[0]=1
	t.items.bag.append("귀향검")
	var blocked=0
	var duplicate=0
	for id in range(100):
		t.chapter=int(life.data.reunions[id][0])
		for branch in range(3):
			t.links[2]={"id":id,"branch":branch,"chapter":t.chapter}
			ui.render()
			var labels=ui.content.find_children("*","Label",true,false)
			assert(labels.any(func(n):return life.data.stories[id][2][branch][0] in n.text))
			var buttons=ui.content.find_children("*","Button",true,false)
			for side in [true,false]:
				var option=Reunions.option(t,side)
				var matches=buttons.filter(func(b):return b.text==option)
				assert(matches.size()==1 and matches.front().disabled!=Reunions.allowed(t,side))
				if matches.front().disabled: blocked+=1
				if "추가 획득 없음" in option: duplicate+=1
	assert(blocked>0 and duplicate>0 and t.journal.is_empty())
	print("PASS 300 memory views, 600 options, locked ",blocked," duplicates ",duplicate)
	ui.queue_free()

func _initialize():
	seed(235)
	check_all_memories()
	for branch in range(3):
		for first in [true,false]:
			check_choice(branch,first)
	print("PASS reunion UI, three childhood branches and six matching journal entries")
	quit()
