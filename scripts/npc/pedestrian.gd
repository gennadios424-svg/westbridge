extends CharacterBody2D

@export var walk_speed: float = 32.0
@export var wander_radius: float = 88.0
@export var character_name: String = "Westbridge Resident"

var home_position := Vector2.ZERO
var destination := Vector2.ZERO
var wait_time := 0.0
var outfit_color := Color("#b96c55")
var greeting := "Hey. Haven't seen you around before."
var walk_frame := 0.0

func _ready() -> void:
    add_to_group("interactable")
    home_position = global_position
    var colors: Array[Color] = [
        Color("#b96c55"), Color("#658c70"), Color("#9b7cae"),
        Color("#c19a55"), Color("#557e9e"), Color("#aa8c72")
    ]
    outfit_color = colors[randi() % colors.size()]
    _choose_destination()

func _physics_process(delta: float) -> void:
    if wait_time > 0.0:
        wait_time -= delta
        velocity = Vector2.ZERO
    else:
        var direction := global_position.direction_to(destination)
        if global_position.distance_to(destination) < 5.0:
            velocity = Vector2.ZERO
            wait_time = randf_range(1.0, 3.5)
            _choose_destination()
        else:
            velocity = direction * walk_speed
            walk_frame += delta * 8.0
    move_and_slide()
    queue_redraw()

func _choose_destination() -> void:
    destination = home_position + Vector2(
        randf_range(-wander_radius, wander_radius),
        randf_range(-wander_radius, wander_radius)
    )

func interact() -> String:
    var lines := [
        "Hey. Haven't seen you around before.",
        "Quiet day in Eastbridge, isn't it?",
        "You new around here? Welcome to the neighborhood.",
        "People have been talking about the old rivalry again.",
        "I'm just trying to get through the day. Take care."
    ]
    return character_name + ": " + lines[randi() % lines.size()]

func _draw() -> void:
    var step := 1.0 if int(walk_frame) % 2 == 0 else 0.0
    # Pixel shadow is built from small rectangles (no non-existent ellipse draw call).
    draw_rect(Rect2(Vector2(-6, 6), Vector2(12, 3)), Color(0, 0, 0, 0.22))
    draw_rect(Rect2(Vector2(-5, 0 + step), Vector2(4, 8)), Color("#333b46"))
    draw_rect(Rect2(Vector2(1, 0 - step), Vector2(4, 8)), Color("#333b46"))
    draw_rect(Rect2(Vector2(-6, -10), Vector2(12, 12)), outfit_color)
    draw_rect(Rect2(Vector2(-4, -12), Vector2(8, 3)), outfit_color.lightened(0.12))
    draw_rect(Rect2(Vector2(-4, -20), Vector2(8, 9)), Color("#d7a17e"))
    draw_rect(Rect2(Vector2(-5, -21), Vector2(10, 4)), Color("#49372d"))
    draw_rect(Rect2(Vector2(-3, -16), Vector2(1.5, 1.5)), Color("#272321"))
    draw_rect(Rect2(Vector2(2, -16), Vector2(1.5, 1.5)), Color("#272321"))
