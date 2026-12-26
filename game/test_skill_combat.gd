extends SceneTree

const Combat=preload("res://combat.gd")
const Skills=preload("res://role_skills.gd")

func _initialize():
	check_chains()
	check_relay()
	check_pressure()
	check_pile_flow()
	var plays=0
	for i in range(Skills.ROWS.size()):
		var base=Skills.ROWS[i]
		var card:String=base[0]+"+"
		assert(card in Combat.Signatures.specs,card)
		var row=Combat.Signatures.specs[card]
		assert(row[0]==card and Combat.CARDS[card]==row.slice(1,5),card)
		assert(Combat.describe(card)!=Combat.describe(base[0]),card)
		for k in [1,3,5,6]:
			assert(row[k]==base[k],card)
		var increases=0
		for k in [2,4,7]:
			assert(row[k]>=base[k],card)
			increases+=int(row[k]>base[k])
		assert(increases==1,card)
		var job=Skills.job_of(i)
		var owner=0 if job==7 else (2 if job==8 else 1)
		for actor in ([0,1] if owner==2 else [owner]):
			for enabled in [false,true]:
				check_play(row,owner,actor,enabled)
				plays+=1
	print("PASS %d upgraded skills, %d plays across personal and shared hands"%[Skills.ROWS.size(),plays])
	quit()

func check_play(row:Array,owner:int,actor:int,enabled:bool):
	var card:String=row[0]
	var c=Combat.new()
	c.actor=actor
	c.hands=[[],[],[]]
	c.hands[owner].append(card)
	c.piles=[[],[],[]]
	for i in range(4):
		c.piles[actor].append("베기")
		c.piles[2].append("엄호")
	c.enemy=100
	c.hp[1-actor]=1
	c.energy=row[1]+1
	c.used=1
	var ally_hp=c.hp[1-c.actor]
	match row[5]:
		"spent_pile": c.discard[c.actor]=["베기","베기","베기"] if enabled else ["베기","베기"]
		"shared_spent": c.discard[2]=["엄호","엄호"] if enabled else ["엄호"]
		"both_spent":
			c.discard[2]=["엄호"]
			if enabled: c.discard[c.actor]=["베기"]
		"early": c.turn=2 if enabled else 3
		"late": c.turn=4 if enabled else 3
		"last_ally":
			if not enabled: c.hp[1-c.actor]=c.max_hp[1-c.actor]
			ally_hp=c.hp[1-c.actor]
		"thin_pile":
			if enabled: c.piles[c.actor]=["베기","베기"]
		"armored": c.armor=int(enabled)
		"wounded_foe": c.enemy_max=200 if enabled else 199
		"exposed": c.vulnerable=enabled
		"after_shared": c.echoes.previous_shared=enabled
		"after_personal": c.echoes.previous_shared=not enabled
		"empty_guard": c.block[actor]=0 if enabled else 1
		"low_hand":
			c.hands[actor].append_array(["베기","베기"])
			if not enabled: c.hands[2].append("엄호")
		"full":
			c.hands[actor].append_array(["베기","베기","베기"])
			c.hands[2].append_array(["엄호","엄호"])
			if enabled: c.hands[2].append("엄호")
		"shared_hand":
			c.hands[2].append("엄호")
			if enabled: c.hands[2].append("엄호")
		"fifth": c.used=4 if enabled else 3
		"many_hits": c.hits=4 if enabled else 3
	if enabled:
		match row[5]:
			"tactic": c.echoes.previous_tactic=true
			"ashes": c.ashes.append("투척")
			"stored": c.echoes.powers={"잔향":-1}
			"wet","weak","oil": c.set(row[5],1)
			"marked": c.mark=1
			"combo": c.previous_attack=true
			"open": c.used=0
			"third": c.used=2
			"hurt": c.hp[actor]-=1
			"guarded": c.block[actor]=1
			"finish": c.energy=row[1]
			"chain": c.hits=2
	var trigger=enabled or row[5]=="always"
	assert(Combat.Signatures.active(c,card,row[1])==trigger,card)
	var effect=row[6]
	var extra=row[7] if trigger else 0
	var damage=c.preview_damage(owner,card)
	var forecast=c.preview_guard(owner,0)
	var energy=c.energy-row[1]
	var shield=c.block[actor]+row[4]
	var personal=c.hands[actor].size()-int(owner==actor)
	var shared=c.hands[2].size()-int(owner==2)
	c.play(owner,0)
	if trigger and effect in ["shield","team"]: assert(forecast==c.block,card)
	assert(c.echoes.plays.get(card)==1 and 100-c.enemy==damage,card)
	assert(c.energy==energy+(extra if effect=="energy" else 0),card)
	assert(c.hands[actor].size()==personal+(extra if effect=="draw" else 0),card)
	assert(c.hands[2].size()==shared+(extra if effect=="shared" else 0),card)
	assert(c.block[actor]==shield+(extra if effect in ["shield","team"] else 0),card)
	assert(c.block[1-actor]==(extra if effect=="team" else 0),card)
	assert(c.hp[1-actor]==ally_hp+(extra if effect=="heal" else 0),card)
	if effect in ["mark","weak","wet","oil"]:
		assert(c.get(effect)==extra,card)

func check_chains():
	var c=Combat.new()
	c.actor=1
	c.enemy=100
	c.energy=3
	c.hands=[[],["소나기 항법","물길 잇기"],[]]
	c.piles=[[],["베기","강타"],["젖은 갑판 쓸기","젖은 갑판 쓸기"]]
	c.play(1,0)
	assert(c.wet==2)
	c.play(1,0)
	assert(c.hands[2].size()==2)
	c.play(2,0)
	assert(c.weak==2 and c.energy==0 and c.hands[2].size()==1)
	c=Combat.new()
	c.actor=1
	c.enemy=100
	c.energy=3
	c.hands=[[],["재빠른 칼질","기름에 볶은 쌀밥","다섯 번째 접시"],[]]
	c.play(1,0)
	assert(c.oil==3 and c.hits==3)
	c.play(1,0)
	assert(c.energy==2 and c.block[1]==6)
	c.play(1,0)
	assert(c.energy==0)

func check_relay():
	var life=preload("res://childhood.gd").new()
	for i in range(3): life.choose(i)
	life.card_level=5
	var trip=preload("res://voyage.gd").new(life)
	trip.page="growth"
	trip.chapter=4
	trip.advance(true)
	trip.road[0]=["전투"]
	trip.enter("전투")
	var c=trip.fight()
	c.actor=0
	c.energy=3
	c.hands=[["보고 즉시 반격"],[],["엄호","빈자리 메우기"]]
	assert(not Combat.Signatures.active(c,"보고 즉시 반격",1))
	assert(not Combat.Signatures.active(c,"빈자리 메우기",1))
	c.play(2,0)
	var save=preload("res://checkpoint.gd").new()
	var snap={"version":1,"origin":save.fields(life),"trip":save.fields(trip),"combat":save.fields(c)}
	var resumed=save.decode(bytes_to_var(var_to_bytes(snap)))
	assert(resumed.size()==3)
	c=resumed[2]
	assert(Combat.Signatures.active(c,"보고 즉시 반격",1))
	c.play(0,0)
	assert(c.mark==2 and Combat.Signatures.active(c,"빈자리 메우기",1))
	var expected=c.preview_guard(2,0)
	var prior=c.block[0]
	c.play(2,0)
	assert(c.block==expected and c.block[0]>=prior+7)
	c.start_turn()
	assert(not c.echoes.has("previous_shared"))
	snap.combat.echoes.previous_shared=1
	assert(save.decode(snap).is_empty())
	snap.combat.echoes.erase("previous_shared")
	assert(save.decode(snap).size()==3)

func check_pressure():
	var c=Combat.new()
	c.actor=0
	c.energy=6
	c.armor=1
	c.enemy=54
	c.enemy_max=101
	c.hands=[["장갑 이음새 조준","패주로 봉쇄","빈틈 만들기","백병전 개시 신호"],[],[]]
	c.piles[2]=["엄호","물통"]
	c.play(0,0)
	assert(c.armor==0 and c.mark==2 and c.enemy==51)
	assert("50 이하" in Combat.Signatures.hand_hint(c,0,0))
	c.play(0,0)
	assert(c.enemy<=50 and c.hands[2].is_empty())
	assert("빈틈 만들기" in Combat.Signatures.hand_hint(c,0,1))
	c.play(0,0)
	assert(c.vulnerable)
	var before=c.block.duplicate()
	var forecast=c.preview_guard(0,0)
	c.play(0,0)
	assert(c.block==forecast and c.block[1]==before[1]+4)

func check_pile_flow():
	var c=Combat.new()
	c.actor=0
	c.energy=5
	c.hands=[["베기"],[],["엄호","두 줄의 항해일지"]]
	c.discard=[[],[],[]]
	c.play(0,0)
	assert(not Combat.Signatures.active(c,"두 줄의 항해일지",2))
	c.play(2,0)
	assert(Combat.Signatures.active(c,"두 줄의 항해일지",2))
	var prior=c.block.duplicate()
	var predicted=c.preview_guard(2,0)
	c.play(2,0)
	assert(c.block==predicted and c.block==[prior[0]+11,prior[1]+5])
	c.hp[1]=0
	assert(not Combat.Signatures.active(c,"갑판 위 긴급 수혈",2))
	c.hp[1]=15
	assert(Combat.Signatures.active(c,"갑판 위 긴급 수혈",2))
