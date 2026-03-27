class_name Player
extends CharacterBody2D

var player_direction: Vector2
@onready var hitbox = $Hitbox

# Stamina
var stamina: float = 100.0
var max_stamina: float = 100.0
var stamina_drain: float = 25.0
var stamina_regen: float = 15.0
var can_sprint: bool = true

func _ready() -> void:
	add_to_group("player")
