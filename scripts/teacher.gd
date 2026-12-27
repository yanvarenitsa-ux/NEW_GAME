extends CharacterBody2D

var health := 3
var teacher_type := "physics"
var patrol_time := 0.0
var target: Node2D
var attack_cooldown := 1.8
var attack_clock := 1.0
var hit_cooldown := 0.0
const AttackScript = preload("res://scripts/teacher_attack.gd")

func _ready() -> void:
    add_to_group("enemies")
    var collision := CollisionShape2D.new()
    var shape := CapsuleShape2D.new()
    shape.radius = 22
    shape.height = 66
    collision.shape = shape
    collision.position = Vector2(0,-33)
    add_child(collision)

func _physics_process(delta: float) -> void:
    patrol_time += delta
    attack_clock -= delta
    hit_cooldown = maxf(0.0, hit_cooldown - delta)
    var patrol_speed := 1.2 if teacher_type == "physics" else (1.7 if teacher_type == "math" else 0.85)
    var patrol_width := 65.0 if teacher_type != "craft" else 95.0
    velocity.x = sin(patrol_time*patrol_speed)*patrol_width
    if not is_on_floor():
        velocity.y += 1400.0*delta
    move_and_slide()
    if is_instance_valid(target) and attack_clock <= 0.0 and global_position.distance_to(target.global_position) < 560.0:
        _launch_attack()
    queue_redraw()

func _launch_attack() -> void:
    attack_clock = attack_cooldown
    var shot := Area2D.new()
    shot.set_script(AttackScript)
    get_tree().current_scene.add_child(shot)
    shot.global_position = global_position + Vector2(0,-42)
    shot.configure(teacher_type, target.global_position - shot.global_position)

func take_hit() -> void:
    if hit_cooldown > 0.0:
        return
    hit_cooldown = 0.4
    health -= 1
    position.x += 45
    if health <= 0:
        queue_free()

func _draw() -> void:
    var coat := Color("#f1f0e8") if teacher_type == "physics" else (Color("#b7a2d8") if teacher_type == "math" else Color("#5d9b78"))
    draw_rect(Rect2(-19,-49,38,42),coat)
    draw_circle(Vector2(0,-62),19,Color("#e8b58c"))
    draw_arc(Vector2(0,-66),19,PI,TAU,16,Color("#54443e"),8)
    draw_circle(Vector2(-7,-62),2.5,Color("#292d3a"))
    draw_circle(Vector2(7,-62),2.5,Color("#292d3a"))
    draw_line(Vector2(-8,-52),Vector2(8,-52),Color("#9e4545"),2)
    draw_line(Vector2(-10,-7),Vector2(-13,0),Color("#343d55"),7)
    draw_line(Vector2(10,-7),Vector2(13,0),Color("#343d55"),7)
    if teacher_type == "physics":
        draw_line(Vector2(20,-38),Vector2(34,-22),Color("#f5d34f"),5)
        draw_circle(Vector2(36,-19),5,Color("#8ce8ff"))
    elif teacher_type == "math":
        draw_line(Vector2(20,-40),Vector2(43,-5),Color("#d7a64b"),7)
        for mark in range(3):
            draw_line(Vector2(25+mark*5,-32+mark*8),Vector2(31+mark*5,-30+mark*8),Color("#fff0b0"),2)
    else:
        draw_line(Vector2(19,-38),Vector2(39,-18),Color("#80502f"),8)
        draw_rect(Rect2(34,-27,15,12),Color("#9aa4ae"))
