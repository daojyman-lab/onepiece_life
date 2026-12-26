extends Control

const V=preload("res://gift_icons_b.gd")
const INK=V.INK
const GOLD=V.GOLD
const LIGHT=V.LIGHT
const SYMBOLS={"공격":"Iron Sword","방어":"Iron Shield","지속":"Book","전술":"Map","기술":"Scroll","저주":"Skull"}
const COLORS={"공격":"d3433c","방어":"237fbc","지속":"248a72","전술":"ac6326","기술":"5562cd","저주":"8c409e"}

var category:String="공격":
	set(value):
		category=value
		queue_redraw()

func _init():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST

func _draw():
	var s=minf(size.x,size.y)/60.0
	if s<=0: return
	draw_set_transform(size*0.5-Vector2(30,30)*s,0,Vector2.ONE*s)
	var color=Color(COLORS.get(category,COLORS["공격"]))
	V.dot(self,30,30,27,color.darkened(0.5),2)
	draw_arc(Vector2(30,30),25,0,TAU,48,GOLD,1.6,true)
	V.dot(self,30,30,21,color,1.5)
	for p in [[6,30],[54,30],[30,6],[30,54]]:
		V.dot(self,p[0],p[1],2.5,LIGHT,1)
	var symbol=preload("res://pixel_assets.gd").texture("icons/"+SYMBOLS.get(category,"Iron Sword"))
	if symbol:
		draw_texture_rect(symbol,Rect2(14,14,32,32),false)
		return
	match category:
		"공격":
			V.poly(self,[17,36,36,16,47,13,43,24,24,43],LIGHT,2)
			V.poly(self,[23,40,43,18,41,24,24,41],V.AQUA,0)
			V.line(self,14,46,23,37,INK,8)
			V.line(self,14,46,23,37,GOLD,4)
			V.line(self,13,29,31,47,INK,7)
			V.line(self,13,29,31,47,GOLD,3)
			V.star(self,18,18)
		"방어":
			V.poly(self,[12,19,30,12,48,19,44,36,30,49,16,36],LIGHT,2)
			V.poly(self,[17,22,30,17,43,22,40,34,30,43,20,34],color,1.5)
			V.poly(self,[30,18,42,23,39,34,30,42],V.AQUA,0)
			V.poly(self,[30,20,37,29,30,38,23,29],GOLD,1.5)
		"지속":
			draw_arc(Vector2(30,30),15,0.3,5.79,40,INK,7,true)
			draw_arc(Vector2(30,30),15,0.3,5.79,40,LIGHT,3.5,true)
			V.poly(self,[35,25,47,14,47,31],GOLD,1.7)
			V.poly(self,[30,39,21,32,23,21,32,26,36,34],V.AQUA,1.5)
			V.line(self,25,27,34,39,INK,2)
		"전술":
			V.poly(self,[14,18,25,13,35,17,45,13,47,41,36,46,25,42,13,47],V.PAPER,2)
			V.poly(self,[25,15,34,18,35,44,25,41],LIGHT,0)
			for p in [[18,39],[22,34],[28,35],[33,32],[32,27]]:
				V.dot(self,p[0],p[1],1.6,INK)
			V.line(self,33,18,41,26,V.RED,3)
			V.line(self,33,26,41,18,V.RED,3)
			V.dot(self,19,22,3,color,1)
		"기술":
			for i in range(8):
				var d=Vector2.from_angle(i*PI/4)
				draw_line(Vector2(30,30)+d*12,Vector2(30,30)+d*19,INK,9,true)
				draw_line(Vector2(30,30)+d*12,Vector2(30,30)+d*18,V.AQUA,5,true)
			V.dot(self,30,30,14,V.AQUA,2)
			V.dot(self,30,30,10,color.darkened(0.4),1)
			V.poly(self,[33,16,21,32,28,32,25,44,39,26,31,26],GOLD,1.4)
		"저주":
			V.poly(self,[11,16,24,22,30,15,36,22,49,16,44,33,30,47,16,33],INK,1)
			V.poly(self,[15,29,23,24,36,24,45,29,37,36,24,36],V.PINK,1.5)
			V.poly(self,[30,21,35,29,30,39,25,29],INK,0)
			V.dot(self,33,27,2,LIGHT)
			V.poly(self,[18,36,22,43,19,47,15,44],V.RED,1.4)
