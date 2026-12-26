extends Control

const V=preload("res://gift_icons_b.gd")
const GOLD=V.GOLD
const LIGHT=V.LIGHT
const INK=V.INK
const BRASS=Color("#b56529")
const WOOD=Color("#803940")
const SHADE=Color("#43253b")

func _init():
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func _coin(x,y):
	V.dot(self,x,y,5.5,BRASS,1.2)
	V.dot(self,x,y-1,5,GOLD)
	V.line(self,x-1,y-4,x+1,y+1,LIGHT,2)

func _draw():
	var s=minf(size.x/100.0,size.y/80.0)
	if s<=0: return
	draw_set_transform(size*0.5-Vector2(50,40)*s,0,Vector2.ONE*s)
	# Arched lid with copper ribs and velvet lining.
	V.poly(self,[15,43,10,23,14,13,27,8,64,5,79,10,84,19,79,42],WOOD)
	V.poly(self,[13,22,17,15,29,11,63,8,77,12,81,18,74,20,62,16,24,19],BRASS,0)
	V.poly(self,[15,23,80,18,75,41,21,44],GOLD,2)
	V.poly(self,[20,26,75,22,72,37,24,40],SHADE,1.5)
	for x in [25,65]:
		V.line(self,x,10,x+3,19,INK,9)
		V.line(self,x,10,x+3,19,GOLD,6)
		V.dot(self,x+1,13,1.4,BRASS)
	# Warm rays behind the loose coins.
	var glow=Color(1,0.82,0.26,0.4)
	for x in [8,27,44,62,92]:
		V.poly(self,[39,43,x,3+abs(x-45)*0.35,58,43],glow,0)
	V.poly(self,[10,43,21,36,76,33,88,39,78,53,23,54],BRASS)
	for i in range(6): _coin(22+i*10,42-i%2*3)
	for i in range(4): _coin(34+i*10,34-i%2*3)
	_coin(28,34)
	_coin(70,32)
	V.poly(self,[40,30,44,23,54,22,60,29,51,41],V.AQUA,1.7)
	V.poly(self,[40,30,60,29,51,41],V.BLUE,0)
	V.poly(self,[46,30,54,29,51,40],V.AQUA,0)
	V.line(self,44,27,51,25,LIGHT,2)
	# Reinforced wooden body and inset key plate.
	V.poly(self,[10,43,88,39,83,68,74,73,17,74],WOOD)
	V.poly(self,[77,44,86,42,82,67,73,71],SHADE,0)
	V.line(self,15,57,76,55,SHADE,2)
	V.line(self,17,66,75,64,SHADE,2)
	V.poly(self,[10,43,88,39,87,46,12,50],GOLD,1.7)
	V.line(self,13,45,83,41,LIGHT,1.5)
	V.poly(self,[16,70,74,68,82,64,82,69,74,74,17,75],BRASS,1.7)
	for x in [21,68]:
		V.poly(self,[x-4,47,x+4,47,x+6,73,x-2,73],GOLD,1.7)
		for y in [52,67]: V.dot(self,x+1,y,1.6,BRASS)
	V.poly(self,[37,46,55,45,57,58,48,65,38,60],GOLD,2)
	V.dot(self,47,53,3,INK)
	V.line(self,47,54,47,59,INK,3)
	for p in [[10,66],[16,72],[83,72],[91,66],[85,62]]: _coin(p[0],p[1])
	for p in [[10,24],[33,18],[61,12],[86,28],[74,46]]: V.star(self,p[0],p[1])

