extends RefCounted

## 疯狂模式的武器羁绊：同一种武器带 2 把以上激活，按数量升级。
## 参考金铲铲的“同羁绊越多越强”，这里每个武器有自己的羁绊名和属性。

## 2/3/4/5/6 把对应的百分比加成。
const TIER_VALUES := [0.06, 0.12, 0.18, 0.24, 0.32]

const DEFS := {
	"can": {"name": "火力压制", "stat": "attack_speed", "label": "攻速"},
	"bottle": {"name": "散射", "stat": "damage", "label": "伤害"},
	"bone": {"name": "重击", "stat": "damage", "label": "伤害"},
	"fork": {"name": "横扫", "stat": "range", "label": "射程"},
	"net": {"name": "奥术", "stat": "range", "label": "射程"},
	"battery": {"name": "连锁", "stat": "attack_speed", "label": "攻速"},
	"tire": {"name": "弹射", "stat": "attack_speed", "label": "攻速"},
	"shell": {"name": "环绕", "stat": "armor", "label": "护甲"},
	"boomerang": {"name": "回旋", "stat": "range", "label": "射程"},
	"frostbow": {"name": "冰霜", "stat": "damage", "label": "伤害"},
	"flame": {"name": "灼烧", "stat": "damage", "label": "伤害"},
	"magnet": {"name": "引力", "stat": "range", "label": "射程"},
	"gauntlet": {"name": "连拳", "stat": "attack_speed", "label": "攻速"},
	"daggers": {"name": "致命", "stat": "crit", "label": "暴击"},
	"poison": {"name": "剧毒", "stat": "damage", "label": "伤害"},
	"sentry": {"name": "炮台", "stat": "attack_speed", "label": "攻速"},
}


## 统计 picks 里同种武器的数量，返回激活的羁绊（已按数量从高到低排序）。
static func active(picks: Array) -> Array:
	var counts: Dictionary = {}
	for kind in picks:
		var k := String(kind)
		if DEFS.has(k):
			counts[k] = int(counts.get(k, 0)) + 1
	var out: Array = []
	for k in counts:
		var c: int = int(counts[k])
		if c < 2:
			continue
		var def: Dictionary = DEFS[k]
		var stat := String(def.get("stat", "damage"))
		var value: float
		if stat == "crit":
			value = 0.03 + 0.03 * float(c - 2)          # 3% .. 15%
		elif stat == "armor":
			value = float(1 + (c - 2))                  # 1 .. 5
		else:
			value = float(TIER_VALUES[mini(c - 2, TIER_VALUES.size() - 1)])
		var text := ""
		if stat == "crit":
			text = "暴击 +%d%%" % int(round(value * 100.0))
		elif stat == "armor":
			text = "护甲 +%d" % int(round(value))
		else:
			text = "%s +%d%%" % [String(def.get("label", "属性")), int(round(value * 100.0))]
		out.append({
			"kind": k,
			"name": String(def.get("name", k)),
			"count": c,
			"tier": c - 1,
			"stat": stat,
			"value": value,
			"text": text,
			"label": "%s %d · %s" % [String(def.get("name", k)), c, text],
		})
	out.sort_custom(func(a, b): return int(a["count"]) > int(b["count"]))
	return out
