extends CharacterBody2D

var rival_name := "Другой класс"
var shirt_color := Color("#e66b55")
var target: Node2D
var health := 4
var attack_cooldown := 0.0
var hit_cooldown := 0.0
var patrol_clock := 0.0

func _ready() -> void:
    add_to_group("enemies")
    add_to_group("rivals")
    var collision := CollisionShape2D.new()
    var shape := CapsuleShape2D.new()
    shape.radius = 18
    shape.height = 58
    collision.shape = shape
    collision.position = Vector2(0, -29)
    add_child(collision)

func _physics_process(delta: float) -> void:
    patrol_clock += delta
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    hit_cooldown = maxf(0.0, hit_cooldown - delta)
    if is_instance_valid(target):
        var offset := target.global_position - global_position
        if offset.length() < 390.0 and absf(offset.x) > 42.0:
            velocity.x = sign(offset.x) * 105.0
        else:
            velocity.x = sin(patrol_clock * 1.4) * 55.0
        if offset.length() < 48.0 and attack_cooldown <= 0.0:
            if target.has_method("take_damage"):
                target.take_damage()
            attack_cooldown = 1.0
    if not is_on_floor():
        velocity.y += 1400.0 * delta
    move_and_slide()
    queue_redraw()

func take_hit(amount: int = 1) -> void:
    if hit_cooldown > 0.0:
        return
    hit_cooldown = 0.18
    health -= amount
    velocity.x = -sign(target.global_position.x - global_position.x) * 180.0 if is_instance_valid(target) else -120.0
    velocity.y = -110.0
    if health <= 0:
        queue_free()

func _draw() -> void:
    draw_circle(Vector2(0, 3), 15, Color(0.1, 0.1, 0.1, 0.22))
    draw_rect(Rect2(-13, -43, 26, 30), shirt_color)
    draw_rect(Rect2(-9, -39, 5, 22), shirt_color.lightened(0.22))
    draw_circle(Vector2(0, -56), 15, Color("#f0c39b"))
    draw_arc(Vector2(0, -59), 15, PI, TAU, 14, Color("#46352e"), 8)
    draw_circle(Vector2(-5, -56), 2, Color("#26364a"))
    draw_circle(Vector2(5, -56), 2, Color("#26364a"))
    draw_line(Vector2(-6, -47), Vector2(6, -47), Color("#9e4545"), 2)
    draw_line(Vector2(-7, -13), Vector2(-9, 0), Color("#29364c"), 6)
    draw_line(Vector2(7, -13), Vector2(9, 0), Color("#29364c"), 6)
    draw_line(Vector2(12, -34), Vector2(22, -24), Color("#f0c39b"), 5)
    draw_circle(Vector2(24, -23), 5, Color("#f4c56b"))
