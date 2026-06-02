extends Node

var item_database = {
	"medkit20": {
		"name": "Med-Pack-20",
		"description": "Heals by 20%",
		"type": "HEAL_HP",
		"value": 20,
		"icon_color": Color(0.8, 0.2, 0.2)
	},
	"medkit50": {
		"name": "Med-Pack-50",
		"description": "Heals by 50%",
		"type": "HEAL_HP",
		"value": 50,
		"icon_color": Color(0.8, 0.2, 0.2)
	},
	"medkit100": {
		"name": "Med-Pack-100",
		"description": "Fully heals",
		"type": "HEAL_HP",
		"value": 100,
		"icon_color": Color(0.8, 0.2, 0.2)
	},
	"ap_pack20": {
		"name": "AP Charger-20",
		"description": "Recharges 20% AP",
		"type": "RESTORE_AP",
		"value": 20,
		"icon_color": Color(0.2, 0.6, 0.9)
	},
	"ap_pack50": {
		"name": "AP Charger-50",
		"description": "Recharges 50% AP",
		"type": "RESTORE_AP",
		"value": 50,
		"icon_color": Color(0.2, 0.6, 0.9)
	},
	"ap_pack100": {
		"name": "AP Charger-100",
		"description": "Recharges 100% AP",
		"type": "RESTORE_AP",
		"value": 100,
		"icon_color": Color(0.2, 0.6, 0.9)
	},
	"revive50": {
		"name": "Revive Kit-50",
		"description": "Revives party member with 50% HP",
		"type": "REVIVE",
		"value": 50,
		"icon_color": Color(0.2, 0.8, 0.4)
	},
	"revive100": {
		"name": "Revive Kit-100",
		"description": "Revives party member with full HP",
		"type": "REVIVE",
		"value": 100,
		"icon_color": Color(0.2, 0.8, 0.4)
	}
}

# Žaidėjo turimi daiktai
var player_inventory = {
	"medkit20": 3,
	"medkit50": 3,
	"medkit100": 3,
	"ap_pack20": 2,
	"ap_pack50": 2,
	"ap_pack100": 2,
	"revive50": 1,
	"revive100": 1
}

func use_item(item_id: String, target_fighter_data: Dictionary) -> bool:
	if player_inventory.get(item_id, 0) <= 0:
		print("You don't have that item")
		return false
		
	var item = item_database[item_id]
	var pct = item["value"] / 100.0
	
	match item["type"]:
		"HEAL_HP":
			if target_fighter_data["current_hp"] <= 0: 
				return false
			
			var heal_amount = target_fighter_data["max_hp"] * pct
			target_fighter_data["current_hp"] = min(target_fighter_data["current_hp"] + heal_amount, target_fighter_data["max_hp"])
			
		"RESTORE_AP":
			if target_fighter_data["current_hp"] <= 0: 
				return false 
				
			var ap_amount = target_fighter_data["max_ap"] * pct
			target_fighter_data["current_ap"] = min(target_fighter_data["current_ap"] + ap_amount, target_fighter_data["max_ap"])
			
		"REVIVE":
			if target_fighter_data["current_hp"] > 0: 
				return false
				
			target_fighter_data["current_hp"] = target_fighter_data["max_hp"] * pct
			
	player_inventory[item_id] -= 1
	return true
