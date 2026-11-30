extends CharacterBody2D
class_name Enemy


@export var player : Player = null
@export var word : String = "example";
@export var speed : float = 50.0;
@onready var code_label: Label = $Control/CodeLabel
@onready var sprite: AnimatedSprite2D = $sprite
@onready var explosionfx: CPUParticles2D = $explosion/explosionfx
@onready var audio: AudioStreamPlayer2D = $audio
@onready var sfx: Timer = $sfx
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D


var can_atack = false;
var alive = true;
var index = 0;
var walking =true;
var attacking = false;

func _ready() -> void:
	sfx.wait_time = randi_range(3, 7);
	update_label()

func update_label() -> void:
	code_label.text = word.substr(index)
	if index > 0:
		code_label.add_theme_color_override("font_color", Color.RED)

func _physics_process(delta: float) -> void:
	var direction = global_position.direction_to(player.global_position) if player != null else Vector2.ZERO; 
	if alive:
		if walking:
			velocity = direction*speed;
			move_and_slide();
		else:
			if can_atack:
				attack();
			
# retorna se deu dano
func damage(l: String) -> bool:
	if index < word.length() && l == word[index]:
		velocity = Vector2.ZERO;
		index += 1;
		update_label()
		return true;
	return false;

func attack():
	if alive and can_atack and is_instance_valid(player) and !attacking:
		can_atack = false;
		sprite.play("attack");
		attacking = true;
		await sprite.animation_finished
		attacking = false;
		
		if alive and is_instance_valid(player):
			player.take_damage(10);
			sprite.play("walking");



func check_died() -> bool:
	if index == word.length():
		alive = false;
		code_label.visible = false
		collision_shape_2d.set_deferred("disabled", true)
		sfx.stop()
		return true;
	return false;
	
	
func explode():
	sprite.visible = false;
	explosionfx.emitting = true;
	await explosionfx.finished
	queue_free()


func _on_attack_cooldown_timeout() -> void:
	can_atack = true;
	


func _on_sfx_timeout() -> void:
	audio.play()
