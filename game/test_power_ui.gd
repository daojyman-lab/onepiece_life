extends SceneTree
const Save=preload("res://checkpoint.gd")
var ui

func press(label):
	for b in ui.find_children("*","Button",true,false):
		if label in b.text and not b.disabled:
			b.pressed.emit()
			return
	assert(false,label)

func _initialize():
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.depart()
	var c=ui.state
	c.actor=0
	c.hands=[["칼날 춤","칼날 춤","베기"],[],["검은 계약","연막"]]
	c.piles[0]=["베기","강타","베기"]
	ui.render()
	press("칼날 춤")
	assert(not c.can_play_at(0,0))
	press("검은 계약")
	assert(c.echoes.powers["칼날 춤"]==0 and c.echoes.powers["검은 계약"]==-1)
	var store=Save.new()
	var snapshot={"version":1,"origin":store.fields(ui.life),"trip":store.fields(ui.trip),"combat":store.fields(c)}
	var before=var_to_bytes(snapshot.combat)
	press("덱 · 지속 2")
	press("선장")
	assert(ui.find_children("*","Label",true,false).any(func(l): return "베기 ×2" in l.text))
	press("공용")
	press("소멸 0")
	press("전투로 돌아가기")
	assert(before==var_to_bytes(store.fields(c)))
	var broken=snapshot.duplicate(true)
	broken.combat.echoes.powers["칼날 춤"]=2
	assert(store.decode(broken).is_empty())
	snapshot.combat.echoes.talent_types=["attack","guard"]
	var restored=store.decode(bytes_to_var(var_to_bytes(snapshot)))
	assert(restored[2].echoes.talent_types==["attack","guard"])
	ui.state=restored[2]
	ui.trip=restored[1]
	ui.life=restored[0]
	ui.render()
	var hp=ui.state.enemy
	press("연막   → 3")
	assert(ui.state.enemy==hp-3 and ui.state.ashes==["연막"])
	assert(ui.trip.fight().echoes.get("powers",{}).is_empty())
	var linked=preload("res://combat.gd").new(null,[],preload("res://combat.gd").START,[-1,1])
	ui.state=linked
	linked.actor=1
	linked.energy=5
	linked.hands=[[],["연참 뒤의 납도"],["교대조의 비축분","측면 지원 사격"]]
	linked.play(1,0)
	linked.play(2,0)
	linked.play(2,0)
	assert(linked.energy==0 and linked.RolePowers.reserved_energy(linked)==2)
	ui.render()
	assert(ui.content.get_children().any(func(n):return n is Label and "다음 턴 에너지 +2" in n.text))
	linked.hp[1]=0
	linked.start_turn()
	assert(linked.actor==0 and linked.energy==5)
	linked.start_turn()
	assert(linked.energy==3)
	ui.queue_free()
	print("PASS installed cards, pile tabs, preview, save and reset")
	quit()
