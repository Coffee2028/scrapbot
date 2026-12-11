extends Sprite2D
## Kaluž mokré barvy (od Stříkače, Sprejovky a Lakýrníka). Robot v ní jde pomaleji.
## Po pár sekundách zaschne a zmizí. Neukládá se do dat místnosti.

const TEX := preload("res://assets/sprites/paint_puddle.png")

var life := 4.5


func setup(pos: Vector2) -> Node2D:
	position = pos
	return self


func _ready() -> void:
	texture = TEX
	z_index = -3                  # nad podlahou, pod roboty
	modulate.a = 0.85
	rotation = randf() * TAU


func _physics_process(delta: float) -> void:
	life -= delta
	if life < 1.0:
		modulate.a = 0.85 * maxf(life, 0.0)       # zasychá
	if life <= 0.0:
		queue_free()
		return
	var p := get_tree().get_first_node_in_group("player")
	if p and life > 0.5 and global_position.distance_to(p.global_position) < 9.0:
		p.slow = 0.15
