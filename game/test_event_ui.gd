extends SceneTree
const Voyage=preload("res://voyage.gd")
const Save=preload("res://checkpoint.gd")

func _initialize():
	call_deferred("run")

func run():
	seed(193)
	var ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.life.choose_mentor(6)
	ui.life.choose_friend(1)
	ui.life.promise(false)
	ui.life.talent=70
	ui.depart()
	var store=Save.new()
	for first in [true,false]:
		for id in range(Voyage.new(ui.life).data.adventures.size()):
			var t=Voyage.new(ui.life)
			ui.trip=t
			t.page="growth"
			t.advance(true)
			t.road[0]=["사건"]
			t.events=[id]
			t.enter("사건")
			t.health[0]-=6
			t.health[1]-=13
			t.gold=10 if first else 4
			var before=var_to_bytes(store.fields(t))
			var expected=Voyage.Events.outcome(t,first)
			ui.render()
			assert(before==var_to_bytes(store.fields(t)))
			var speaker=ui.content.get_node_or_null("EventSpeaker")
			assert((speaker!=null)==(id==63))
			if speaker: assert("목검" in speaker.get_child(-1).text)
			var buttons=ui.content.find_children("*","Button",true,false)
			var choices=buttons.filter(func(b):return b.text.begins_with(t.data.adventures[id][2 if first else 3]))
			assert(choices.size()==1 and not choices[0].disabled)
			assert(("선택 후 %d만 베리"%expected.gold) in choices[0].text)
			if not first:
				var missing="1만 베리 부족" if id==63 else "6만 베리 부족"
				assert(buttons.any(func(b):return b.disabled and missing in b.text))
				await process_frame
			choices[0].pressed.emit()
			assert(t.page=="map" and t.gold==expected.gold and t.health==expected.health)
	for profile in range(100):
		var t=ui.trip
		var job=Voyage.Profiles.role(profile)
		t.roles[1]=job
		t.boons.profiles={1:profile}
		t.events=[Voyage.Events.CREW_START+job]
		t.page="visit"
		t.port="사건"
		ui.render()
		var speaker=ui.content.get_node("EventSpeaker")
		assert(speaker.get_child(0).profile==profile)
		assert(t.crew_name(1) in speaker.get_child(-1).text)
		assert(preload("res://event_dialogue.gd").LINES[job] in speaker.get_child(-1).text)
	print("PASS 166 event UI choices, forecasts, disabled fees and actual outcomes")
	quit()
