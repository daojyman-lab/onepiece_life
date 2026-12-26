extends RefCounted

const KEYS=["깨진 모래병","접이식 지도","손때 묻은 주사위","단단한 조개","파도 유리","꽃잎 주머니","고양이 눈","대금 영수증","백지 수표","너덜너덜한 깃발"]
const INK=Color("#1a1633")
const GOLD=Color("#ffc448")
const LIGHT=Color("#fff6d6")
const BLUE=Color("#208abb")
const AQUA=Color("#68f6ea")
const RED=Color("#f34e56")
const PINK=Color("#ffa7ba")
const PAPER=Color("#ffda90")

static func poly(c,xy,col,w=2.5):
	var pts=PackedVector2Array()
	for i in range(0,xy.size(),2): pts.append(Vector2(xy[i],xy[i+1]))
	c.draw_colored_polygon(pts,col)
	if w>0:
		pts.append(pts[0])
		c.draw_polyline(pts,INK,w,true)

static func dot(c,x,y,r,col,w=0):
	if w>0: c.draw_circle(Vector2(x,y),r+w,INK,true,-1,true)
	c.draw_circle(Vector2(x,y),r,col,true,-1,true)

static func line(c,x,y,x2,y2,col,w=2):
	c.draw_line(Vector2(x,y),Vector2(x2,y2),col,w,true)

static func star(c,x,y):
	poly(c,[x,y-7,x+2,y-2,x+6,y,x+2,y+2,x,y+7,x-2,y+2,x-6,y,x-2,y-2],LIGHT,0)

static func paint(c:Control,key:String) -> void:
	match key:
		"깨진 모래병":
			poly(c,[22,9,40,9,40,21,51,32,51,45,43,55,19,55,10,46,10,33,22,21],AQUA)
			poly(c,[13,37,24,39,40,32,48,34,48,44,41,52,20,52,13,45],GOLD,0)
			poly(c,[19,9,24,5,37,5,43,9,42,15,19,15],Color("#ca753f"))
			poly(c,[48,30,35,36,39,41,26,50,35,41,31,36],INK,0)
			poly(c,[54,35,61,39,55,45],AQUA,1.5)
			line(c,16,34,23,26,LIGHT,4)
			for i in range(4): dot(c,42+i*5,57-i%2*3,1.8,GOLD)
		"접이식 지도":
			poly(c,[5,17,22,9,40,16,58,8,59,46,41,55,23,48,5,56],PAPER)
			poly(c,[22,11,39,18,41,53,23,46],Color("#de9f64"),0)
			poly(c,[7,35,16,28,20,34,16,43,7,48],BLUE,0)
			poly(c,[43,19,56,12,56,24,49,30],AQUA,0)
			for p in [[13,25],[19,22],[25,24],[28,31],[30,38],[36,41]]: dot(c,p[0],p[1],1.9,INK)
			line(c,42,34,53,45,RED,4)
			line(c,53,33,42,46,RED,4)
		"손때 묻은 주사위":
			poly(c,[7,18,31,6,57,18,57,45,32,59,7,45],PAPER)
			poly(c,[7,18,31,6,57,18,32,30],LIGHT)
			poly(c,[32,30,57,18,57,45,32,59],Color("#e69549"))
			dot(c,32,18,5,RED,1)
			for p in [[14,28],[20,38],[26,48],[39,33],[50,27],[39,48],[50,42]]:
				dot(c,p[0],p[1],3,INK)
			line(c,10,39,14,41,LIGHT)
			line(c,27,25,31,27,GOLD)
		"단단한 조개":
			poly(c,[21,50,6,34,5,24,10,18,16,18,18,12,25,10,32,6,40,10,47,12,49,18,55,18,60,26,57,36,43,50,45,56,19,56],PINK)
			for x in [11,21,32,43,53]:
				line(c,32+(x-32)*0.34,48,x,13+abs(x-32)*0.52,Color("#bf5269"),3)
				line(c,34+(x-32)*0.34,44,x+2,15+abs(x-32)*0.52,LIGHT)
			poly(c,[18,52,32,43,46,52,43,57,21,57],GOLD)
			dot(c,32,42,7,LIGHT,2)
			dot(c,30,39,3,Color.WHITE)
		"파도 유리":
			poly(c,[6,32,19,10,45,7,59,30,43,55,18,57],BLUE)
			poly(c,[8,32,20,12,44,9,29,24,16,38],AQUA,0)
			poly(c,[20,54,40,39,56,30,42,53],Color("#3453ae"),0)
			poly(c,[10,38,21,35,29,24,39,20,50,24,42,25,38,32,41,37,50,38,36,45,20,46],LIGHT,0)
			poly(c,[15,42,25,36,33,27,32,37,39,41,27,44],AQUA,0)
			star(c,22,18)
			star(c,46,45)
		"꽃잎 주머니":
			poly(c,[21,22,13,9,25,11,32,5,38,12,50,9,42,23,55,39,52,50,43,57,19,57,10,48,10,39],Color("#ab3675"))
			poly(c,[21,27,35,25,45,38,41,49,26,53,14,46,15,37],RED,0)
			line(c,18,21,45,21,INK,8)
			line(c,19,21,44,21,GOLD,4)
			line(c,41,21,49,36,GOLD,3)
			dot(c,49,36,3,GOLD,1)
			for i in range(5):
				var a=i*TAU/5
				dot(c,29+7*sin(a),39-7*cos(a),5,PINK)
			dot(c,29,39,4,GOLD,1)
		"고양이 눈":
			poly(c,[6,12,21,20,32,17,43,20,58,12,56,40,45,51,32,57,19,51,8,40],GOLD)
			poly(c,[9,33,19,23,31,21,45,24,55,33,46,43,32,48,17,42],Color("#2ed59c"))
			poly(c,[32,22,38,33,32,47,26,33],INK,0)
			dot(c,26,29,4,LIGHT)
			dot(c,41,38,2,AQUA)
			star(c,48,20)
		"대금 영수증":
			poly(c,[12,7,44,7,51,13,51,57,43,52,37,57,30,52,24,57,17,52,10,57],LIGHT)
			poly(c,[7,7,44,7,40,11,40,17,5,17],PAPER)
			for y in [23,29,35,41]: line(c,17,y,29 if y==41 else 40,y,Color("#ab7355"))
			dot(c,44,42,12,RED,2)
			dot(c,44,42,8,GOLD)
			poly(c,[44,36,49,42,44,48,39,42],RED,0)
		"백지 수표":
			poly(c,[4,21,53,9,60,42,11,54],AQUA)
			poly(c,[9,24,50,14,55,39,14,49],LIGHT,1)
			line(c,10,29,51,19,BLUE,3)
			line(c,18,42,36,38,BLUE)
			poly(c,[40,38,48,39,48,56,43,52,38,55],RED)
			dot(c,44,36,9,GOLD,2)
			star(c,44,36)
		"너덜너덜한 깃발":
			line(c,10,59,19,6,INK,7)
			line(c,10,58,19,7,GOLD,3)
			poly(c,[18,13,32,8,46,16,59,13,51,24,58,25,48,31,55,40,40,42,29,36,14,39],RED)
			poly(c,[16,36,27,31,39,37,49,36,52,39,40,40,29,34],Color("#ae2546"),0)
			dot(c,19,7,4,GOLD,1.5)
			poly(c,[31,13,34,21,42,24,33,26,29,33,27,25,20,22,28,20],GOLD,1)
			dot(c,31,23,3,LIGHT)
