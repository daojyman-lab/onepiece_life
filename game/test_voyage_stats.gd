extends SceneTree

const Stats=preload("res://voyage_stats.gd")

func check(result,runs,wins,reached,cleared,losses):
	assert(result.runs==runs and result.wins==wins)
	assert(result.reached==reached and result.cleared==cleared)
	assert(result.losses==losses)

func _initialize():
	var zero=[0,0,0,0,0]
	check(Stats.summarize([]),0,0,zero,zero,{})
	var entries=[
		{"chapter":3,"win":false,"foe":["설원 순찰대",145,"전투"],"victories":[[1,"기함",2,true],[2,"모래 폭풍",3,true]]},
		{"chapter":3,"win":false,"ascension":10,"foe":["설원 순찰대",145,"전투"]},
		{"chapter":1,"win":false,"ascension":1,"foe":["항구의 기함",45,"출항"]},
		{"chapter":5,"win":true,"ascension":10,"foe":["결전의 선봉",220,"전투"]},
		{"chapter":5,"win":false,"ascension":0,"foe":["결전의 선봉",220,"전투"]}
	]
	var invalid=[{"win":true},{"chapter":1},{"chapter":3,"win":1},{"chapter":3,"win":"false"}]
	for bad in [0,6,3.0,"3",true,null]:
		invalid.append({"chapter":bad,"win":false,"foe":["오류"]})
	for bad in [-1,11,2.0,"1",false,null]:
		invalid.append({"chapter":5,"win":true,"ascension":bad})
	check(Stats.summarize(invalid),0,0,zero,zero,{})
	entries.append_array(invalid)
	var before=var_to_bytes(entries)
	var all_runs=Stats.summarize(entries)
	assert(all_runs==Stats.summarize(entries,-1))
	check(all_runs,5,1,[5,4,4,2,2],[4,4,2,2,1],{"설원 순찰대":2,"항구의 기함":1,"결전의 선봉":1})
	check(Stats.summarize(entries,0),2,0,[2,2,2,1,1],[2,2,1,1,0],{"설원 순찰대":1,"결전의 선봉":1})
	check(Stats.summarize(entries,1),1,0,[1,0,0,0,0],zero,{"항구의 기함":1})
	check(Stats.summarize(entries,10),2,1,[2,2,2,1,1],[2,2,1,1,1],{"설원 순찰대":1})
	check(Stats.summarize(entries,4),0,0,zero,zero,{})
	assert(before==var_to_bytes(entries))
	print("PASS voyage statistics, chapter counts, loss grouping, tiers and malformed entries")
	quit()
