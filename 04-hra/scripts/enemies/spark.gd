extends Enemy
## Jiskra (Jádro): elektrická kulička. Chvíli se vznáší, vystřelí trojici střel
## a zmizí – za chvíli se objeví jinde kousek od robota (místo je předem vidět).
## Když je pryč, nedá se trefit.

const TEX := preload("res://assets/sprites/spark_anim.png")

enum Mode { FLOAT, GONE }

var mode := Mode.FLOAT
var timer := 1.2
var _t := 0.0


func _init() -> void:
	hp = 2.5
	texture = TEX
	frames = 2
	anim_fps = 12.0
	radius = 5.0
	flying = true


func _ready() -> void:
	super._ready()
	timer = randf_range(0.6, 1.4)


func think(delta: float) -> void:
	_t += delta
	timer -= delta
	velocity = Vector2.ZERO
	match mode:
		Mode.FLOAT:
			sprite.position.y = sin(_t * 5.0) * 1.5
			if timer <= 0.0:
				var dir := direction_to_player()
				for a in [-0.25, 0.0, 0.25]:
					shoot(dir.rotated(a), 80.0)
				Sfx.play("teleport", -6.0)
				_vanish()
		Mode.GONE:
			queue_redraw()
			if timer <= 0.0:
				mode = Mode.FLOAT
				timer = 1.3 / level_speed
				sprite.visible = true
				collision_layer = 4
				queue_redraw()


func _vanish() -> void:
	mode = Mode.GONE
	timer = 0.6
	sprite.visible = false
	collision_layer = 0                       # teď ji nejde trefit ani se o ni zranit
	Fx.sparks(get_parent(), position, "turquoise", 8, 60.0)
	# nové místo: náhodně 40–65 px od robota, uvnitř místnosti a mimo bedny
	if player and room:
		var spot: Vector2 = player.position + Vector2.RIGHT.rotated(randf() * TAU) * randf_range(40.0, 65.0)
		position = room._free_spot(spot)


func is_active() -> bool:
	return super.is_active() and mode == Mode.FLOAT


func _draw() -> void:
	if mode == Mode.GONE and int(timer * 12) % 2 == 0:
		draw_arc(Vector2.ZERO, 6.0, 0.0, TAU, 16, Color(0.1, 0.9, 0.85, 0.8), 1.0)
