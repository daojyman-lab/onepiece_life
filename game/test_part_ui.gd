extends SceneTree

var ui

func find_button(label:String):
	for button in ui.find_children("*","Button",true,false):
		if label in button.text: return button
	return null

func press(label:String):
	var button=find_button(label)
	assert(button!=null and not button.disabled,label)
	button.pressed.emit()

func _initialize():
	seed(342)
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(0)
	ui.depart()
	var t=ui.trip
	ui.state.enemy=0
	t.victory(ui.state)
	t.advance(false)
	assert(t.chapter==2)
	ui.arrive("전투")
	ui.render()
	assert(t.page=="fight" and find_button("부위 공격")==null)
	ui.state.enemy=0
	t.victory(ui.state)
	t.resolve(false)
	t.step=t.road.size()-1
	ui.arrive("보스")
	ui.render()
	assert(t.page=="briefing")
	press("결전 시작")
	var c=ui.state
	assert(t.page=="fight" and c.echoes.get("part_hp") is int and c.echoes.part_hp==2)
	var energy=c.energy
	press("부위 공격")
	assert(c.energy==energy-1 and c.echoes.part_hp==1)
	var spent=find_button("부위 공격")
	assert(spent==null or spent.disabled)
	press("턴 종료")
	energy=c.energy
	press("부위 공격")
	assert(c.energy==energy-1 and c.echoes.get("part_hp",0)==0)
	press("턴 종료")
	var broken=find_button("부위 공격")
	assert(broken==null or broken.disabled)
	c.enemy=floori(c.enemy_max*0.5)
	press("턴 종료")
	assert(c.echoes.support_hp==2 and c.echoes.phase==2)
	c.actor=0
	c.energy=2
	c.hands=[["베기","베기"],[],[]]
	ui.render()
	var stage=ui.content.get_node("BattleStage")
	stage.switch_side(true)
	assert(stage.escort.visible and stage.escort.ratio==1.0)
	press("증원 −1")
	assert(c.echoes.support_hp==1 and c.energy==1)
	assert(ui.content.get_node("BattleStage").escort.ratio==0.5)
	assert(ui.content.get_node("BattleStage").escort.visible)
	press("증원 격파")
	assert(ui.content.get_node("BattleStage").escort==null)
	assert(c.echoes.support_hp==0 and c.energy==1)
	assert(ui.find_children("*","Label",true,false).any(func(label): return "격퇴 완료" in label.text))
	print("PASS chapter 2 ordinary battle, boss briefing, part attack cost, turn lock and break")
	ui.queue_free()
	quit()
