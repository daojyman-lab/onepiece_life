extends Control
const A=preload("res://gift_icons_a.gd")
const B=preload("res://gift_icons_b.gd")
const C=preload("res://gift_icons_c.gd")
const D=preload("res://relic_icons_a.gd")
const E=preload("res://relic_icons_b.gd")
const F=preload("res://relic_icons_c.gd")
const J=preload("res://relic_icons_d.gd")
const G=preload("res://weapon_icons_a.gd")
const H=preload("res://weapon_icons_b.gd")
const I=preload("res://weapon_icons_c.gd")
const HeldWeapon=preload("res://held_weapon.gd")
const WEAPONS=G.KEYS+H.KEYS+I.KEYS
const EXTRA=D.KEYS+E.KEYS+F.KEYS+J.KEYS
const KEYS=A.KEYS+B.KEYS+C.KEYS
var key="":
	set(value):
		key=value
		queue_redraw()

func _init():
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter=MOUSE_FILTER_IGNORE
	custom_minimum_size=Vector2(48,48)
	resized.connect(queue_redraw)

func _draw():
	if key not in KEYS and key not in EXTRA and key not in WEAPONS: return
	var s=minf(size.x,size.y)/80.0
	draw_set_transform(size*0.5-Vector2(32,32)*s,0,Vector2.ONE*s)
	var mid=Vector2(32,32)
	draw_circle(mid,39,Color("#09162b"),true,-1,true)
	draw_circle(mid,38,Color("#ac884e"),false,1.4,true)
	draw_circle(mid,34,Color("#1d3852"),true,-1,true)
	if key in WEAPONS and minf(size.x,size.y)<=56:
		draw_set_transform(size*0.5)
		HeldWeapon.paint(self,key,64.0*s)
		return
	for group in [A,B,C,D,E,F,J,G,H,I]:
		if key in group.KEYS:
			group.paint(self,key)
			break
