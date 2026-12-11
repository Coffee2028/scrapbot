extends Enemy
## Tavenina (Slévárna): kapka roztaveného kovu, která poskakuje k robotovi.
## Když ji zničíš, rozpadne se na dvě malé, rychlejší kapky.

const TEX := preload("res://assets/sprites/blob_anim.png")

var small := false
var _hop := 0.0
var _push := Vector2.ZERO


func _init() -> void:
	hp = 5.0
	texture = TEX
	frames = 2
	radius = 6.0


func _ready() -> void:
	if small:
		hp = 1.5
		radius = 4.0
	super._ready()
	if small:
		sprite.scale = Vector2(0.6, 0.6)
	_hop = randf_range(0.2, 0.8)


func think(delta: float) -> void:
	_hop -= delta
	if _hop <= 0.0:                         # skok: krátký rychlý pohyb k robotovi
		_hop = 0.55 if small else 0.8
		_nav_t = 0.0
		_push = path_to_player(delta) * (95.0 if small else 70.0)
		sprite.frame = 1
	_push = _push.lerp(Vector2.ZERO, clampf(5.0 * delta, 0.0, 1.0))
	if _push.length() < 15.0:
		sprite.frame = 0
	velocity = _push
	sprite.scale.y = (0.6 if small else 1.0) * (1.0 + 0.15 * sin(_hop * 12.0))


func die() -> void:
	if _dead:
		return
	if not small and count_kill and room and room.has_method("add_enemy"):   # (s bossem zmizí celá)
		for side in [-1.0, 1.0]:
			var off: Vector2 = direction_to_player().orthogonal() * 7.0 * side
			room.add_enemy("blob", position + off, {"small": true, "spawn_time": 0.15})
	Sfx.play("fire", -6.0)
	super.die()
