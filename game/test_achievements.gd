extends SceneTree
const Achievements=preload("res://achievements.gd")

func _initialize():
	var empty=Achievements.evaluate([])
	var counts={}
	for row in empty:
		assert(row.current==0 and row.target>0 and row.hint!="")
		counts[row.category]=counts.get(row.category,0)+1
		assert((row.title=="???")== (row.category=="숨겨진 업적"))
	assert(empty.size()==22 and counts.size()==11)
	for n in counts.values(): assert(n==2)
	var a={"win":false,"ascension":10,"ending":5,"chapter":4,"items":{"gear":["",""]},
		"roles":[-1,1,-1,3],"fruits":{0:"ember"},"haki":{1:["무장색"]},
		"journal":[{}],"relics":["가","나"],"decks":[["베기+","심해의 낙인"]],"gold":200}
	var partial=Achievements.evaluate([a,a])
	assert(partial[5].current==0 and partial[4].current==2)
	assert(partial[6].current==1 and partial[9].current==1 and partial[10].current==2)
	assert(partial[13].current==400)
	for i in range(14,20): assert(partial[i].current==0)
	assert(partial[16].title=="???" and partial[17].title=="???")
	var entries=[a]
	for i in range(10):
		var b=a.duplicate(true)
		b.win=true
		b.ending=i
		b.victories=[[],[]]
		b.bosses=1
		b.roles.append(4)
		b.fruits[0]=["ember","shell","lynx","mist","tide"][i%5]
		b.haki[0]=["무장색","견문색","패왕색"]
		b.decks.append(["엄호+","강타+"])
		b.journal.append({})
		b.relics.append(str(i))
		b.gold=300
		b.event_choices={}
		for j in range(7):
			b.event_choices[69+j]=1+i%2
			b.event_choices[76+j]=1+(i/2)%2
		entries.append(b)
	var before=var_to_bytes(entries)
	for row in Achievements.evaluate(entries):
		assert(row.current==row.target and row.title!="???",row.hint)
	assert(var_to_bytes(entries)==before)
	assert(Achievements.evaluate([{"win":true}])[16].title=="???")
	print("PASS 22 achievements, 11 categories, hidden titles, losses, distinct collections and progress")
	quit()
