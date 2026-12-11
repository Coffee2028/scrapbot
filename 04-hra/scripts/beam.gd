extends Node2D
## Paprsek (paprskomet) nebo laser: rovná čára od robota až ke zdi. Projde všemi nepřáteli,
## bednami i sudy. Paprsek chvíli svítí a zraní několikrát (ticks), laser jen jednou blikne.
## Zásah jde přes robota (player.strike), takže fungují i kritické zásahy, výbušné jádro a stavy.

var dir := Vector2.RIGHT
var damage := 1.0
var width := 8.0
var duration := 0.4
var ticks := 4
var color := Color(0.1, 0.9, 0.82)
var shooter: Node2D
var main := true            # hlavní paprsek se počítá do přesnosti (boční z hranolu ne)
var length := 0.0
var _t := 0.0
var _done_ticks := 0
var _hit_any := false


func setup(pos: Vector2, the_dir: Vector2, dmg: float, w: float, dur: float, n: int, col: Color,
		the_shooter: Node2D, is_main := true) -> Node2D:
	position = pos
	dir = the_dir
	damage = dmg
	width = w
	duration = dur
	ticks = n
	color = col
	shooter = the_shooter
	main = is_main
	return self


func _ready() -> void:
	z_index = 4
	length = _measure()
	if main:
		Stats.shots += 1
	_tick()                       # první zásah hned


## Jak daleko paprsek doletí: po 4 px dopředu, dokud nenarazí na zeď (vnitřní nebo okraj místnosti).
func _measure() -> float:
	var room := get_parent()
	var d := 6.0
	while d < 420.0 and not (room.has_method("blocks_bullets") and room.blocks_bullets(position + dir * d)):
		d += 4.0
	return d


func _physics_process(delta: float) -> void:
	_t += delta
	if _done_ticks < ticks and _t >= duration * _done_ticks / ticks:
		_tick()
	if _t >= duration:
		queue_free()
	queue_redraw()


func _tick() -> void:
	_done_ticks += 1
	for e in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(e) and e.is_active() and _touches(e.position, e.radius):
			if main and not _hit_any:
				Stats.hits += 1
			_hit_any = true
			shooter.strike(e, damage, dir)
	for group in ["crates", "barrels"]:
		for c in get_tree().get_nodes_in_group(group):
			if c.get_parent() == get_parent() and _touches(c.position, 7.0):
				c.hit(damage, dir)


func _touches(p: Vector2, r: float) -> bool:
	var closest := Geometry2D.get_closest_point_to_segment(p, position, position + dir * length)
	return closest.distance_to(p) <= width * 0.5 + r


func _draw() -> void:
	var k := 1.0 - _t / duration
	var w := width * (0.4 + 0.6 * k)
	var end := dir * length
	draw_line(Vector2.ZERO, end, Color(color, 0.3 * k), w * 1.8)       # záře
	draw_line(Vector2.ZERO, end, Color(color, k), w)
	draw_line(Vector2.ZERO, end, Color(1, 1, 1, k), maxf(w * 0.35, 1.0))  # bílý střed
	draw_circle(Vector2.ZERO, w * 0.8, Color(1, 1, 1, k))
	draw_circle(end, w * 0.6, Color(color, k))
