extends Node

var spells = [
	{
		"class": "BARBARIAN",
		"category": "POEM",
		"name": "TAUNT",
		"cost": 1,
		"target_types": [],
		"location_types": [],
		"view": "SELF",
		"description": "ALL ENEMIES TARGET YOU",
		"example": "TAUNT"
	},
	{
		"class": "PALADIN",
		"category": "POEM",
		"name": "HEAL",
		"cost": 1,
		"target_types": ["HERO"],
		"location_types": [],
		"view": "SELF",
		"description": "HEAL TARGET HERO",
		"example": "HEAL THE ROGUE"
	},
	{
		"class": "RANGER",
		"category": "POEM",
		"name": "SCOUT",
		"cost": 1,
		"target_types": ["KEY", "DOOR", "CORDIAL", "ELIXIR", "HERO"],
		"location_types": [],
		"view": "SELF",
		"description": "REVEAL TARGET LOCATION",
		"example": "SCOUT THE KEY"
	},
	{
		"class": "ROGUE",
		"category": "POEM",
		"name": "VANISH",
		"cost": 1,
		"target_types": [],
		"location_types": [],
		"view": "SELF",
		"description": "ENEMIES CAN'T SEE OR TOUCH YOU",
		"example": "VANISH"
	},
	{
		"class": "WIZARD",
		"category": "POEM",
		"name": "BLINK",
		"cost": 1,
		"target_types": ["HERO"],
		"location_types": ["KEY", "DOOR", "TORCH", "HERO", "CARDINAL"],
		"view": "SELF",
		"description": "TELEPORT TARGET HERO TO LOCATION",
		"example": "BLINK PALADIN TO THE TORCH"
	},
	{
		"class": "DANCER",
		"category": "POEM",
		"name": "POISE",
		"cost": 1,
		"target_types": ["HERO"],
		"location_types": [],
		"view": "SELF",
		"description": "TARGET HERO IMMUNE FROM HAUNT AND GLAZE",
		"example": "CAST POISE ON THE BARBARIAN"
	}
]
