extends CharacterBody2D

@export var walk_speed: float = 34.0
@export var wander_radius: float = 95.0

var home_position := Vector2.ZERO
var destination := Vector2.ZERO
var wait_time := 0.0
var outfit_color := Color("#b96c55")

func _ready() -> void:
    home_position = global_position
    var colors := [Color("#b96c55"), Color("#658c70"), Color("#9b7cae"), Color("#c19a55")]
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
    move_and_slide()
    queue_redraw()

func _choose_destination() -> void:
    destination = home_position + Vector2(
        randf_range(-wander_radius, wander_radius),
        randf_range(-wander_radius, wander_radius)
    )

func _draw() -> void:
    draw_ellipse(Vector2(0, 6), Vector2(8, 3), Color(0, 0, 0, 0.25))
    draw_rect(Rect2(Vector2(-5, -1), Vector2(10, 10)), outfit_color)
    draw_rect(Rect2(Vector2(-4, -12), Vector2(8, 9)), Color("#d7a17e"))
    draw_rect(Rect2(Vector2(-5, -13), Vector2(10, 3)), Color("#49372d"))
    draw_rect(Rect2(Vector2(-3, -8), Vector2(1.5, 1.5)), Color("#272321"))
    draw_rect(Rect2(Vector2(2, -8), Vector2(1.5, 1.5)), Color("#272321"))
