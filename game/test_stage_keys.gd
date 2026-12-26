extends SceneTree

var ui

func key(code,ctrl=false):
	var event=InputEventKey.new()
	event.keycode=code
	event.pressed=true
	event.ctrl_pressed=ctrl
	ui._unhandled_key_input(event)

func enemy_side():
	return ui.content.get_node("BattleStage").enemy_side

func _initialize():
	call_deferred("verify")

func verify():
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.depart()
	var t=ui.trip
	t.health.append_array([0,30])
	t.maximum.append_array([0,30])
	t.roles.append_array([-1,2])
	t.items.gear.append_array(["",""])
	t.decks.append(preload("res://combat.gd").ROLE_DECK[2].duplicate())
	t.reserve.append([])
	ui.state=t.fight()
	var c=ui.state
	c.actor=0
	c.target=0
	ui.render()
	await process_frame
	var before=[c.energy,c.used,c.turn,c.actor,c.played]
	assert(c.living()==[0,1,3] and not enemy_side())
	key(KEY_Q,true)
	assert(not enemy_side())
	key(KEY_Q)
	assert(enemy_side())
	key(KEY_Q)
	assert(not enemy_side())
	key(KEY_1)
	var focused=root.gui_get_focus_owner()
	assert(focused and focused.get_meta("combat_key",-1)==KEY_1)
	key(KEY_Q)
	key(KEY_A)
	assert(not enemy_side())
	assert(root.gui_get_focus_owner().get_meta("combat_key",-1)==KEY_1)
	assert(c.target==3)
	key(KEY_D)
	assert(c.target==0)
	key(KEY_D)
	assert(c.target==1)
	key(KEY_D)
	assert(c.target==3)
	c.hp[1]=0
	ui.render()
	key(KEY_A)
	assert(c.target==0)
	key(KEY_D)
	assert(c.target==3)
	key(KEY_ESCAPE)
	assert(ui.settings_open)
	for code in [KEY_Q,KEY_A,KEY_D]:
		key(code)
		assert(ui.settings_open and c.target==3 and ui.inspected_encounter==null)
	key(KEY_ESCAPE)
	assert(not ui.settings_open and not enemy_side())
	assert(c==ui.state and before==[c.energy,c.used,c.turn,c.actor,c.played])
	ui.reading_status=true
	ui.render()
	for code in [KEY_Q,KEY_A,KEY_D]:
		key(code)
		assert(c.target==3 and ui.inspected_encounter==null)
	ui.queue_free()
	await process_frame
	print("PASS stage inspection, target wrap, skipped allies, modifiers and settings")
	quit()
