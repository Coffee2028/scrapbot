extends Enemy
## Licí robot (Slévárna): pomalu chodí a hází pánev roztaveného kovu tam, kde robot stojí.
## Místo dopadu je předem vidět (kroužek), po dopadu se rozletí kruh žhavých kapek.

const TEX := preload("res://assets/sprites/ladle_anim.png")
const T_FIRE := preload("res://assets/sprites/bullet_fire.png")
const SPEED := 18.0

var cooldown := 2.0


func _init() -> void:
	hp = 6.0
	texture = TEX
	frames = 2
	radius = 7.0


func _ready() -> void:
	super._ready()
	cooldown = randf_range(1.0, 2.2)


func think(delta: float) -> void:
	cooldown -= delta
	var to_player := direction_to_player()
	velocity = to_player.orthogonal() * SPEED * (1.0 if int(cooldown) % 2 == 0 else -1.0)
	sprite.flip_h = to_player.x < 0.0
	sprite.frame = 1 if cooldown < 0.4 else 0       # pánev se rozžhaví
	if cooldown <= 0.0 and player and room:
		cooldown = 2.8 / level_speed
		var lob := Lob.new().setup(position + Vector2(0, -8), player.position, T_FIRE, 0.9)
		lob.bullets = 6
		lob.bullet_speed = 48.0 * level_speed
		room.add_child(lob)
		Sfx.play("fire", -6.0)
