# BLOOD RUSH — central configuration and static game data.
class_name BRConfig
extends RefCounted

const GAME_TITLE := "BLOOD RUSH"
const MAX_ROUND_TIME := 99.0
const ARENA_RADIUS := 7.5
const SPECIAL_MAX := 100.0
const STAMINA_MAX := 100.0

# Fighter catalog: id, display name, model path, stats (0..1), style, weapon.
const FIGHTERS := {
	"warrior": {
		"name": "IRON WARRIOR",
		"model": "res://assets/fighters/warrior.fbx",
		"health": 110.0, "power": 1.15, "speed": 0.85, "reach": 1.05,
		"style": "balanced", "weapon": "longsword",
		"rim": Color(1.0, 0.85, 0.6),
		"blurb": "قوة صارمة وسيف طويل",
	},
	"rogue": {
		"name": "SHADOW ROGUE",
		"model": "res://assets/fighters/rogue.fbx",
		"health": 90.0, "power": 0.95, "speed": 1.25, "reach": 1.0,
		"style": "rushdown", "weapon": "knife",
		"rim": Color(0.55, 0.75, 1.0),
		"blurb": "سرعة قاتلة وخداع",
	},
	"survival": {
		"name": "WASTELAND KING",
		"model": "res://assets/fighters/survival.fbx",
		"health": 125.0, "power": 1.2, "speed": 0.75, "reach": 1.1,
		"style": "grappler", "weapon": "axe",
		"rim": Color(1.0, 0.62, 0.35),
		"blurb": "تحمّل هائل وضربات ساحقة",
	},
	"assassin": {
		"name": "NIGHT BLADE",
		"model": "res://assets/fighters/assassin.fbx",
		"health": 85.0, "power": 1.05, "speed": 1.3, "reach": 1.0,
		"style": "counter", "weapon": "knife",
		"rim": Color(0.75, 0.5, 1.0),
		"blurb": "مراوغة وضربات مضادة",
	},
	"skeleton": {
		"name": "BONE REAPER",
		"model": "res://assets/fighters/skeleton_warrior.glb",
		"health": 100.0, "power": 1.1, "speed": 1.0, "reach": 1.0,
		"style": "balanced", "weapon": "",
		"animated": true,
		"rim": Color(0.45, 1.0, 0.75),
		"blurb": "حركات قتالية أصلية — عظام لا ترحم",
	},
	"aki": {
		"name": "AKI THE STUDENT",
		"model": "res://assets/fighters/aki/Aki.fbx",
		"health": 95.0, "power": 1.0, "speed": 1.2, "reach": 1.0,
		"style": "counter", "weapon": "",
		"rim": Color(1.0, 0.55, 0.75),
		"blurb": "مقاتلة مُكسوّة بخاماتها الكاملة",
	},
}

const ENEMIES := {
	"grunt": {
		"name": "BONE GRUNT",
		"model": "res://assets/fighters/skeleton_warrior.glb",
		"health": 70.0, "power": 0.85, "speed": 0.95,
		"style": "balanced", "animated": true, "tint": Color(0.75, 0.72, 0.66),
	},
	"berserker": {
		"name": "BONE BERSERKER",
		"model": "res://assets/fighters/skeleton_warrior.glb",
		"health": 95.0, "power": 1.2, "speed": 1.15,
		"style": "rushdown", "animated": true, "tint": Color(0.9, 0.5, 0.4), "scale": 1.12,
	},
	"guard": {
		"name": "BONE GUARD",
		"model": "res://assets/fighters/skeleton_warrior.glb",
		"health": 130.0, "power": 1.0, "speed": 0.8,
		"style": "defensive", "animated": true, "tint": Color(0.55, 0.62, 0.8), "scale": 1.15,
	},
	"boss": {
		"name": "THE WARDEN",
		"model": "res://assets/fighters/skeleton_warrior.glb",
		"health": 220.0, "power": 1.45, "speed": 1.05,
		"style": "boss", "animated": true, "tint": Color(0.25, 0.08, 0.1),
		"scale": 1.45, "boss": true,
	},
}

# Arena themes: lighting/fog/sky + hero props + scatter mix.
const ARENAS := {
	"temple": {
		"name": "ANCIENT TEMPLE",
		"ground": Color(0.32, 0.28, 0.22),
		"sky_top": Color(0.35, 0.3, 0.5), "sky_horizon": Color(0.75, 0.55, 0.35),
		"fog": Color(0.35, 0.28, 0.25), "fog_density": 0.012,
		"light": Color(1.0, 0.9, 0.75), "light_energy": 1.25,
		"props": ["graves", "broken_wood", "jaw", "grass", "flowers", "rock_small"],
		"scatter": ["grass", "rock_small", "bush", "flowers", "rock_medium"],
	},
	"battlefield": {
		"name": "RUINED BATTLEFIELD",
		"ground": Color(0.25, 0.22, 0.18),
		"sky_top": Color(0.2, 0.16, 0.18), "sky_horizon": Color(0.6, 0.32, 0.2),
		"fog": Color(0.28, 0.2, 0.16), "fog_density": 0.02,
		"light": Color(1.0, 0.75, 0.55), "light_energy": 1.05,
		"props": ["broken_wood", "legbone", "jaw", "bone", "rock_medium", "mushroom"],
		"scatter": ["rock_small", "broken_wood", "bone", "mushroom", "rock_medium"],
	},
	"underground": {
		"name": "DARK UNDERGROUND",
		"ground": Color(0.12, 0.12, 0.15),
		"sky_top": Color(0.02, 0.02, 0.05), "sky_horizon": Color(0.08, 0.08, 0.14),
		"fog": Color(0.05, 0.05, 0.1), "fog_density": 0.05,
		"light": Color(0.6, 0.7, 1.0), "light_energy": 0.7,
		"props": ["graves", "skull", "bone", "mushroom", "rock_small", "jaw"],
		"scatter": ["rock_small", "mushroom", "bone", "rock_medium", "graves"],
	},
	"facility": {
		"name": "FUTURE ARENA",
		"ground": Color(0.15, 0.18, 0.22),
		"sky_top": Color(0.05, 0.1, 0.2), "sky_horizon": Color(0.1, 0.45, 0.6),
		"fog": Color(0.08, 0.16, 0.22), "fog_density": 0.015,
		"light": Color(0.7, 0.9, 1.0), "light_energy": 1.2,
		"props": ["treasure", "crates", "rock_medium", "broken_wood", "rock_small"],
		"scatter": ["rock_small", "rock_medium", "grass", "crates"],
	},
	"boss_arena": {
		"name": "HELL THRONE",
		"ground": Color(0.2, 0.07, 0.06),
		"sky_top": Color(0.12, 0.02, 0.02), "sky_horizon": Color(0.75, 0.2, 0.05),
		"fog": Color(0.25, 0.05, 0.03), "fog_density": 0.035,
		"light": Color(1.0, 0.5, 0.3), "light_energy": 1.35,
		"props": ["lava_cliff_a", "lava_cliff_b", "skull", "lava_plant_a",
			"lava_plant_b", "legbone"],
		"scatter": ["lava_plant_a", "lava_plant_b", "lava_puddle", "rock_small",
			"bone"],
	},
}

const QUALITY := {
	"ultra": {"shadows": true, "shadow_size": 4096, "msaa": 3, "particles": 1.25,
		"glow": true, "render_scale": 1.0, "ssao": true, "volumetric": true,
		"grain": 0.035, "vignette": 0.38},
	"high": {"shadows": true, "shadow_size": 2048, "msaa": 2, "particles": 1.0,
		"glow": true, "render_scale": 1.0, "ssao": true, "volumetric": false,
		"grain": 0.045, "vignette": 0.42},
	"medium": {"shadows": true, "shadow_size": 1024, "msaa": 1, "particles": 0.7,
		"glow": true, "render_scale": 0.85, "ssao": false, "volumetric": false,
		"grain": 0.03, "vignette": 0.34},
	"low": {"shadows": false, "shadow_size": 512, "msaa": 0, "particles": 0.4,
		"glow": false, "render_scale": 0.7, "ssao": false, "volumetric": false,
		"grain": 0.0, "vignette": 0.22},
}

const MODES := {
	"arcade": "القصة — ثلاث جولات تصاعدية ثم الزعيم",
	"survival": "البقاء — موجات لا نهائية",
	"boss": "تحدي الزعيم — مواجهة مباشرة",
	"training": "التدريب — قوة لا نهائية",
}
