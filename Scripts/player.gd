extends Node2D
class_name Player

@onready var gun: AnimatedSprite2D = $arm/gun
@onready var fire: CPUParticles2D = $arm/gun/fire
@onready var arm: Node2D = $arm
@onready var player: AnimatedSprite2D = $player
@onready var atackarea: Area2D = $atackarea
@onready var tiro: AudioStreamPlayer2D = $tiro


@export var enemy: Enemy = null;
@export var life: int = 100;
var alive = true

var lastposition := Vector2.ZERO

func _process(delta: float) -> void:
	if alive: 
		if enemy != null:
			lastposition = enemy.global_position;

		arm.look_at(lastposition)

func attack():
	if alive:
		if enemy != null and enemy in atackarea.get_overlapping_bodies():
			bat();
		else:
			shoot();

func bat():
	if alive:
		arm.rotation = 0;
		gun.rotation = 0;
		gun.play("bat");
		await gun.animation_finished
		gun.rotation = -90;
		gun.play("idle");
	
func take_damage(amount: int):
	if alive:
		life -= amount;
		if life <= 0:
			alive = false;
			arm.visible = false;
			player.play("die");
	
func shoot():
	if alive:
		tiro.play();
		gun.play("shoot");
		fire.emitting = true;
		await fire.finished;
		gun.play("idle");


func _on_atackarea_body_entered(body: Node2D) -> void:
	if body is Enemy:
		body.walking = false
