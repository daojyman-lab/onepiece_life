extends SceneTree
const Combat=preload("res://combat.gd")
const Stats=preload("res://damage_stats.gd")
const DEFENSE=["버티기","엄호","공동 방어"]
const BUILDS={
	"기본":[Combat.START[0],Combat.START[2]],
	"약화":["베기 베기 추격_베기 추격_베기 강타 강타 버티기 버티기 버티기 버티기","연막 연막 엄호 엄호 예비_탄환 예비_탄환"],
	"복제":["베기 베기 폭풍_연타 각오 강타 강타 버티기 버티기 버티기 버티기","만선_포격 기억의_파도 엄호 엄호 예비_탄환 예비_탄환"]
}

func combinations(cards:Array,left:int,counts:Dictionary,start=0,hand=[]):
	if left==0:
		var key=hand.duplicate()
		key.sort()
		counts[key]=counts.get(key,0)+1
		return
	for i in range(start,cards.size()-left+1):
		combinations(cards,left-1,counts,i+1,hand+[cards[i]])

func best(personal,shared,path:Array,record:Dictionary):
	var c=Combat.new(null,[],[],[],true)
	c.piles=[[],[],[]]
	c.hands=[personal.duplicate(),[],shared.duplicate()]
	c.enemy=10000
	c.enemy_max=c.enemy
	for move in path:
		var slot=c.hands[move[0]].find(move[1])
		assert(slot>=0 and c.can_play_at(move[0],slot))
		c.play(move[0],slot)
	if 10000-c.enemy>record.damage:
		record.damage=10000-c.enemy
		record.path=path.map(func(m):return m[1])
	for k in [0,2]:
		var seen={}
		for i in range(c.hands[k].size()):
			var card=c.hands[k][i]
			if card in seen or card in DEFENSE or not c.can_play_at(k,i): continue
			seen[card]=true
			best(personal,shared,path+[[k,card]],record)

func deck(value):
	if value is Array: return value
	return Array(value.split(" ")).map(func(n):return n.replace("_"," "))

func _initialize():
	for build in BUILDS:
		var a={}
		var b={}
		combinations(deck(BUILDS[build][0]),4,a)
		combinations(deck(BUILDS[build][1]),2,b)
		var values=[]
		var peak={"damage":-1}
		for personal in a:
			for shared in b:
				var record={"damage":-1}
				best(personal,shared,[],record)
				if record.damage>peak.damage: peak=record
				for i in range(a[personal]*b[shared]): values.append(record.damage)
		var stats=Stats.summarize(values,24)
		assert(stats.count==3150 and stats.maximum==peak.damage)
		var expected={"기본":[18,18,0],"약화":[18,20,0],"복제":[26,40,808]}[build]
		assert([stats.p90,stats.maximum,roundi(stats.rate*stats.count)]==expected)
		print(build," ",stats," ",peak.path)
	print("PASS opening hand damage, 9450 weighted combinations")
	quit()
