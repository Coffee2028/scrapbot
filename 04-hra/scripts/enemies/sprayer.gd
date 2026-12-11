extends Enemy
## Stříkač (Lakovna): pomalu se drží kousek od robota a občas vystříkne vějíř kapek barvy.
## Kapky, které nikoho netrefí, nechají na zemi kaluž – v ní robot jde pomaleji.

const TEX := preload("res://assets/sprites/sprayer_anim.png")
const T_PAINT := preload("res://assets/sprites/bullet_paint.png")
const SPEED := 26.0

var cooldown := 2.0
var _aim := 0.0                 # chvíli před stříknutím se zastaví a třese


func _init() -> void:
	hp = 4.0
	texture = TEX
	frames = 2
	anim_fps = 4.0
	radius = 6.5


func _ready() -> void:
	super._ready()
	cooldown = randf_range(1.2, 2.4)


func think(delta: float) -> void:
	cooldown -= delta
	var to_player := direction_to_player()
	sprite.flip_h = to_player.x < 0.0
	if _aim > 0.0:
		_aim -= delta
		velocity = Vector2.ZERO
		sprite.position.x = randf_range(-0.6, 0.6)
		if _aim <= 0.0:
			sprite.position.x = 0.0
			_spray(to_player)
		return
	# drží se asi 60 px od robota
	var dist := global_position.distance_to(player.global_position) if player else 0.0
	velocity = path_to_player(delta) * SPEED if dist > 60.0 else to_player * SPEED * -0.6
	if cooldown <= 0.0:
		_aim = 0.4
		cooldown = 2.6 / level_speed


func _spray(dir: Vector2) -> void:
	Sfx.play("paint", -4.0)
	for i in 5:
		var b := shoot(dir.rotated(deg_to_rad((i - 2) * 12.0)), 58.0, 1.3, T_PAINT)
		if b:
			b.puddle = randf() < 0.35          # jen některé kapky nechají kaluž
