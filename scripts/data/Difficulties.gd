extends RefCounted

## 5 档难度：数值乘在 Main 的刷怪 / 掉落 / Boss 上。
##
## enemy_hp / enemy_speed / enemy_dmg：敌人血量、移速、伤害倍率（1.0 = 普通）
## spawn_rate：出怪间隔倍率（<1 表示出怪更快）
## reward：每只怪掉废料倍率（难度越高收益越高）
## boss_hp：Boss 血量倍率
##
## 难度 2「普通」是之前版本的原始数值。

const ALL: Array = [
	{
		"level": 1,
		"name": "简单",
		"tag": "轻松",
		"desc": "敌人更脆、打人更轻、出怪更慢，先熟悉操作。",
		"summary": "敌人生命 -15% · 伤害 -15% · 出怪更慢",
		"enemy_hp": 0.85,
		"enemy_speed": 0.95,
		"enemy_dmg": 0.85,
		"spawn_rate": 1.15,
		"reward": 1.0,
		"boss_hp": 0.85,
	},
	{
		"level": 2,
		"name": "普通",
		"tag": "标准",
		"desc": "标准数值，和之前的版本一致。",
		"summary": "标准数值 · 正常节奏",
		"enemy_hp": 1.0,
		"enemy_speed": 1.0,
		"enemy_dmg": 1.0,
		"spawn_rate": 1.0,
		"reward": 1.0,
		"boss_hp": 1.0,
	},
	{
		"level": 3,
		"name": "困难",
		"tag": "进阶",
		"desc": "敌人更硬更疼、出怪更快，废料收益也更高。",
		"summary": "生命 +25% · 伤害 +15% · 出怪更快 · 收益 +15%",
		"enemy_hp": 1.25,
		"enemy_speed": 1.05,
		"enemy_dmg": 1.15,
		"spawn_rate": 0.92,
		"reward": 1.15,
		"boss_hp": 1.15,
	},
	{
		"level": 4,
		"name": "噩梦",
		"tag": "硬核",
		"desc": "血厚伤害高，需要更稳的走位和构筑。",
		"summary": "生命 +55% · 伤害 +30% · 出怪更快 · 收益 +30%",
		"enemy_hp": 1.55,
		"enemy_speed": 1.1,
		"enemy_dmg": 1.3,
		"spawn_rate": 0.85,
		"reward": 1.3,
		"boss_hp": 1.3,
	},
	{
		"level": 5,
		"name": "地狱",
		"tag": "极限",
		"desc": "最硬、最痛、出怪最快，能通关就是本事。",
		"summary": "生命 +90% · 伤害 +50% · 出怪最快 · 收益 +50%",
		"enemy_hp": 1.9,
		"enemy_speed": 1.15,
		"enemy_dmg": 1.5,
		"spawn_rate": 0.78,
		"reward": 1.5,
		"boss_hp": 1.5,
	},
]


static func count() -> int:
	return ALL.size()


static func get_def(index: int) -> Dictionary:
	return ALL[clampi(index, 0, ALL.size() - 1)]


## 默认「普通」：保持旧版本数值。
static func default_index() -> int:
	return 1
