extends Control
## Pozadí obrazovek menu ve stylu tovární řídicí desky.
##   full = true  – úvodní obrazovka: stěna z nýtovaných plechů, trubka s jiskrami, dopravník
##   full = false – pauza, nastavení…: průhledné ztmavení (hra je vidět pod ním)
## Vždycky: žluto-černé výstražné pruhy nahoře a dole (pomalu jedou) a dvě blikající lampy.

const STRIPE_YELLOW := Color(1.0, 0.77, 0.19)
const STRIPE_BLACK := Color(0.08, 0.06, 0.09)
const RIVET := Color(0.3, 0.32, 0.38)

var bg := Color.BLACK
var full := true
var _t := 0.0
var _sparks: Array = []          # jiskry z trubky: [pozice, rychlost, život]


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(delta: float) -> void:
	_t += delta
	if full and randf() < delta * 2.5:
		_sparks.append([Vector2(randf_range(20, 364), 13), Vector2(randf_range(-15, 15), randf_range(0, 20)), 1.2])
	for s in _sparks:
		s[1].y += 120.0 * delta
		s[0] += s[1] * delta
		s[2] -= delta
	_sparks = _sparks.filter(func(s): return s[2] > 0.0)
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), bg)
	if full:
		_wall()
	draw_stripes(self, Rect2(0, 0, size.x, 4), _t * 6.0)
	draw_stripes(self, Rect2(0, size.y - 4, size.x, 4), -_t * 6.0)
	for i in 2:                  # lampy v horních rozích: střídavě oranžová a tyrkysová
		var on := int(_t * 1.5 + i) % 2 == 0
		var c := Color(0.95, 0.45, 0.17) if i == 0 else Color(0.1, 0.9, 0.82)
		var pos := Vector2(8 if i == 0 else size.x - 8, 10)
		draw_rect(Rect2(pos - Vector2(3, 2), Vector2(6, 2)), RIVET)
		if on:
			draw_circle(pos + Vector2(0, 2), 5.0, Color(c, 0.18))
		draw_circle(pos + Vector2(0, 2), 2.0, c if on else c.darkened(0.7))
	for s in _sparks:
		draw_rect(Rect2(s[0], Vector2.ONE), Color(1.0, 0.7, 0.3, clampf(s[2], 0.0, 1.0)))


## Stěna z plechů s nýty, trubka nahoře a dopravník dole.
func _wall() -> void:
	for x in range(0, int(size.x), 64):
		for y in range(16, 196, 45):
			var r := Rect2(x + 1, y, 62, 44)
			draw_rect(r, Color(0.065, 0.07, 0.095))
			draw_rect(r, Color(0.1, 0.11, 0.145), false, 1.0)
			for c in [r.position + Vector2(3, 3), Vector2(r.end.x - 4, r.position.y + 3),
					Vector2(r.position.x + 3, r.end.y - 4), r.end - Vector2(4, 4)]:
				draw_rect(Rect2(c, Vector2.ONE), RIVET)
	draw_rect(Rect2(0, 7, size.x, 5), Color(0.2, 0.21, 0.25))          # trubka
	draw_line(Vector2(0, 8), Vector2(size.x, 8), Color(0.34, 0.36, 0.42))
	for x in range(24, int(size.x), 72):
		draw_rect(Rect2(x, 6, 4, 7), Color(0.14, 0.15, 0.18))           # objímky trubky
	# dopravník: pás s jedoucími šipkami
	var belt := Rect2(0, 200, size.x, 6)
	draw_rect(belt, Color(0.09, 0.09, 0.11))
	var shift := fmod(_t * 14.0, 12.0)
	for x in range(-12, int(size.x) + 12, 12):
		draw_line(Vector2(x + shift, 201), Vector2(x + shift + 3, 203), Color(0.2, 0.2, 0.24))
		draw_line(Vector2(x + shift + 3, 203), Vector2(x + shift, 205), Color(0.2, 0.2, 0.24))


## Žluto-černé šikmé pruhy v obdélníku (posun = pohyb pruhů).
static func draw_stripes(ci: CanvasItem, rect: Rect2, offset: float) -> void:
	ci.draw_rect(rect, STRIPE_YELLOW)
	var h := rect.size.y
	var x := rect.position.x - 16.0 + fmod(offset, 8.0)
	while x < rect.end.x + 8.0:
		var pts := PackedVector2Array([Vector2(x, rect.position.y), Vector2(x + 4, rect.position.y),
			Vector2(x + 4 - h, rect.end.y), Vector2(x - h, rect.end.y)])
		for i in pts.size():                 # ořezat do obdélníku
			pts[i].x = clampf(pts[i].x, rect.position.x, rect.end.x)
		ci.draw_colored_polygon(pts, STRIPE_BLACK)
		x += 8.0
