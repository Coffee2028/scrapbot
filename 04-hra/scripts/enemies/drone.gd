extends Enemy
## Svářecí dron: pomalu letí k robotovi a kličkuje ze strany na stranu.
## Zraní dotykem.

const TEX := preload("res://assets/sprites/drone_anim.png")   # 2 snímky: točící se vrtule
const SPEED := 36.0

var _t := 0.0


func _init() -> void:
	hp = 3.0
	texture = TEX
	frames = 2
	anim_fps = 14.0
	radius = 6.0
	flying = true


func _ready() -> void:
	super._ready()
	_t = randf() * TAU


func think(delta: float) -> void:
	_t += delta
	var to_player := direction_to_player()
	var way := path_to_player(delta)                          # obletí zdi a bedny
	var side := way.orthogonal() * sin(_t * 3.0) * 0.8         # kličkování
	velocity = (way + side).normalized() * SPEED
	sprite.position.y = sin(_t * 6.0) * 1.0                     # vznáší se
	sprite.flip_h = to_player.x < 0.0
