extends Control

const V=preload("res://gift_icons_b.gd")
const INK=V.INK
const GOLD=V.GOLD
const LIGHT=V.LIGHT
const WOOD=Color("#ad5b33")
const TEAL=Color("#0c958e")

var action:String="휴식":
	set(value):
		action=value
		queue_redraw()

func _init():
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func _rod(a,b,x,y,w,col):
	V.line(self,a,b,x,y,INK,w+4)
	V.line(self,a,b,x,y,col,w)

func _draw():
	var s=minf(size.x,size.y)/76.0
	if s<=0: return
	draw_set_transform(size*0.5-Vector2(38,38)*s,0,Vector2.ONE*s)
	match action:
		"휴식": _hammock()
		"수련": _dummy()
		"의무실": _kit()

func _hammock():
	for x in [10,66]:
		_rod(x,15,x,66,7,WOOD)
		V.line(self,x-2,17,x-2,62,GOLD,1.5)
		for y in [22,26,60]: V.line(self,x-5,y,x+5,y-2,LIGHT,2.5)
		V.dot(self,x,13,5,GOLD,2)
		_rod(x-7,66,x+7,66,4,WOOD)
	V.poly(self,[10,23,21,34,33,39,43,40,55,35,66,23,60,43,51,55,42,59,33,59,24,54,16,42],TEAL)
	V.poly(self,[16,33,30,41,43,43,60,36,56,44,44,51,31,49,21,43],V.AQUA,0)
	for x in [28,37,46]: V.line(self,x,43,x+3,54,LIGHT,3)
	V.poly(self,[15,32,22,27,36,34,34,41,23,39],LIGHT,2)
	V.dot(self,42,16,11,GOLD,1.5)
	# Crescent cutout painted as a night sky.
	V.dot(self,46,13,9,Color("#23325a"))
	V.star(self,47,12)
	V.star(self,25,18)

func _dummy():
	_rod(38,30,38,68,7,WOOD)
	_rod(19,68,57,68,5,WOOD)
	_rod(8,32,68,32,7,WOOD)
	for x in [10,66]:
		V.line(self,x,28,x,36,GOLD,3)
		V.line(self,x+3,28,x+3,36,LIGHT,2)
	V.poly(self,[23,26,53,26,50,57,54,63,45,60,40,64,33,60,25,63,27,56],GOLD,2)
	V.dot(self,38,17,13,V.PAPER,2)
	V.line(self,31,15,36,17,INK,2.5)
	V.line(self,40,17,45,15,INK,2.5)
	V.line(self,34,22,42,22,INK,2)
	V.poly(self,[24,10,10,5,14,13,6,18,24,16],V.RED,2)
	_rod(24,11,52,11,4,V.RED)
	V.line(self,24,30,52,30,WOOD,4)
	V.line(self,27,55,49,55,WOOD,4)
	V.dot(self,38,42,13,V.RED,2)
	V.dot(self,38,42,9,LIGHT)
	V.dot(self,38,42,5,V.RED)
	V.dot(self,38,42,2,GOLD)

func _kit():
	V.poly(self,[22,24,22,12,27,7,49,7,54,12,54,24,46,24,46,15,30,15,30,24],TEAL)
	V.line(self,30,10,46,10,V.AQUA,2)
	V.poly(self,[6,29,12,21,64,21,70,29,70,59,64,66,12,66,6,59],Color("#a52f46"))
	V.poly(self,[7,29,12,22,64,22,69,29,69,41,7,41],V.RED,2)
	V.line(self,14,26,60,26,V.PINK,2.5)
	for x in [16,60]:
		_rod(x,35,x,48,7,GOLD)
		V.dot(self,x,42,1.8,INK)
		V.line(self,x-3,59,x+3,59,V.PINK,2)
	V.dot(self,38,44,16,LIGHT,2)
	V.line(self,38,33,38,55,TEAL,7)
	V.line(self,27,44,49,44,TEAL,7)
	V.star(self,63,20)
