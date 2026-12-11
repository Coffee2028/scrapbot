extends Enemy
## Sprejovka (Lakovna): plechovka barvy na nožičkách. Rozběhne se k robotovi,
## zabliká a vybuchne – rozstříkne kruh kapek a nechá kaluž. Když ji robot
## rozstřílí dřív, zůstane po ní jen kaluž.

const TEX := preload("res://assets/sprites/bomber_anim.png")
const T_PAINT := preload("res://assets/sprites/bullet_paint.png")
const PUDDLE := preload("res://scripts/paint_puddle.gd")
const SPEED := 46.0

var _fuse := 0.0               # > 0: už bliká a za chvíli bouchne


func _init() -> void:
	hp = 2.0
	texture = TEX
	frames = 2
	anim_fps = 10.0
	radius = 5.0


func think(delta: float) -> void:
	if _fuse > 0.0:
		_fuse -= delta
		velocity = Vector2.ZERO
		sprite.modulate = Color(3, 2, 2.5) if int(_fuse * 14) % 2 == 0 else Color.WHITE
		if _fuse <= 0.0:
			_burst()
		return
	velocity = path_to_player(delta) * SPEED
	sprite.flip_h = velocity.x < 0.0
	if player and global_position.distance_to(player.global_position) < 26.0:
		_fuse = 0.6
		Sfx.play("blip", -2.0)


func _burst() -> void:
	for i in 8:
		shoot(Vector2.RIGHT.rotated(TAU * i / 8.0), 62.0, 1.5, T_PAINT)
	for p in get_tree().get_nodes_in_group("player"):
		if global_position.distance_to(p.global_position) < 18.0:
			p.take_damage(1)
	count_kill = false             # zničila se sama, robotovi se to nepočítá
	die()


func die() -> void:
	if _dead:
		return
	Sfx.play("paint")
	if room:
		room.add_child.call_deferred(PUDDLE.new().setup(position))
	super.die()
