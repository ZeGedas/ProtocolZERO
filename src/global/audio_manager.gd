extends Node

var music_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	add_child(music_player)
	music_player.bus = "Music" # Gali sukurti 'Music' bus'ą Audio skydelyje

	sfx_player = AudioStreamPlayer.new()
	add_child(sfx_player)
	sfx_player.bus = "SFX" # Gali sukurti 'SFX' bus'ą Audio skydelyje

func play_music(path: String) -> void:
	if music_player.stream and music_player.stream.resource_path == path:
		return
		
	music_player.stream = load(path)
	music_player.play()

func play_click_sfx() -> void:
	# Čia įkeliamas tavo vienas efektas
	sfx_player.stream = load("res://assets/sfx/146721__leszek_szary__menu-click.wav")
	sfx_player.play()
"res://assets/music/Battle.wav"
"res://assets/music/PlanetZenith.wav"
"res://assets/music/Space.wav"
