extends Node2D

const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")

var player: WuxiaPlayer
var enemy: BanditEnemy
var info: Label
var hp: Label
var enemy_hp: Label
var elapsed := 0.0
var ended := false

func _ready() -> void:
	var ground := StaticBody2D.new()
	ground.position = Vector2(640,680)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(1600,80)
	shape.shape = rect
	ground.add_child(shape)
	add_child(ground)

	player = PlayerScript.new()
	player.position = Vector2(330,680)
	player.add_to_group("player")
	player.attack_requested.connect(_on_attack)
	add_child(player)

	enemy = EnemyScript.new()
	enemy.position = Vector2(850,680)
	enemy.defeated.connect(_on_defeated)
	add_child(enemy)

	var title := _label("江湖 · 问剑", Vector2(36,24), 30, Color("#f0e5cb"))
	info = _label("竹林山道  |  第一战：拦路山贼", Vector2(38,68), 17, Color("#d4d0bd"))
	hp = _label("", Vector2(38,118), 20, Color("#e5c9a4"))
	enemy_hp = _label("", Vector2(920,118), 20, Color("#e5b5a4"))
	_label("A / D 移动    W / 空格 跳跃    J 普攻    K 重击    L 格挡", Vector2(38,650), 17, Color("#e1d8c6"))

func _label(text: String, pos: Vector2, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.position = pos
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	add_child(label)
	return label

func _process(delta: float) -> void:
	elapsed += delta
	if is_instance_valid(enemy) and not ended:
		enemy.pursue(player.global_position, delta)
		enemy_hp.text = "山贼  %d / %d" % [enemy.health, enemy.max_health]
	hp.text = "气血  %d / %d" % [player.health, player.max_health]
	if player.health <= 0 and not ended:
		ended = true
		info.text = "你已力竭。按 R 重新开始。"
	if ended and Input.is_key_pressed(KEY_R):
		get_tree().reload_current_scene()
	queue_redraw()

func _on_attack(damage: int, reach: float) -> void:
	if not is_instance_valid(enemy) or ended:
		return
	var dx := enemy.global_position.x - player.global_position.x
	if signf(dx) == float(player.facing) and absf(dx) <= reach:
		enemy.take_damage(damage)

func _on_defeated() -> void:
	info.text = "山贼已败！竹林山道暂时安全。"

func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720),Color("#18251f"))
	for i in range(7):
		var x := float(i)*220-40
		draw_polygon(PackedVector2Array([Vector2(x,470),Vector2(x+95,210+(i%3)*32),Vector2(x+190,470)]),PackedColorArray([Color("#263a31")]))
	for i in range(13):
		var x := float(i)*112+22
		var sway := sin(elapsed*0.8+float(i))*7
		draw_line(Vector2(x,0),Vector2(x+sway,620),Color("#304b3c"),8)
		for j in range(5):
			var y := 80.0+float(j)*105+float(i%3)*20
			draw_line(Vector2(x+sway,y),Vector2(x-42+sway,y-35),Color("#56715a"),4)
			draw_line(Vector2(x+sway,y+22),Vector2(x+46+sway,y-18),Color("#56715a"),4)
	draw_rect(Rect2(0,620,1280,100),Color("#343a2c"))
	draw_line(Vector2(0,620),Vector2(1280,620),Color("#8a7956"),3)
