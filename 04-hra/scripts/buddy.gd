extends Node2D
## Pomocný dron (tajný předmět): létá kolem robota a sám střílí po nejbližším nepříteli
## (každých 0,7 s, polovičním poškozením robota). Je to dítě robota, takže chodí s ním.

const TEX := preload("res://assets/sprites/buddy.png")
const RANGE := 130.0

var player: Node2D
var _t := 0.0
var _cool := 0.5


func _ready() -> void:
	z_index = 2
	var sprite := Sprite2D.new()
	sprite.texture = TEX
	add_child(sprite)


func _physics_process(delta: float) -> void:
	_t += delta
	position = Vector2(cos(_t * 2.0) * 14.0, -10.0 + sin(_t * 4.0) * 2.0)
	_cool -= delta
	var room: Node2D = player.room
	if _cool > 0.0 or room == null or player.controls_locked or player.is_dead():
		return
	var from: Vector2 = player.position + position          # souřadnice v místnosti
	var best: Node2D = null
	var best_d := RANGE
	for e in get_tree().get_nodes_in_group("enemies"):
		if e.is_active() and e.position.distance_to(from) < best_d:
			best = e
			best_d = e.position.distance_to(from)
	if best:
		_cool = 0.7
		var b := Bullet.new().setup(from, from.direction_to(best.position) * 160.0, player.damage * 0.5, 0.9, true)
		b.shooter = player
		room.add_child(b)
		Sfx.play("shoot", -16.0)
