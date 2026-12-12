extends CharacterBody2D

signal interaction_text(message: String)

@export var move_speed: float = 145.0
@export var world_size := Vector2(1560.0, 900.0)

var facing := Vector2.DOWN
var walking := false
var walk_frame := 0.0

@onready var camera: Camera2D = $Camera2D
@onready var interaction_area: Area2D = $InteractionArea

func _ready() -> void:
    _register_controls()
    camera.limit_left = 0
    camera.limit_top = 0
    camera.limit_right = int(world_size.x)
    camera.limit_bottom = int(world_size.y)
    camera.make_current()

func _register_controls() -> void:
    _add_key_action("move_up", KEY_W)
    _add_key_action("move_up", KEY_UP)
    _add_key_action("move_down", KEY_S)
    _add_key_action("move_down", KEY_DOWN)
    _add_key_action("move_left", KEY_A)
    _add_key_action("move_left", KEY_LEFT)
    _add_key_action("move_right", KEY_D)
    _add_key_action("move_right", KEY_RIGHT)
    _add_key_action("interact", KEY_E)
    _add_key_action("phone", KEY_Q)

func _add_key_action(action_name: String, key: Key) -> void:
    if not InputMap.has_action(action_name):
        InputMap.add_action(action_name)
    var event := InputEventKey.new()
    event.keycode = key
    if not InputMap.action_has_event(action_name, event):
        InputMap.action_add_event(action_name, event)

func _physics_process(delta: float) -> void:
    var direction := Vector2(
        Input.get_axis("move_left", "move_right"),
        Input.get_axis("move_up", "move_down")
    ).normalized()

    walking = direction.length() > 0.05
    if walking:
        facing = direction
        walk_frame += delta * 10.0

    velocity = direction * move_speed
    move_and_slide()

    global_position.x = clampf(global_position.x, 12.0, world_size.x - 12.0)
    global_position.y = clampf(global_position.y, 12.0, world_size.y - 12.0)
    queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("interact"):
        _interact_with_nearest()
        get_viewport().set_input_as_handled()

func _interact_with_nearest() -> void:
    var nearest: Node2D = null
    var nearest_distance := INF

    for candidate in interaction_area.get_overlapping_bodies():
        if not candidate.is_in_group("interactable"):
            continue
        var distance := global_position.distance_to(candidate.global_position)
        if distance < nearest_distance:
            nearest = candidate
            nearest_distance = distance

    if nearest and nearest.has_method("interact"):
        var message: String = nearest.interact()
        interaction_text.emit(message)
    else:
        interaction_text.emit("Nobody is close enough to talk to.")

func _draw() -> void:
    # Compact pixel-art character with a two-frame walk cycle.
    var step := 2.0 if walking and int(walk_frame) % 2 == 0 else 0.0
    draw_rect(Rect2(Vector2(-8, 6), Vector2(16, 5)), Color(0.06, 0.07, 0.08, 0.30))
    draw_rect(Rect2(Vector2(-6, 1 + step), Vector2(5, 7)), Color("#26364a"))
    draw_rect(Rect2(Vector2(1, 1 - step), Vector2(5, 7)), Color("#26364a"))
    draw_rect(Rect2(Vector2(-7, -9), Vector2(14, 13)), Color("#3479a8"))
    draw_rect(Rect2(Vector2(-9, -7), Vector2(3, 9)), Color("#285e83"))
    draw_rect(Rect2(Vector2(6, -7), Vector2(3, 9)), Color("#285e83"))
    draw_rect(Rect2(Vector2(-3, -13), Vector2(6, 5)), Color("#c98d68"))
    draw_rect(Rect2(Vector2(-6, -21), Vector2(12, 10)), Color("#d9a17c"))
    draw_rect(Rect2(Vector2(-7, -22), Vector2(14, 4)), Color("#30251f"))
    draw_rect(Rect2(Vector2(-5, -17), Vector2(2, 2)), Color("#24201e"))
    draw_rect(Rect2(Vector2(3, -17), Vector2(2, 2)), Color("#24201e"))
