extends SceneTree

const Achievements=preload("res://achievements.gd")

func check(previous:Array,entry:Dictionary,expected:Array):
	var snapshot=var_to_bytes([previous,entry])
	var titles=Achievements.new_titles(previous,entry)
	assert(var_to_bytes([previous,entry])==snapshot)
	assert(titles.size()==expected.size() and "???" not in titles)
	for title in expected: assert(titles.count(title)==1)
	assert(Achievements.new_titles(previous,entry)==titles)
	assert(var_to_bytes([previous,entry])==snapshot)

func _initialize():
	var loss={"win":false,"chapter":1,"items":{"gear":["",""]},"decks":[["심해의 낙인"]]}
	check([],loss,["첫 항해 일지"])
	check([loss],loss,[])
	var earlier={"win":false,"bosses":3,"victories":range(12)}
	var recent={"win":false,"bosses":1,"victories":range(7)}
	var last={"win":false,"bosses":1,"victories":[0]}
	check([earlier],recent,[])
	check([earlier,recent],last,["파도를 넘어","다섯 번의 결전"])
	check([earlier,recent,last],last,[])
	var win=loss.duplicate(true)
	win.win=true
	win.chapter=5
	win.ending=2
	check([loss],win,["먼 바다로","맨손의 전설","낙인과 함께","노년의 첫 장"])
	check([loss,win],win,[])
	print("PASS new achievement titles, cumulative thresholds, hidden wins and immutable inputs")
	quit()
