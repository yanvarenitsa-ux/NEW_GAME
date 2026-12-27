extends Node2D

var target: Node2D
var follow_offset := Vector2.ZERO
var attack_cooldown := 0.0
var bob_time := 0.0
var friend_color := Color("#63c7a5")

func _ready() -> void:
    var colors := [Color("#63c7a5"), Color("#e6a85b"), Color("#8b9fe8")]
    friend_color = colors[randi() % colors.size()]
    z_index = 2

func _process(delta: float) -> void:
    if not is_instance_valid(target):
        queue_free()
        return
    bob_time += delta
    var desired := target.global_position + follow_offset + Vector2(0, sin(bob_time * 4.0) * 4.0)
    global_position = global_position.lerp(desired, minf(1.0, delta * 5.0))
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    if attack_cooldown <= 0.0:
        var nearest: Node2D
        var nearest_distance := 260.0
        for enemy in get_tree().get_nodes_in_group("enemies"):
            if not is_instance_valid(enemy):
                continue
            var distance := global_position.distance_to(enemy.global_position)
            if distance < nearest_distance:
                nearest_distance = distance
                nearest = enemy
        if is_instance_valid(nearest) and nearest.has_method("take_hit"):
            nearest.take_hit(1)
            attack_cooldown = 1.15

func _draw() -> void:
    draw_circle(Vector2(0, 3), 15, Color(0.1, 0.1, 0.1, 0.2))
    draw_rect(Rect2(-11, -34, 22, 24), friend_color)
    draw_circle(Vector2(0, -43), 12, Color("#f0c39b"))
    draw_arc(Vector2(0, -46), 12, PI, TAU, 12, Color("#49372f"), 6)
    draw_circle(Vector2(-4, -43), 1.8, Color("#26364a"))
    draw_circle(Vector2(4, -43), 1.8, Color("#26364a"))
    draw_line(Vector2(-7, -10), Vector2(-9, 0), Color("#26364a"), 5)
    draw_line(Vector2(7, -10), Vector2(9, 0), Color("#26364a"), 5)
    draw_line(Vector2(10, -27), Vector2(18, -35), Color("#f0c39b"), 4)
    draw_circle(Vector2(19, -36), 4, Color("#ffe28a"))
