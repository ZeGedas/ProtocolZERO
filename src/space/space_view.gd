extends Node2D

func _ready() -> void:
	# Kai scena pasikrauna, palaukiam sekundę, kad žaidėjas pasiruoštų
	await get_tree().create_timer(1.0).timeout
	
	# Paleidžiam dialogą
	DialogManager.start_dialog("intro")
	
	# Po dialogo pabaigos (arba tiesiog uždelsus) pereinam į planetą
	# Čia priklausomai nuo to, kaip nori: ar po dialogo, ar po laiko.
	# Paprasčiausias variantas - palaukti, kol žaidėjas paspaus kažką arba tiesiog 5 sekundes
	await get_tree().create_timer(10.0).timeout
	
	# Čia tavo perėjimo logika:
	# transition_to_planet()
