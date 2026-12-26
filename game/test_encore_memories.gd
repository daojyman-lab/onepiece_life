extends SceneTree
const E=preload("res://events.gd")
const Detail=preload("res://archive_detail.gd")
const Texts=preload("res://encore_memories.gd")
func _initialize():
	call_deferred("check")

func check():
	var seen=[]
	assert(E.memories(null).is_empty())
	for i in range(7):
		for first in [1,2]:
			var choices={}
			choices[E.LESSON_START+i]=first
			assert(E.memories(choices).is_empty())
			for second in [1,2]:
				choices[E.ENCORE_START+i]=second
				var lines=E.memories(choices)
				assert(lines==[Texts.ROWS[i][2*(first-1)+second-1]])
				assert(lines[0] not in seen and lines[0]!="")
				seen.append(lines[0])
				var record={"event_choices":choices,"win":true}
				assert(lines[0] in " ".join(Detail.lines(record,0)))
				record.win=false
				assert(lines[0] not in " ".join(Detail.lines(record,0)))
	var ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.depart()
	ui.state=null
	var t=ui.trip
	t.page="growth"
	t.advance(true)
	t.events=[E.ENCORE_START]
	t.boons.event_choices={69:2}
	t.road[0]=["사건"]
	t.enter("사건")
	ui.render()
	var memory=E.first_meeting(t)
	assert(preload("res://events_lessons.gd").ROWS[0][3] in memory)
	assert(ui.content.get_children().any(func(n): return n is Label and n.text==memory))
	t.resolve(false)
	t.page="ending"
	t.chapter=5
	ui.render()
	assert(ui.content.get_children().any(func(n): return n is Label and n.text==Texts.ROWS[0][3]))
	ui.queue_free()
	print("PASS 28 distinct performer memories, first meeting, ending and victory archive")
	quit()
