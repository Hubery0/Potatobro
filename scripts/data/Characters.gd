extends RefCounted

## 可玩角色表（参考《土豆兄弟》的角色取舍：有舍有得）。
##
## Menu.gd 用它画「角色选择」界面，Main.gd 用它开局：
## hp / materials 是初始生命和废料，weapon + tier 是开局武器，
## mods 直接走 Player.apply_stat()，price_mult 乘在商店价格上。
##
## mods 可用 key：max_hp / damage / attack_speed / move_speed / range /
## crit / armor / dodge / luck / harvesting / regen / pickup
##
## passive：
##   ""                  无
##   "materials_damage"  每收集 25 废料 +1% 伤害（节俭者）
##   "engineer"          炮台持续 +30%，最多同时 3 台（工程师）
##
## features 只用于界面上那几行说明，tone = good / bad / neutral。

const ALL: Array = [
	{
		"name": "土豆兄弟",
		"tag": "均衡",
		"desc": "什么都会一点的普通土豆，适合第一次下矿。",
		"tex": "res://assets/game/sprites/Players/Player_1.png",
		"hp": 120,
		"materials": 20,
		"weapon": "can",
		"tier": 2,
		"mods": {"harvesting": 5.0, "damage": 0.05},
		"price_mult": 1.0,
		"passive": "",
		"features": [
			{"tone": "good", "text": "+5 收获"},
			{"tone": "good", "text": "+5% 伤害"},
			{"tone": "neutral", "text": "120 生命 · 20 废料"},
			{"tone": "neutral", "text": "开局 T2 武器"},
		],
	},
	{
		"name": "节俭者",
		"tag": "积累",
		"desc": "省下的每一块废料，最后都会变成伤害。",
		"tex": "res://assets/game/sprites/Players/Player_3}.png",
		"hp": 110,
		"materials": 25,
		"weapon": "can",
		"tier": 1,
		"mods": {"harvesting": 15.0, "attack_speed": -0.05},
		"price_mult": 1.3,
		"passive": "materials_damage",
		"features": [
			{"tone": "good", "text": "+15 收获"},
			{"tone": "good", "text": "每 25 废料 +1% 伤害"},
			{"tone": "bad", "text": "+30% 道具价格"},
			{"tone": "bad", "text": "-5% 攻速 · 110 生命"},
		],
	},
	{
		"name": "独眼海盗",
		"tag": "暴力",
		"desc": "用更少的血，换更狠的枪。",
		"tex": "res://assets/game/sprites/Players/Player_2.png",
		"hp": 100,
		"materials": 15,
		"weapon": "bottle",
		"tier": 2,
		"mods": {"damage": 0.2, "crit": 0.1, "range": -0.1, "dodge": -0.05},
		"price_mult": 1.0,
		"passive": "",
		"features": [
			{"tone": "good", "text": "+20% 伤害"},
			{"tone": "good", "text": "+10% 暴击"},
			{"tone": "bad", "text": "-10% 射程"},
			{"tone": "bad", "text": "-5% 闪避 · 100 生命"},
		],
	},
	{
		"name": "兔子",
		"tag": "敏捷",
		"desc": "跑得快、躲得开，就是打不疼。",
		"tex": "res://assets/game/sprites/Players/Player_4.png",
		"hp": 100,
		"materials": 20,
		"weapon": "tire",
		"tier": 2,
		"mods": {"move_speed": 0.12, "dodge": 0.1, "pickup": 20.0, "damage": -0.08},
		"price_mult": 1.0,
		"passive": "",
		"features": [
			{"tone": "good", "text": "+12% 移速"},
			{"tone": "good", "text": "+10% 闪避"},
			{"tone": "good", "text": "+20 拾取范围"},
			{"tone": "bad", "text": "-8% 伤害 · 100 生命"},
		],
	},
	{
		"name": "骑士",
		"tag": "坦克",
		"desc": "硬得像块石头，慢得也像块石头。",
		"tex": "res://assets/game/sprites/Players/Player_5.png",
		"hp": 160,
		"materials": 15,
		"weapon": "shell",
		"tier": 2,
		"mods": {"armor": 4.0, "move_speed": -0.12, "attack_speed": -0.08},
		"price_mult": 1.0,
		"passive": "",
		"features": [
			{"tone": "good", "text": "160 生命"},
			{"tone": "good", "text": "+4 护甲"},
			{"tone": "bad", "text": "-12% 移速"},
			{"tone": "bad", "text": "-8% 攻速"},
		],
	},
	{
		"name": "工程师",
		"tag": "工程",
		"desc": "自己造炮台，让子弹替自己干活。",
		"tex": "res://assets/game/sprites/Players/Player_6.png",
		"hp": 110,
		"materials": 25,
		"weapon": "sentry",
		"tier": 2,
		"mods": {"armor": 1.0, "damage": -0.05},
		"price_mult": 1.0,
		"passive": "engineer",
		"features": [
			{"tone": "good", "text": "炮台持续 +30%"},
			{"tone": "good", "text": "最多 3 台炮台"},
			{"tone": "good", "text": "+1 护甲"},
			{"tone": "bad", "text": "-5% 伤害 · 110 生命"},
		],
	},
]


static func count() -> int:
	return ALL.size()


static func get_def(index: int) -> Dictionary:
	return ALL[clampi(index, 0, ALL.size() - 1)]


static func default_index() -> int:
	return 0
