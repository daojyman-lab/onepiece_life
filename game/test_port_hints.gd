extends SceneTree

const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")
const Forecast=preload("res://forecast.gd")
const Save=preload("res://checkpoint.gd")

func hint(t,kind):
	var save=Save.new()
	var before=var_to_bytes([save.fields(t),save.fields(t.life),t.data])
	seed(167)
	var next_random=randi()
	seed(167)
	var result=Forecast.node_hint(t,t.step,kind)
	assert(result==Forecast.node_hint(t,t.step,kind))
	assert(next_random==randi())
	assert(before==var_to_bytes([save.fields(t),save.fields(t.life),t.data]))
	return result

func _initialize():
	seed(172)
	var life=Life.new()
	for i in range(3): life.choose(i)
	life.choose_mentor(6)
	life.choose_friend(2)
	life.promise(false)
	life.ascension=10
	life.talent=0
	life.gift="붉은 끈"
	var t=Voyage.new(life)
	t.page="growth"
	t.advance(true)
	assert(t.chapter==2 and t.page=="map" and 2 in t.roles)
	var title=t.data.adventures[t.events.back()][0]
	t.boons.erase("scout")
	assert(title not in hint(t,"사건"))
	t.boons.scout=1
	assert(title in hint(t,"사건"))
	t.step=t.boons.danger_step
	var danger=hint(t,"사건")
	assert(title in danger and "위험" in danger and "체력" in danger and "5" in danger)
	t.gold=137
	for kind in ["상점","선술집","정비"]:
		t.step=t.road.find_custom(func(row): return kind in row)
		assert(t.step>=0)
		var text=hint(t,kind)
		match kind:
			"상점": assert(str(t.gold) in text)
			"선술집": assert(str(t.crew().size()-1) in text and str(t.capacity()) in text)
			"정비": assert("의무실" in text)
	assert(Forecast.node_hint(t,t.step+1,"사건")=="사건" or "위험" in Forecast.node_hint(t,t.step+1,"사건"))
	assert(title not in Forecast.node_hint(t,t.step+1,"사건"))
	t.relics.append("교대 종")
	assert("2회" in hint(t,"정비"))
	t.roles[1]=1
	assert("의무실" not in hint(t,"정비"))
	t.boons.coupon=1
	assert("30%" in hint(t,"상점"))
	t.life.gift="대금 영수증"
	assert("이용 불가" in hint(t,"상점") and "30%" not in hint(t,"상점"))
	assert(str(t.upgrade_candidates().size())+"장" in hint(t,"수련"))
	print("PASS port hints, scouted danger, gold, crew capacity, infirmary and RNG")
	quit()
