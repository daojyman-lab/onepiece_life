extends SceneTree
const Life=preload("res://childhood.gd")
const Book=preload("res://memory_book.gd")

func _initialize():
	var life=Life.new()
	assert(Book.summary(life,[]).is_empty())
	assert(Book.summary(null,[]).is_empty() and Book.summary({},[]).is_empty())
	assert(Book.entry(life,{},false).is_empty())
	assert(Book.entry(life,{"id":-1,"branch":1},true).is_empty())
	assert(Book.entry(life,{"id":0,"branch":3},false).is_empty())
	assert(life.data.reunions.size()==100)
	var checked=0
	for i in range(100):
		var r=life.data.reunions[i]
		for b in range(3):
			var m={"id":i,"branch":b,"chapter":r[0]}
			life.memories=[m]
			for first in [true,false]:
				var result=Book.entry(life,m,first)
				var answer=r[2][b].slice(1) if first else r[3]
				assert(result.id==i and result.branch==b and result.first==first)
				assert(result.chapter is int and result.chapter==r[0] and result.title==r[1])
				assert([result.action,result.benefit,result.echo]==answer)
				assert(not result.echo.is_empty())
				var lines=Book.summary(life,[result])
				assert(lines.size()==1 and life.data.stories[i][0] in lines[0] and result.echo in lines[0])
				checked+=1
	life.memories=[{"id":99,"branch":2},{"id":0,"branch":0}]
	var a=Book.entry(life,life.memories[0],false)
	var b=Book.entry(life,life.memories[1],true)
	var ordered=Book.summary(life,[b,a])
	assert(a.echo in ordered[0] and b.echo in ordered[1])
	var missed=Book.summary(life,[null,{},b,{"id":99,"branch":1,"echo":"다른 선택"}])
	assert(life.data.stories[99][2][2][0] in missed[0] and missed[1]==ordered[1])
	assert(checked==600)
	print("PASS 600 reunion outcomes, chronology, skipped encounters and absent records")
	quit()
