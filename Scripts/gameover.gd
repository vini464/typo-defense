extends Control


@onready var kill_label: Label = $TextureRect/VBoxContainer2/KillLabel
@onready var elapsed_time_label: Label = $TextureRect/VBoxContainer2/ElapsedTimeLabel
@onready var wpm_label: Label = $TextureRect/VBoxContainer2/WPMLabel
@onready var mwpm: Label = $TextureRect/VBoxContainer2/MWPM
@onready var precision: Label = $TextureRect/VBoxContainer2/Precision




# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	kill_label.text = "Matou " + str(Globaldata.kills) + " zumbis.";
	elapsed_time_label.text = "Tempo decorrido: " + _format_time(Globaldata.elapsed_time) + ".";
	wpm_label.text = "Velocidade maxima: " + str(Globaldata.wpm) + " WPM."
	mwpm.text = "Velocidade media: " + str(Globaldata.avg_wpm) + " WPM."
	var text = "Precisao: %.2f %%" % Globaldata.precision
	precision.text = text
	


func _format_time(seconds: float) -> String:
	@warning_ignore("integer_division")
	var mins := int(seconds) / 60
	var secs := int(seconds) % 60
	return "%02d:%02d" % [mins, secs]


func _on_exit_pressed() -> void:
	get_tree().quit()
	pass # Replace with function body.


func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")


func _on_revive_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/main.tscn");
