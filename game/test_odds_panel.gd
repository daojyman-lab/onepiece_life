extends SceneTree
const ForecastPanel=preload("res://odds_panel.gd")
const Save=preload("res://checkpoint.gd")
var ui

func press(label):
	for b in ui.find_children("*","Button",true,false):
		if label in b.text and not b.disabled:
			b.pressed.emit()
			return
	assert(false,label)

func _initialize():
	call_deferred("verify")

func verify():
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=Save.new("res://.odds-%s"%OS.get_process_id())
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.depart()
	var c=ui.state
	c.actor=0
	c.hands=[["베기","속공"],[],["엄호"]]
	c.retained=[0]
	c.piles=[["강타","강타","강타","강타","돌풍"],["검풍","검풍","검풍","검풍","검풍"],[]]
	c.discard=[[],[],[]]
	c.echoes.borrowed=1
	c.echoes.lender=1
	var snapshot=var_to_bytes(ui.checkpoint.fields(c))
	seed(2026)
	var next=randi()
	seed(2026)
	var predicted=ForecastPanel.hand(c,0,false)
	assert(predicted["베기"]==1.0 and is_equal_approx(predicted["돌풍"],0.6))
	assert(ForecastPanel.hand(c,1,true)["속공"]==1.0)
	assert(ForecastPanel.hand(c,1,false)["속공"]==0.0)
	ui.render()
	press("주사위 확률")
	press("전원 합산")
	assert(ui.odds_panel.combined)
	assert(ui.content.get_children().any(func(n):return n is Label and "행동자 추첨까지" in n.text))
	press("지금 재굴림")
	assert(not ui.odds_panel.combined)
	assert(ui.odds_panel.owner==1)
	press("다음 턴")
	press("전투로 돌아가기")
	assert(ui.odds_panel==null and ui.checkpoint.generation==0)
	assert(snapshot==var_to_bytes(ui.checkpoint.fields(c)) and randi()==next)
	c.boss=0
	c.turn=1
	c.hp[0]=1
	c.block[0]=0
	c.talent=-1
	c.echoes={}
	ui.render()
	press("주사위 확률")
	assert(ui.content.get_children().any(func(n):return n is Label and "다음 턴 없음" in n.text))
	press("지금 재굴림")
	assert(ui.odds_panel.owner==1 and c.hp[0]==1)
	press("전투로 돌아가기")
	c.played=true
	ui.render()
	press("주사위 확률")
	press("지금 재굴림")
	assert(ForecastPanel.hand(c,1,true).is_empty())
	press("전투로 돌아가기")
	ui.queue_free()
	print("PASS probability panel, retention, borrowed return, disabled reroll and RNG preservation")
	quit()
