extends Area2D
## Kotoučová pila: letí ve směru střelby, zpomalí a vrátí se k robotovi jako bumerang.
## Řeže všechno, co potká (stejného nepřítele znovu až po 0,3 s). O zeď nebo bednu se hned otočí.

const TEX := preload("res://assets/sprites/saw.png")
const SPEED := 170.0
const OUT_TIME := 0.42        # jak dlouho letí ven (pak se vrací)

var dir := Vector2.RIGHT
var damage := 1.0
var shooter: Node2D
var sprite: Sprite2D
var _t := 0.0
var _back := false
var _rehit := {}               # nepřítel → za kolik sekund ho jde znovu říznout
var _hit_any := false


func setup(pos: Vector2, the_dir: Vector2, dmg: float, the_shooter: Node2D) -> Area2D:
	position = pos
	dir = the_dir
	damage = dmg
	shooter = the_shooter
	return self


func _ready() -> void:
	z_index = 3
	collision_layer = 0
	collision_mask = 1 | 4          # zdi a bedny, nepřátelé
	sprite = Sprite2D.new()
	sprite.texture = TEX
	sprite.hframes = 2
	add_child(sprite)
	var shape := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 5.0
	shape.shape = c
	add_child(shape)
	add_to_group("saws")
	Stats.shots += 1


func _physics_process(delta: float) -> void:
	_t += delta
	sprite.rotation += 25.0 * delta
	sprite.frame = int(_t * 20.0) % 2
	var v: Vector2
	if not _back:
		v = dir * SPEED * (1.0 - 0.5 * _t / OUT_TIME)
		if _t >= OUT_TIME:
			_turn()
	else:
		if not is_instance_valid(shooter) or _t > 4.0:
			queue_free()
			return
		var to := shooter.position - position
		if to.length() < 8.0:          # robot ji chytil
			queue_free()
			return
		v = to.normalized() * SPEED * 1.15
	position += v * delta
	for k in _rehit.keys():
		_rehit[k] -= delta
	for body in get_overlapping_bodies():
		if body.is_in_group("enemies"):
			if body.is_active() and _rehit.get(body, 0.0) <= 0.0:
				_rehit[body] = 0.3
				if not _hit_any:
					Stats.hits += 1
				_hit_any = true
				shooter.strike(body, damage, v.normalized())
				Sfx.play("saw", -12.0, 0.2)
		elif not _back:                 # zeď nebo bedna: řízne do ní a otočí se zpátky
			if body.has_method("hit"):
				body.hit(damage, dir)
			Fx.sparks(get_parent(), position, "white", 4, 50.0)
			_turn()


## Otočka zpátky k robotovi: cestou zpět může říznout každého znovu.
func _turn() -> void:
	_back = true
	_rehit.clear()
