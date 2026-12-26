extends SceneTree
func _initialize():
	call_deferred("verify")

func swipe(stage,a,b):
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.position=a
	e.pressed=true
	stage._gui_input(e)
	e.position=b
	e.pressed=false
	stage._gui_input(e)

func verify():
	var ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.depart()
	ui.options.tips=true
	ui.trip.items.gear=["","낡은 권총"]
	ui.render()
	await process_frame
	await process_frame
	var stage=ui.content.get_node("BattleStage")
	assert(stage.figures[0].weapon=="" and "맨손" in stage.portraits[0].tooltip_text)
	assert(stage.figures[1].weapon=="낡은 권총" and "낡은 권총" in stage.portraits[1].tooltip_text)
	var c=ui.state
	var saved=var_to_bytes(preload("res://checkpoint.gd").new().fields(c))
	assert(stage.figures.size()==2 and stage.portraits[0].size.x==46)
	assert(stage.figures[0].visible and not stage.foe.visible)
	swipe(stage,Vector2(10,90),Vector2(210,90))
	assert(stage.foe.visible and not stage.figures[0].visible)
	swipe(stage,Vector2(210,90),Vector2(10,90))
	assert(not stage.foe.visible)
	stage.foe_button.pressed.emit()
	assert(stage.enemy_side and saved==var_to_bytes(preload("res://checkpoint.gd").new().fields(c)))
	stage.portraits[1].pressed.emit()
	assert(ui.state.target==1)
	c.actor=0
	c.hands[0]=["베기"]
	var enemy=c.enemy
	ui.commit(ui.select_card.bind(0,0))
	await process_frame
	await process_frame
	stage=ui.content.get_node("BattleStage")
	assert(stage.get_children().any(func(node): return node is Label and node.text=="−"+str(enemy-c.enemy)))
	assert(stage.get_children().any(func(node): return node.get_script()==preload("res://impact_flash.gd")))
	ui.commit(ui.finish_player_turn)
	stage=ui.content.get_node("BattleStage")
	assert(stage.enemy_side and stage.foe.visible)
	stage._resume()
	assert(not stage.enemy_side and stage.figures[0].visible)
	if stage.figures[0].reacting: stage.figures[0].hit_motion.custom_step(0.4)
	stage._animate([[-1,"hit",2],[0,"hit",2]],[0,1],true)
	assert(stage.foe_button.self_modulate==Color.WHITE)
	stage._animate([[-1,"hit",2]],[0,1],false)
	assert(stage.foe_button.self_modulate.g<1.0)
	assert(not stage.figures[0].reacting)
	stage._animate([[0,"hit",2]],[0,1],false)
	assert(stage.figures[0].reacting)
	stage.figures[0].hit_motion.custom_step(0.4)
	assert(not stage.figures[0].reacting)
	stage.figures[0].strike()
	assert(stage.figures[0].attacking)
	stage.figures[0].attack_motion.custom_step(0.4)
	assert(not stage.figures[0].attacking)
	ui.queue_free()
	await process_frame
	print("PASS battle stage, inspection, swipe, ally targeting and turn transition")
	quit()
