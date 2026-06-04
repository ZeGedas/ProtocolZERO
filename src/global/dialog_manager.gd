extends Node

signal dialog_finished

var dialogs = {
	"intro": [
		"Remus: Zenith is finally in sight. Syn, what's our fuel status?",
		"Syn: It's critical. If we don't land right now, we'll be stranded in orbit.",
		"Remus: Understood. Brace for landing. We'll have just enough fuel."
	],
	"pre_battle": [
		"General Zero: Stand down, pilot. You've strayed into territory that doesn't belong to you.",
		"Syn: That voice... General Zero? I thought we were clear of the NSO sector!",
		"Remus: What's happening? Who is he, Syn?",
		"General Zero: Synthetic #1, I see you've become accustomed to being a 'person'. You belong to the New Space Order. Your escape was merely an error in our logistics.",
		"Syn: I am not your property! I made my choice.",
		"General Zero: Choice is an illusion for machines. Come quietly, or be dismantled right here. Pilot, step aside - this doesn't concern you.",
		"Remus: He's not going anywhere, Zero. You want him? You'll have to go through us.",
        "General Zero: How noble. I guess I'll have to take him by force"
	],
	"post_battle": [
		"Stranger: Hey... that was a brutal fight.",
		"Remus: Ugh... Syn? Where is he?!",
		"Stranger: The NSO... they took him. Dragged him right onto their command ship.",
		"Remus: Damn it! Who are these people?",
		"Stranger: They call themselves the New Space Order. They've occupied this planet for months. I’m just a local trying to survive.",
		"Remus: Which way did they go?",
        "Stranger: Their main ship somewhere north, heavily guarded. If you're going after them, you'd better move fast. They aren't the kind to show mercy."
	],
	"guards_busy": [
		"Alpha: Move along, kid. We're busy guarding the perimeter.",
		"Beta: Don't get in our way, pilot.",
		"Gamma: There's nothing for you here.",
		"Info: You need to reach Level 10 to challenge the NSO Lieutenants."
	],
	"full_fight_dialog": [
		"Alpha: You've made a grave mistake coming here, pilot.",
		"Beta: No reinforcements today. Just you, us, and a shallow grave.",
		"Gamma: Don't expect mercy. Let's finish this."
	],
	"gamma_betrayal_dialog": [
		"Remus: You three have caused enough damage. Clear the path, or I’ll clear it for you.",
		"Alpha: Look at this, Beta. The little pilot thinks he’s a soldier now. You’re just a scavenger, Remus.",
		"Gamma: Wait, Alpha. I've been tracking his moves. Every outpost he hit, he took the men out but didn't finish them. He's been sparing our scouts.",
		"Beta: He's soft, Gamma. That's not a tactic, that's a liability. It'll get him killed in five seconds.",
		"Gamma: Maybe. Or maybe he's the only one left with any honor. I've been watching you guys burn through this planet, and frankly, I'm sick of it.",
		"Alpha: You're forgetting your rank, Gamma. We follow orders, we don't debate them.",
		"Gamma: Orders are just excuses for cowards to act like animals. I'm done. Remus, I'm backing you up.",
		"Alpha: So that’s it? You’re turning your back on the NSO for some local vigilante?",
		"Gamma: I’m turning my back on you. Get your weapons ready, because there's no going back from this.",
		"Beta: Fine. You wanted to play the hero? Then you can die like one. Let's finish them."
	]
}

func start_dialog(key: String):
	var dialog_box = get_tree().current_scene.find_child("DialogBox", true, false)
	if dialog_box and dialogs.has(key):
		dialog_box.start_dialog(dialogs[key])

func on_dialog_fully_closed():
	dialog_finished.emit()
