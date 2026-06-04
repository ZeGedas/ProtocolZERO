extends Node

var has_met_general_zero: bool = false
var syn_captured: bool = false

var kills: int = 0
var mercies: int = 0

func record_action(is_kill: bool):
	if is_kill: kills += 1
	else: mercies += 1
