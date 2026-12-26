extends SceneTree
const Brief=preload("res://boss_brief.gd")
const Combat=preload("res://combat.gd")

func _initialize():
	var routes=JSON.parse_string(FileAccess.get_file_as_string("res://routes.json"))
	var count=0
	for chapter in range(2,6):
		for boss in routes.routesBoss[chapter-1]:
			var t={"boss":boss,"chapter":chapter,"health":[200,200],"boons":{}}
			var snapshot=var_to_bytes(t)
			seed(543)
			var expected=randi()
			seed(543)
			var lines=Brief.lines(t)
			assert(expected==randi() and var_to_bytes(t)==snapshot)
			assert(lines.size()==4 and boss[0] in lines[0] and boss[2] in lines[0] and "빙결 저항" in lines[3])
			var c=Combat.new()
			c.chapter=chapter
			c.kind=boss[2]
			c.hp=t.health.duplicate()
			var forecast=[]
			for phase in range(3):
				var a=c.plan()
				var text=["선장","동료 1","전원"][a[0]]+" "+str(a[2])
				if a[1]>1: text+="×"+str(a[1])
				forecast.append(text)
				c.end_turn()
			assert(" → ".join(forecast) in lines[1])
			count+=1
	assert(count==16)
	var fake={"chapter":4,"health":[100,100],"boss":["시험",100,"분신 방어"],"boons":{"haki":{0:["견문색"],1:["패왕색","견문색"]}}}
	var lines=Brief.lines(fake)
	assert("선장 8 → 동료 1 회피 → 전원 15 (선장 회피)" in lines[1])
	assert("방어 3" in lines[2])
	assert(lines==Brief.lines(fake))
	print("PASS 16 boss briefs, 48 attacks, haki, state and RNG purity")
	quit()
