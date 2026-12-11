extends StaticBody2D
## Výbušný sud. Po pár zásazích (od robota i od nepřátel) vybuchne: zraní nepřátele
## i robota v okolí, rozbije bedny a odpálí další sudy (řetězová reakce).

const TEX := preload("res://assets/sprites/barrel.png")
const RADIUS := 30.0       # dosah výbuchu
const DAMAGE := 4.0        # poškození nepřátel (robot přijde o 1 článek)

var hp := 3.0
var room: Node2D
var sprite: Sprite2D
var _gone := false


func setup(pos: Vector2, the_room: Node2D) -> void:
	position = pos
	room = the_room


func _ready() -> void:
	collision_layer = 1          # jako bedna: zastaví robota, nepřátele i střely
	add_to_group("barrels")
	sprite = Sprite2D.new()
	sprite.texture = TEX
	add_child(sprite)
	var shape := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(10, 14)
	shape.shape = r
	add_child(shape)


func hit(damage: float, from_dir := Vector2.ZERO) -> void:
	if _gone:
		return
	hp -= damage
	_flash()
	if hp <= 0.0:
		explode()
		return
	Sfx.play("crate", -6.0, 0.3)
	sprite.position = from_dir * 1.5
	create_tween().tween_property(sprite, "position", Vector2.ZERO, 0.12)


func _flash() -> void:
	sprite.modulate = Color(3, 2, 2)
	create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.15)


func explode() -> void:
	if _gone:
		return
	_gone = true
	room.data["barrels"].erase(position)
	room.set_free(position)
	Sfx.play("explode")
	Fx.explosion(room, position, true)
	room.shake(5.0)
	for e in get_tree().get_nodes_in_group("enemies"):
		if e.position.distance_to(position) <= RADIUS:
			e.hit(DAMAGE, position.direction_to(e.position), true)
	for p in get_tree().get_nodes_in_group("player"):
		if p.position.distance_to(position) <= RADIUS - 6.0:
			p.take_damage(1)
	for crate in get_tree().get_nodes_in_group("crates"):
		if not crate.steel and crate.position.distance_to(position) <= RADIUS - 6.0:
			room.break_crate(crate)
	for other in get_tree().get_nodes_in_group("barrels"):
		if other != self and other.position.distance_to(position) <= RADIUS:
			other.hit.call_deferred(99.0)          # řetězová reakce (o kousek později, ať to bouchá postupně)
	queue_free()
