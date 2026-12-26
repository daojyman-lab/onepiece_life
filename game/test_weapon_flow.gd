extends SceneTree
const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")
const Save=preload("res://checkpoint.gd")
const Gear=preload("res://armory.gd")
const Combat=preload("res://combat.gd")

func _initialize():
	var l=Life.new()
	for i in range(3): l.choose(0)
	var t=Voyage.new(l)
	var save=Save.new()
	assert(Gear.WEAPONS.size()==30)
	var all=Gear.initial(-1)
	all.bag=Gear.WEAPONS.keys()+["귀향검"]
	assert(Gear.valid(all) and Gear.discover(all)=="")
	var checked=0
	for weapon in Gear.Traits.DATA:
		assert(Gear.bonus(weapon)==1 and Gear.Traits.DATA[weapon][0] in Gear.description(weapon))
		t.items=Gear.initial(-1)
		t.items.gear[0]=weapon
		var fresh=t.fight()
		var snap={"version":1,"origin":save.fields(l),"trip":save.fields(t),"combat":save.fields(fresh)}
		var restored=save.decode(bytes_to_var(var_to_bytes(snap)))
		assert(restored.size()==3 and restored[2].echoes.conditional_weapons=={0:weapon})
		snap.combat.echoes.conditional_weapons={}
		assert(save.decode(snap).is_empty())
		for card in Combat.CARDS:
			if Combat.CARDS[card][1]<=0: continue
			for triggered in [false,true]:
				var c=t.fight()
				c.actor=0
				c.enemy=500
				c.energy=9
				c.hands=[[card],[],["예비 탄환"]]
				if triggered:
					c.hp[0]=12
					c.mark=2
					c.wet=2
					c.armor=1
					c.echoes.poison=2
				var damage=c.preview_damage(0,card)
				c.play(0,0)
				assert(500-c.enemy==damage,weapon+" / "+card)
				checked+=1
	t.items.gear=["해무 작살","새벽 쌍검"]
	var c=t.fight()
	c.actor=0
	c.power=0
	c.wet=2
	c.hands=[["베기"],[],["예비 탄환"]]
	assert(c.preview_damage(2,"예비 탄환")==8)
	c.play(2,0)
	assert(c.preview_damage(0,"베기")==6)
	print("PASS conditional weapons, save, shared attack, previews ",checked)
	quit()
