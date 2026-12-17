extends Node

var spells = [
	{
		"class": "BARBARIAN",
		"category": "POEM",
		"name": "TAUNT",
		"cost": 1,
		"targets": [],
		"locations": [],
		"description": "ALL ENEMIES TARGET YOU",
		"example": "TAUNT"
	},
	{
		"class": "BARBARIAN",
		"category": "POEM",
		"name": "TREMOR",
		"cost": 2,
		"targets": [],
		"locations": [
			{"name": "BARBARIAN", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "PALADIN", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "RANGER", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "ROGUE", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "WIZARD", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "DANCER", "conditions": ["IN_ALLY_VIEW"]}
		],
		"description": "STUN ENEMIES WHO ALSO DROP THEIR ITEMS",
		"example": "TREMOR NEAR THE WIZARD"
	},
	{
		"class": "BARBARIAN",
		"category": "EPIC",
		"name": "ENRAGE",
		"cost": null,
		"targets": [
			{"name": "BARBARIAN", "conditions": ["ALIVE", "IN_MY_VIEW"]},
			{"name": "PALADIN", "conditions": ["ALIVE", "IN_MY_VIEW"]},
			{"name": "RANGER", "conditions": ["ALIVE", "IN_MY_VIEW"]},
			{"name": "ROGUE", "conditions": ["ALIVE", "IN_MY_VIEW"]},
			{"name": "WIZARD", "conditions": ["ALIVE", "IN_MY_VIEW"]},
			{"name": "DANCER", "conditions": ["ALIVE", "IN_MY_VIEW"]}
		],
		"locations": [],
		"description": "TARGET HERO GOES BERSERK",
		"example": "ENRAGE THE PALADIN"
	},
	{
		"class": "BARBARIAN",
		"category": "REQUIEM",
		"name": "FURY",
		"cost": null,
		"targets": [],
		"locations": [],
		"description": "ALL HEROES GO BERSERK AND GAIN WINDCUT",
		"example": "CAST FURY"
	},
	{
		"class": "BARBARIAN",
		"category": "BLUEPRINT",
		"name": "STRONGHOLD",
		"cost": null,
		"targets": [],
		"locations": [],
		"description": "BUILDS A STRONGHOLD HAVEN",
		"example": "BUILD STRONGHOLD"
	},
	{
		"class": "PALADIN",
		"category": "POEM",
		"name": "HEAL",
		"cost": 1,
		"targets": [
			{"name": "BARBARIAN", "conditions": ["ALIVE", "IN_MY_VIEW"]},
			{"name": "PALADIN", "conditions": ["ALIVE", "IN_MY_VIEW"]},
			{"name": "RANGER", "conditions": ["ALIVE", "IN_MY_VIEW"]},
			{"name": "ROGUE", "conditions": ["ALIVE", "IN_MY_VIEW"]},
			{"name": "WIZARD", "conditions": ["ALIVE", "IN_MY_VIEW"]},
			{"name": "DANCER", "conditions": ["ALIVE", "IN_MY_VIEW"]}
		],
		"locations": [],
		"description": "HEAL TARGET HERO",
		"example": "HEAL THE ROGUE"
	},
	{
		"class": "PALADIN",
		"category": "POEM",
		"name": "SHIELD",
		"cost": 2,
		"targets": [
			{"name": "BARBARIAN", "conditions": ["ALIVE", "IN_MY_VIEW"]},
			{"name": "PALADIN", "conditions": ["ALIVE", "IN_MY_VIEW"]},
			{"name": "RANGER", "conditions": ["ALIVE", "IN_MY_VIEW"]},
			{"name": "ROGUE", "conditions": ["ALIVE", "IN_MY_VIEW"]},
			{"name": "WIZARD", "conditions": ["ALIVE", "IN_MY_VIEW"]},
			{"name": "DANCER", "conditions": ["ALIVE", "IN_MY_VIEW"]}
		],
		"locations": [],
		"description": "SHIELDED TARGET HERO IMMUNE FROM PHYSICAL DAMAGE",
		"example": "SHIELD THE ROGUE"
	},
	{
		"class": "PALADIN",
		"category": "POEM",
		"name": "REVIVE",
		"cost": 2,
		"targets": [
			{"name": "BARBARIAN", "conditions": ["DEAD", "IN_MY_VIEW"]},
			{"name": "PALADIN", "conditions": ["DEAD", "IN_MY_VIEW"]},
			{"name": "RANGER", "conditions": ["DEAD", "IN_MY_VIEW"]},
			{"name": "ROGUE", "conditions": ["DEAD", "IN_MY_VIEW"]},
			{"name": "WIZARD", "conditions": ["DEAD", "IN_MY_VIEW"]},
			{"name": "DANCER", "conditions": ["DEAD", "IN_MY_VIEW"]}
		],
		"locations": [],
		"description": "REVIVE TARGET HERO",
		"example": "REVIVE THE BARBARIAN"
	},
	{
		"class": "PALADIN",
		"category": "EPIC",
		"name": "SALVATION",
		"cost": null,
		"targets": [],
		"locations": [],
		"description": "REVIVES AND FULLY HEALS ALL HEROES",
		"example": "CAST SALVATION"
	},
	{
		"class": "PALADIN",
		"category": "REQUIEM",
		"name": "RAPTURE",
		"cost": null,
		"targets": [],
		"locations": [],
		"description": "REVIVES AND FULLY HEALS ALL HEROES WITH A SHIELD, KILLS ALL ENEMIES",
		"example": "CAST RAPTURE"
	},
	{
		"class": "PALADIN",
		"category": "BLUEPRINT",
		"name": "SANCTUARY",
		"cost": null,
		"targets": [],
		"locations": [],
		"description": "BUILDS A SANCTUARY",
		"example": "BUILD A SANCTUARY"
	},
	{
		"class": "RANGER",
		"category": "POEM",
		"name": "SCOUT",
		"cost": 1,
		"targets": [
			{"name": "CORDIAL", "conditions": []},
			{"name": "ELIXIR", "conditions": []},
			{"name": "POEM", "conditions": []},
			{"name": "EPIC", "conditions": []},
			{"name": "REQUIEM", "conditions": []},
			{"name": "BLUEPRINT", "conditions": []},
			{"name": "KEY", "conditions": []},
			{"name": "DOOR", "conditions": []},
			{"name": "TORCH", "conditions": []},
			{"name": "BARBARIAN", "conditions": []},
			{"name": "PALADIN", "conditions": []},
			{"name": "RANGER", "conditions": []},
			{"name": "ROGUE", "conditions": []},
			{"name": "WIZARD", "conditions": []},
			{"name": "DANCER", "conditions": []}
		],
		"locations": [],
		"description": "REVEAL TARGET LOCATION",
		"example": "SCOUT THE KEY"
	},
	{
		"class": "RANGER",
		"category": "POEM",
		"name": "BULLSEYE",
		"cost": 1,
		"targets": [
			{"name": "GOSOH", "conditions": []},
			{"name": "SKELE", "conditions": []},
			{"name": "BLOFIRE", "conditions": []},
			{"name": "GLOM", "conditions": []}
		],
		"locations": [],
		"description": "SHOOTS ANY ENEMY",
		"example": "BULLSEYE THE CROSSBONES"
	},
	{
		"class": "RANGER",
		"category": "POEM",
		"name": "TRICKSHOT",
		"cost": 1,
		"targets": [],
		"locations": [
			{"name": "BARBARIAN", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "PALADIN", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "RANGER", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "ROGUE", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "WIZARD", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "DANCER", "conditions": ["IN_ALLY_VIEW"]}
		],
		"description": "SHOOTS EVERY DEFENDING ENEMY",
		"example": "TRICKSHOT NEAR THE DANCER"
	},
	{
		"class": "RANGER",
		"category": "EPIC",
		"name": "VOLLEY",
		"cost": null,
		"targets": [],
		"locations": [
			{"name": "BARBARIAN", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "PALADIN", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "RANGER", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "ROGUE", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "WIZARD", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "DANCER", "conditions": ["IN_ALLY_VIEW"]}
		],
		"description": "SHOOTS EVERY ENEMY NEAR A HERO",
		"example": "VOLLEY NEAR THE PALADIN"
	},
	{
		"class": "RANGER",
		"category": "REQUIEM",
		"name": "SAGITTARIUS",
		"cost": null,
		"targets": [],
		"locations": [],
		"description": "SHOOTS EVERY ENEMY AND PERMANENTLY SCOUTS KEY AND DOOR",
		"example": "CAST SAGITTARIUS"
	},
	{
		"class": "RANGER",
		"category": "BLUEPRINT",
		"name": "OUTPOST",
		"cost": null,
		"targets": [],
		"locations": [],
		"description": "BUILDS AN OUTPOST",
		"example": "BUILD OUTPOST"
	},
	{
		"class": "ROGUE",
		"category": "POEM",
		"name": "VANISH",
		"cost": 1,
		"targets": [],
		"locations": [],
		"description": "ENEMIES CAN'T SEE OR TOUCH YOU",
		"example": "VANISH"
	},
	{
		"class": "ROGUE",
		"category": "POEM",
		"name": "STEAL",
		"cost": 2,
		"targets": [
			{"name": "KEY", "conditions": ["ENEMY_HELD", "IN_MY_VIEW"]},
			{"name": "CORDIAL", "conditions": ["ENEMY_HELD", "IN_MY_VIEW"]},
			{"name": "ELIXIR", "conditions": ["ENEMY_HELD", "IN_MY_VIEW"]},
			{"name": "POEM", "conditions": ["ENEMY_HELD", "IN_MY_VIEW"]},
			{"name": "EPIC", "conditions": ["ENEMY_HELD", "IN_MY_VIEW"]},
			{"name": "REQUIEM", "conditions": ["ENEMY_HELD", "IN_MY_VIEW"]},
			{"name": "BLUEPRINT", "conditions": ["ENEMY_HELD", "IN_MY_VIEW"]}
		],
		"locations": [],
		"description": "STEALS TARGET HELD ITEM",
		"example": "STEAL THE KEY"
	},
	{
		"class": "ROGUE",
		"category": "EPIC",
		"name": "ASSASSINATE",
		"cost": null,
		"targets": [
			{"name": "GOSOH", "conditions": ["IN_MY_VIEW"]},
			{"name": "SKELE", "conditions": ["IN_MY_VIEW"]},
			{"name": "BLOFIRE", "conditions": ["IN_MY_VIEW"]},
			{"name": "GLOM", "conditions": ["IN_MY_VIEW"]}
		],
		"locations": [],
		"description": "KILLS TARGET ENEMY",
		"example": "ASSASSINATE THE FOURWAY"
	},
	{
		"class": "ROGUE",
		"category": "REQUIEM",
		"name": "HEIST",
		"cost": null,
		"targets": [],
		"locations": [
			{"name": "CORDIAL", "conditions": []},
			{"name": "ELIXIR", "conditions": []},
			{"name": "POEM", "conditions": []},
			{"name": "EPIC", "conditions": []},
			{"name": "REQUIEM", "conditions": []},
			{"name": "BLUEPRINT", "conditions": []},
			{"name": "KEY", "conditions": []},
			{"name": "DOOR", "conditions": []},
			{"name": "TORCH", "conditions": []},
			{"name": "BARBARIAN", "conditions": []},
			{"name": "PALADIN", "conditions": []},
			{"name": "RANGER", "conditions": []},
			{"name": "ROGUE", "conditions": []},
			{"name": "WIZARD", "conditions": []},
			{"name": "DANCER", "conditions": []},
			{"name": "WEST", "conditions": []},
			{"name": "EAST", "conditions": []},
			{"name": "NORTH", "conditions": []},
			{"name": "SOUTH", "conditions": []}
		],
		"description": "MOVES ALL LOOSE AND ENEMY-HELD ITEMS TO LOCATION",
		"example": "HEIST TO THE OASIS"
	},
	{
		"class": "ROGUE",
		"category": "BLUEPRINT",
		"name": "HIDEOUT",
		"cost": null,
		"targets": [],
		"locations": [],
		"description": "BUILDS A HIDEOUT",
		"example": "BUILD A HIDEOUT"
	},
	{
		"class": "WIZARD",
		"category": "POEM",
		"name": "BLINK",
		"cost": 1,
		"targets": [
			{"name": "BARBARIAN", "conditions": ["IN_MY_VIEW"]},
			{"name": "PALADIN", "conditions": ["IN_MY_VIEW"]},
			{"name": "RANGER", "conditions": ["IN_MY_VIEW"]},
			{"name": "ROGUE", "conditions": ["IN_MY_VIEW"]},
			{"name": "WIZARD", "conditions": ["IN_MY_VIEW"]},
			{"name": "DANCER", "conditions": ["IN_MY_VIEW"]}
		],
		"locations": [
			{"name": "CORDIAL", "conditions": ["IN_MY_VIEW"]},
			{"name": "ELIXIR", "conditions": ["IN_MY_VIEW"]},
			{"name": "POEM", "conditions": ["IN_MY_VIEW"]},
			{"name": "EPIC", "conditions": ["IN_MY_VIEW"]},
			{"name": "REQUIEM", "conditions": ["IN_MY_VIEW"]},
			{"name": "BLUEPRINT", "conditions": ["IN_MY_VIEW"]},
			{"name": "KEY", "conditions": ["IN_MY_VIEW"]},
			{"name": "DOOR", "conditions": ["IN_MY_VIEW"]},
			{"name": "TORCH", "conditions": ["IN_MY_VIEW"]},
			{"name": "BARBARIAN", "conditions": ["IN_MY_VIEW"]},
			{"name": "PALADIN", "conditions": ["IN_MY_VIEW"]},
			{"name": "RANGER", "conditions": ["IN_MY_VIEW"]},
			{"name": "ROGUE", "conditions": ["IN_MY_VIEW"]},
			{"name": "WIZARD", "conditions": ["IN_MY_VIEW"]},
			{"name": "DANCER", "conditions": ["IN_MY_VIEW"]},
			{"name": "WEST", "conditions": []},
			{"name": "EAST", "conditions": []},
			{"name": "NORTH", "conditions": []},
			{"name": "SOUTH", "conditions": []}
		],
		"description": "TELEPORT TARGET HERO TO LOCATION",
		"example": "BLINK PALADIN TO THE TORCH"
	},
	{
		"class": "WIZARD",
		"category": "POEM",
		"name": "FREEZE",
		"cost": 2,
		"targets": [],
		"locations": [
			{"name": "BARBARIAN", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "PALADIN", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "RANGER", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "ROGUE", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "WIZARD", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "DANCER", "conditions": ["IN_ALLY_VIEW"]}
		],
		"description": "FREEZES ENEMIES IN A HERO'S VIEW",
		"example": "FREEZE NEAR THE ROGUE"
	},
	{
		"class": "WIZARD",
		"category": "POEM",
		"name": "LANTERN",
		"cost": 3,
		"targets": [],
		"locations": [],
		"description": "LIGHTS A LANTERN OF PROTECTION MORE POWERFUL THAN TORCHES",
		"example": "CAST LANTERN"
	},
	{
		"class": "WIZARD",
		"category": "EPIC",
		"name": "ZOOM",
		"cost": null,
		"targets": [
			{"name": "BARBARIAN", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "PALADIN", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "RANGER", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "ROGUE", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "WIZARD", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "DANCER", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "HEROES", "conditions": ["IN_ALLY_VIEW"]}
		],
		"locations": [
			{"name": "CORDIAL", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "ELIXIR", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "POEM", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "EPIC", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "REQUIEM", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "BLUEPRINT", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "KEY", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "DOOR", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "TORCH", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "BARBARIAN", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "PALADIN", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "RANGER", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "ROGUE", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "WIZARD", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "DANCER", "conditions": ["IN_ALLY_VIEW"]}
		],
		"description": "TELEPORT TARGET HERO OR ALL HEROES TO LOCATION",
		"example": "ZOOM EVERYONE TO THE DOOR"
	},
	{
		"class": "WIZARD",
		"category": "REQUIEM",
		"name": "REBIRTH",
		"cost": null,
		"targets": [],
		"locations": [],
		"description": "ALL HEROES GET A LANTERN, NEXT RESPAWN YOU ARE THE WHITE WIZARD",
		"example": "CAST REBIRTH"
	},
	{
		"class": "WIZARD",
		"category": "BLUEPRINT",
		"name": "OBSERVATORY",
		"cost": null,
		"targets": [],
		"locations": [],
		"description": "BUILDS AN OBSERVATORY",
		"example": "BUILD OBSERVATORY"
	},
	{
		"class": "DANCER",
		"category": "POEM",
		"name": "POISE",
		"cost": 1,
		"targets": [
			{"name": "BARBARIAN", "conditions": ["ALIVE", "IN_MY_VIEW"]},
			{"name": "PALADIN", "conditions": ["ALIVE", "IN_MY_VIEW"]},
			{"name": "RANGER", "conditions": ["ALIVE", "IN_MY_VIEW"]},
			{"name": "ROGUE", "conditions": ["ALIVE", "IN_MY_VIEW"]},
			{"name": "WIZARD", "conditions": ["ALIVE", "IN_MY_VIEW"]},
			{"name": "DANCER", "conditions": ["ALIVE", "IN_MY_VIEW"]}
		],
		"locations": [],
		"description": "TARGET HERO IMMUNE FROM HAUNT AND GLAZE",
		"example": "CAST POISE ON THE BARBARIAN"
	},
	{
		"class": "DANCER",
		"category": "POEM",
		"name": "DELIRIUM",
		"cost": 2,
		"targets": [],
		"locations": [
			{"name": "BARBARIAN", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "PALADIN", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "RANGER", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "ROGUE", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "WIZARD", "conditions": ["IN_ALLY_VIEW"]},
			{"name": "DANCER", "conditions": ["IN_ALLY_VIEW"]}
		],
		"description": "ENEMIES STOP TARGETTING, START FRIENDLY FIRE",
		"example": "CAST DELIRIUM NEAR THE WIZARD"
	},
	{
		"class": "DANCER",
		"category": "POEM",
		"name": "MUSE",
		"cost": 3,
		"targets": [],
		"locations": [],
		"description": "RESTORES ALL OTHER HEROES' MANA",
		"example": "CAST MUSE"
	},
	{
		"class": "DANCER",
		"category": "EPIC",
		"name": "AMPLIFY",
		"cost": null,
		"targets": [
			{"name": "HEALTH", "conditions": []},
			{"name": "MANA", "conditions": []}
		],
		"locations": [
			{"name": "BARBARIAN", "conditions": ["IN_MY_VIEW"]},
			{"name": "PALADIN", "conditions": ["IN_MY_VIEW"]},
			{"name": "RANGER", "conditions": ["IN_MY_VIEW"]},
			{"name": "ROGUE", "conditions": ["IN_MY_VIEW"]},
			{"name": "WIZARD", "conditions": ["IN_MY_VIEW"]},
			{"name": "DANCER", "conditions": ["IN_MY_VIEW"]}
		],
		"description": "DOUBLES A HERO'S HEALTH OR MANA",
		"example": "AMPLIFY THE BARBARIAN'S HEALTH"
	},
	{
		"class": "DANCER",
		"category": "REQUIEM",
		"name": "EUPHORIA",
		"cost": null,
		"targets": [],
		"locations": [],
		"description": "RESTORES ALL HEALTH AND MANA AND GRANTS HEALTH REGEN",
		"example": "CAST EUPHORIA"
	},
	{
		"class": "DANCER",
		"category": "BLUEPRINT",
		"name": "OASIS",
		"cost": null,
		"targets": [],
		"locations": [],
		"description": "BUILDS AN OASIS",
		"example": "BUILD OASIS"
	}
]
