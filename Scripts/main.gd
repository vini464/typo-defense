extends Node2D

@export var POPULATIONLIMIT := 100;
@export var MAXPOPULATION := 10;
@export var WORDDB := [
  "casa", "mesa", "gato", "bola", "rato", "pato", "sapo", "vaca", "fogo", "agua", "terra", "vento", "chuva", "neve", "sol",
  "lua", "ceu", "mar", "rio", "lago", "flor", "folha", "galho", "raiz", "fruto", "grama", "pedra", "areia", "barro", "lama",
  "mato", "selva", "bosque", "ilha", "praia", "onda", "barco", "remo", "vela", "porto", "porta", "janela", "parede",
  "teto", "piso", "quarto", "sala", "cozinha", "cama", "cadeira", "banco", "tapete", "chave", "livro", "papel", "carta", "caneta",
  "lapis", "tinta", "quadro", "roupa", "camisa", "calca", "meia", "sapato", "bota", "luva", "capa", "bolso", "cinto",
  "mala",
  "caixa",
  "saco",
  "pote",
  "copo",
  "prato",
  "garfo",
  "faca",
  "colher",
  "panela",
  "arroz",
  "feijao",
  "carne",
  "peixe",
  "ovo",
  "leite",
  "queijo",
  "fruta",
  "banana",
  "manga",
  "uva",
  "pera",
  "maca",
  "limao",
  "laranja",
  "tomate",
  "batata",
  "milho",
  "trigo",
  "aveia",
  "amigo",
  "escola",
  "aluno",
  "mestre",
  "turma",
  "aula",
  "prova",
  "nota",
  "texto",
  "frase",
  "letra",
  "palavra",
  "numero",
  "conta",
  "soma",
  "regra",
  "jogo",
  "fase",
  "ponto",
  "tempo",
  "carro",
  "moto",
  "roda",
  "motor",
  "pista",
  "rua",
  "ponte",
  "estrada",
  "trilha",
  "mapa",
  "norte",
  "sul",
  "leste",
  "oeste",
  "cidade",
  "vila",
  "campo",
  "torre",
  "castelo",
  "muro",
  "zumbi",
  "heroi",
  "arma",
  "escudo",
  "espada",
  "arco",
  "flecha",
  "alvo",
  "tiro",
  "dano",
  "vida",
  "cura",
  "poder",
  "defesa",
  "ataque",
  "combate",
  "batalha",
  "perigo",
  "medo",
  "coragem",
  "abrigo",
  "resgate",
  "socorro",
  "sinal",
  "radio",
  "comando",
  "teclado",
  "tecla",
  "codigo",
  "senha",
  "sistema",
  "arquivo",
  "rede",
  "dados",
  "tela",
  "mouse",
  "cursor",
  "energia",
  "bateria",
  "circuito",
  "correr",
  "andar",
  "saltar",
  "pular",
  "lutar",
  "vencer",
  "perder",
  "buscar",
  "achar",
  "abrir",
  "fechar",
  "entrar",
  "sair",
  "subir",
  "descer",
  "nadar",  "voar",  "girar",  "parar", "seguir"];
@export var spawns: Array[Node2D] = [];


@onready var enemies: Node2D = $enemies;
@onready var ENEMYFACTORY := preload("uid://7nayccw5hsef");
@onready var player: Player = $Player
@onready var timelabel: Label = $CanvasLayer/Control/elapsedtime/timelabel
@onready var timer: Timer = $Timer
@onready var lifemeasure: TextureRect = $CanvasLayer/Control/lifemeasure


var selected_enemy : Enemy = null;
var elapsed_time := 0.0
var enemy_speed = 100;
var MAXENEMYSPEED = 500;
var kills  := 0;
#var characters := 0;
var wrong_chars := 0;
var correct_chars := 0;
var wpm := 0;
var maxwpm := 0;
var last_chars := 0;


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return;
	if not event.is_pressed() or event.is_echo():
		return
	if not player.alive:
		return
		

	var key_event : InputEventKey = event;
	if (not (key_event.keycode & KEY_SPECIAL)) && (key_event.unicode !=0):
		var l := String.chr(key_event.unicode);
		print("you are pressing: ", l);
		if selected_enemy != null:
			if selected_enemy.damage(l):
				print("hit")
				clear_selected_enemy()
			else:
				wrong_chars += 1;
		else:
			for enemy in enemies.get_children():
				if enemy is Enemy:
					print("enemy: ", enemy)
					if enemy.damage(l):
						player.enemy = enemy;
						selected_enemy = enemy;
						clear_selected_enemy();
						break;
				
						

func clear_selected_enemy():
	correct_chars += 1;
	if selected_enemy.check_died():
		
		kills += 1;
		player.attack();
		player.enemy = null;
		selected_enemy.explode();
		selected_enemy = null;

func _process(delta: float) -> void:
	if player.alive:
		elapsed_time += delta;
		maxwpm = max(wpm, maxwpm);
		timelabel.text = str(wpm) + " WPM"
		lifemeasure.scale.x = player.life/100.0;
	else:
		Globaldata.avg_wpm = int(correct_chars*12.0/elapsed_time if elapsed_time != 0 else 0)
		Globaldata.precision = (correct_chars/float(correct_chars+wrong_chars)) * 100.0;
		Globaldata.wpm = maxwpm;
		Globaldata.elapsed_time = elapsed_time;
		Globaldata.kills = kills;
		get_tree().change_scene_to_file("res://Scenes/gameover.tscn")
	

func _on_timer_timeout() -> void:
	print("timesup - enemies: ", enemies.get_children().size())
	if enemies.get_children().size() < MAXPOPULATION:
		var e : Enemy = ENEMYFACTORY.instantiate();
		e.position = spawns[randi_range(0, spawns.size()-1)].global_position;
		e.speed = enemy_speed;
		e.player = player;
		e.scale = player.scale;
		e.word = WORDDB[randi_range(0, WORDDB.size()-1)];
		
		enemies.add_child(e);
		


func _on_level_up_timeout() -> void:
	print("level upo")
	MAXPOPULATION = min(MAXPOPULATION+5, POPULATIONLIMIT)
	timer.wait_time = max(timer.wait_time / 1.1, 0.2);
	enemy_speed = min(enemy_speed+2, MAXENEMYSPEED)
	


func _on_wpm_timer_timeout() -> void:
	wpm = int(((correct_chars - last_chars)/5.0)*6);
	last_chars = correct_chars;
	maxwpm = max(maxwpm, wpm);
	
