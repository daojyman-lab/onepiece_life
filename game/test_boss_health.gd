extends SceneTree

const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")
const Catalog=preload("res://boss_catalog.gd")
const BossBrief=preload("res://boss_brief.gd")
const Trials=preload("res://hidden_boss.gd")

func check_line(entry,title,hp):
	var lines=Catalog.collect([entry]).lines
	var visible=lines.filter(func(line): return not line.begins_with("미발견"))
	assert(visible.size()==1 and title in visible[0],title)
	assert("기본 체력 %d ·"%hp in visible[0],visible[0])

func _initialize():
	seed(7347)
	var life=Life.new()
	for i in range(3): life.choose(i)
	life.choose_mentor(6)
	life.choose_friend(1)
	life.promise(false)
	for id in range(life.data.bosses.size()):
		life.boss=id
		var opening=Voyage.new(life)
		assert(opening.foe[0]==life.data.bosses[id] and opening.fight().enemy_max==45)
		check_line({"victories":[[1,opening.foe[0],3,true]]},opening.foe[0],45)
	var covered=0
	for chapter in range(2,6):
		var seen={}
		for attempt in range(200):
			var t=Voyage.new(life)
			t.chapter=chapter-1
			t.page="growth"
			t.advance(true)
			var title=t.boss[0]
			if seen.has(title): continue
			seen[title]=true
			var hp=t.boss[1]
			var preview_line=BossBrief.lines(t)[0]
			assert(title in preview_line and ("체력 %d "%hp) in preview_line,str(preview_line))
			t.step=11
			t.enter("보스")
			var c=t.fight()
			assert(t.foe[0]==title and c.enemy_max==hp and c.enemy==hp)
			c.enemy=0
			t.victory(c)
			check_line({"victories":t.victories},title,hp)
			if seen.size()==t.data.routesBoss[chapter-1].size(): break
		assert(seen.size()==4)
		covered+=seen.size()
	assert(covered==16)
	for id in range(Trials.BOSSES.size()):
		var row=Trials.BOSSES[id]
		check_line({"trial":[id,true,6]},row[0],row[1])
	print("PASS all 16 voyage boss health values, briefings, opening and trial catalog")
	quit()
