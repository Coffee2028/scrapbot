extends Node2D
## Mina od Kladecího kraba: 2 s bliká (čím dál rychleji, na konci ukáže dosah), pak bouchne.
## Zraní robota do 20 px (letícího ne) a odpálí sudy.

const FUSE := 2.0
const RADIUS := 20.0

var _t := 0.0


func _ready() -> void:
	z_index = -4


func _physics_process(delta: float) -> void:
	_t += delta
	queue_redraw()
	if _t >= FUSE:
		_boom()


func _draw() -> void:
	draw_circle(Vector2.ZERO, 3.5, Color(0.08, 0.06, 0.09))
	draw_circle(Vector2.ZERO, 2.5, Color(0.42, 0.45, 0.5))
	var blink := int(_t * (4.0 + _t * 8.0)) % 2 == 0
	draw_circle(Vector2.ZERO, 1.2, Color(1.0, 0.2, 0.25) if blink else Color(0.35, 0.08, 0.1))
	if _t > FUSE - 0.6:
		draw_arc(Vector2.ZERO, RADIUS, 0.0, TAU, 24, Color(1.0, 0.2, 0.25, 0.4), 1.0)


func _boom() -> void:
	var room := get_parent()
	Fx.explosion(room, position)
	Sfx.play("explode", -6.0)
	if room.has_method("shake"):
		room.shake(2.0)
	for p in get_tree().get_nodes_in_group("player"):
		if p.position.distance_to(position) <= RADIUS and p.flight <= 0.0:
			p.take_damage(1)
	for b in get_tree().get_nodes_in_group("barrels"):
		if b.get_parent() == room and b.position.distance_to(position) <= RADIUS:
			b.hit.call_deferred(99.0)
	queue_free()
