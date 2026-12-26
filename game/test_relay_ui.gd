extends SceneTree

const V=preload("res://voyage.gd")
const Save=preload("res://checkpoint.gd")
var ui

func _initialize():
	call_deferred("verify")

func render_checked():
	var store=Save.new()
	var before=var_to_bytes([store.fields(ui.trip),store.fields(ui.state)])
	ui.render()
	assert(before==var_to_bytes([store.fields(ui.trip),store.fields(ui.state)]))

func tooltip(key,card):
	for b in ui.content.find_children("*","Button",true,false):
		if b.get_meta("combat_key",-1)==key:
			assert(card in b.text and not b.disabled)
			return b.tooltip_text
	assert(false,card)
	return ""

func verify():
	seed(401)
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	ui.options.tips=true
	ui.options.reduced=true
	for i in range(3): ui.life.choose(i)
	ui.trip=V.new(ui.life)
	for key in V.Relics.Relay.CATALOG:
		assert(V.Relics.grant(ui.trip,key))
	ui.state=ui.trip.fight()
	var c=ui.state
	c.actor=0
	c.energy=6
	c.enemy=100
	c.hands=[["일섬 되감기"],[],["엄호"]]
	render_checked()
	assert("4타 더" in tooltip(KEY_1,"일섬 되감기"))
	ui.options.tips=false
	render_checked()
	assert("4타 더" not in tooltip(KEY_1,"일섬 되감기"))
	ui.options.tips=true
	c.hands=[["베기","베기"],[],["엄호"]]
	c.piles[0]=["버티기"]
	c.piles[2]=["엄호"]
	render_checked()
	ui.commit(ui.select_card.bind(0,0))
	render_checked()
	var first=tooltip(KEY_2,"엄호")
	assert("쌍매듭 끈" in first and "빈 탄띠" in first and "교대 북" not in first,first)
	ui.commit(ui.select_card.bind(2,0))
	render_checked()
	var second=tooltip(KEY_1,"베기")
	assert("교대 북" in second and "회전 책꽂이" in second,second)
	ui.inspect_deck(-2)
	render_checked()
	var labels=[]
	for label in ui.content.find_children("*","Label",true,false):
		if label.is_visible_in_tree(): labels.append(label.text)
	var panel="\n".join(labels)
	for key in V.Relics.Relay.CATALOG: assert(key in panel,key)
	assert("발동 완료" in panel and "전환 1회" in panel and "직전 카드 공용" in panel)
	c.piles[2]=[]
	c.discard[2]=[]
	assert("뽑을 수 없음" in V.Relics.Relay.hint(c,0,0))
	c.discard[2]=["엄호","연막","붕대"]
	seed(842)
	var expected=randi()
	seed(842)
	assert("공용 1장 뽑기" in V.Relics.Relay.hint(c,0,0))
	assert(randi()==expected and c.discard[2].size()==3 and not c.echoes.has("shelf_used"))
	ui.inspect_deck(-1)
	ui.options.tips=false
	render_checked()
	assert(tooltip(KEY_1,"베기")=="")
	ui.queue_free()
	await process_frame
	print("PASS relay relic tooltips, deck status and read-only rendering")
	quit()
