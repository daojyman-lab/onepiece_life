extends SceneTree

const Combat=preload("res://combat.gd")
const Save=preload("res://checkpoint.gd")

func _initialize():
	var c=Combat.new()
	var store=Save.new()
	c.boss=-1
	assert(c.child_pattern()=="")
	for boss in range(Combat.PATTERNS.size()):
		c.boss=boss
		c.chapter=1
		var previews=[]
		for turn in range(1,7):
			c.turn=turn
			var before=var_to_bytes(store.fields(c))
			var text=c.child_pattern()
			assert(text.count("▶")==1,text)
			var cursor=0
			for i in range(3):
				var action=Combat.PATTERNS[boss][i]
				var word=("방어" if boss==3 else "공격 없음") if action[1]==0 else ["선장","동료","전원"][action[0]]
				var pos=text.find(word,cursor)
				assert(pos>=0,text)
				if i==(turn-1)%3:
					assert(text.find("▶")>=cursor and text.find("▶")<pos,text)
				cursor=pos+word.length()
				if action[1]>0:
					var damage=str(action[2])
					var number=text.find(damage,cursor)
					assert(number>=0,text)
					cursor=number+damage.length()
			assert(before==var_to_bytes(store.fields(c)))
			if turn<=3: previews.append(text)
			else: assert(previews[turn-4]==text)
		for chapter in range(2,6):
			c.chapter=chapter
			assert(c.child_pattern()=="")
	c.chapter=1
	c.hp=[20,0]
	assert("동료" not in c.child_pattern())
	print("PASS childhood patterns, targets, damage, active turn and unchanged combat state")
	quit()
