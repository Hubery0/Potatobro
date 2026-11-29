![Potatobro · 马铃薯哥们](docs/logo.png)

# Potatobro · 马铃薯哥们

俯视角自动射击肉鸽原型（Godot 4.7），复刻《土豆兄弟》：20 波怪、波间商店、升级三选一、6 格武器、同名武器合成，最后一波打 Boss。

![主菜单](docs/menu.png)
![角色选择](docs/menu_character.png)
![战斗](docs/prototype.png)
![商店](docs/shop.png)
![升级](docs/levelup.png)

## 主菜单

游戏启动先进入主菜单（`scenes/Menu.tscn`）：

- 顶部大标题「马铃薯哥们」，中间是丢满怪物剪影的洞窟和拿双枪的土豆，底部一排按钮：
  **开始游戏 / 设置 / 进度 / 退出**，右下角显示版本号。
- 全部画面是代码实时绘制的（`scripts/ui/Menu.gd`），不依赖任何 UI 贴图；背景怪物、雾、
  岩壁、标题歪扭和角色呼吸都是逐帧动画，换素材只要换 `assets/game/sprites/` 里的图。
- **开始游戏**：淡出后进入 `scenes/Main.tscn` 开新一局。
- **设置**：音乐/音效音量（拖动实时生效）和全屏开关，改完自动保存；`F11` 也能切全屏。
- **进度**：最高波次、通关次数、游玩/击杀/废料累计，数据存在 `user://profile.cfg`；
  「重置进度」需要点两次确认。
- **退出**：淡出后关闭游戏。
- 键盘同样可玩：`← →` 选择、`Enter` 确认、`Esc` 返回上一层。
- 主菜单背景想换成图片：把一张干净的 PNG（不要带按钮/文字）放到
  `assets/game/sprites/MenuBG.png`，菜单会自动铺满并压暗；没有这张图就用程序化洞窟背景。
- 想换标题文字：改 `scripts/ui/Menu.gd` 顶部的 `TITLE_MAIN` / `TITLE_ACCENT`
  （中文用系统粗体，换成英文会自动用 Bake Soda 字体）。

一局结束（被冲走或通关）后，结算界面有「返回主菜单」按钮，也可以按 `Esc` 回去，
按 `R` 直接重开。

## 角色选择

点「开始游戏」先进入`角色选择`（`Menu.gd` 里的 `character` 模式，数值在
`scripts/data/Characters.gd`）：左边是角色详情和取舍，右边是**难度 1–5**、纪录和下一步，底部一排头像。

| 角色 | 定位 | 长处 | 短板 | 初始 |
| --- | --- | --- | --- | --- |
| 土豆兄弟 | 均衡 | +5 收获、+5% 伤害 | 无明显短板 | 120 血 · 20 废料 · T2 |
| 节俭者 | 积累 | +15 收获、每 25 废料 +1% 伤害 | 道具贵 30%、-5% 攻速 | 110 血 · 25 废料 · T1 |
| 独眼海盗 | 暴力 | +20% 伤害、+10% 暴击 | -10% 射程、-5% 闪避 | 100 血 · 15 废料 · T2 |
| 兔子 | 敏捷 | +12% 移速、+10% 闪避、+20 拾取 | -8% 伤害 | 100 血 · 20 废料 · T2 |
| 骑士 | 坦克 | 160 血、+4 护甲 | -12% 移速、-8% 攻速 | 160 血 · 15 废料 · T2 |

`← →` 选角色、`1–5` 选难度、`Enter` 下一步。角色和难度都会记进存档。
「运行选项」（碰撞区域/无尽/禁用物品/合作）暂未实现。

## 武器选择

选完角色和难度后进入武器选择页：8 件武器（手枪/霰弹枪/战斧/长剑/法杖/激光枪/电锯/钉锤）
任选一件作为**开局武器**，卡片上会显示类型、基础伤害、攻击间隔和特性；Tier 由角色决定
（节俭者 T1，其余角色 T2）。

`← →` 或 `1–8` 选武器，`Enter` / 「开始游戏」进入游戏，`Esc` 回角色页；选择同样存进存档，
下次打开会默认选中上次的武器。

近战武器（战斧/长剑/法杖/电锯/钉锤）的攻击距离都调大了：长剑改成**巨剑横扫**——把武器贴图放大后
绕玩家扫过前方一整片扇形，范围内的怪都会吃到伤害（只保留一把清楚的剑，不再有扇形填充和多重虚影）；
法杖/钉锤的范围、战斧的飞行距离、电锯的体积也一起加了。

长剑每升一级，刀会变长、扇形变宽、伤害更高，剑本身也跟着变大：

| 长剑 | 攻击距离 | 扇形角度 | 伤害倍率 | 剑的大小 |
| --- | --- | --- | --- | --- |
| T1 | 150 | 110° | ×1.0 | 1.00 |
| T2 | 165 | 120° | ×1.4 | 1.08 |
| T3 | 185 | 135° | ×1.85 | 1.18 |
| T4 | 210 | 150° | ×2.4 | 1.30 |

![长剑横扫](docs/sword.png)

![武器选择](docs/menu_weapon.png)

## 难度（1–5）

开局前在角色选择页右侧选难度，难度 **2「普通」就是之前的原始数值**，往上每档敌人更硬更痛、出怪更快，
但废料收益也更高（收益既是货币也是经验，所以升级更快）。HUD 顶部会显示当前难度。

| 难度 | 敌人生命 | 敌人伤害 | 出怪间隔 | 废料收益 | Boss 血量 |
| --- | --- | --- | --- | --- | --- |
| 1 简单 | ×0.85 | ×0.85 | ×1.15（更慢） | ×1.0 | ×0.85 |
| 2 普通 | ×1.0 | ×1.0 | ×1.0 | ×1.0 | ×1.0 |
| 3 困难 | ×1.25 | ×1.15 | ×0.92 | ×1.15 | ×1.15 |
| 4 噩梦 | ×1.55 | ×1.3 | ×0.85 | ×1.3 | ×1.3 |
| 5 地狱 | ×1.9 | ×1.5 | ×0.78 | ×1.5 | ×1.5 |

数值在 `scripts/data/Difficulties.gd`，改表就能调难度；远程光球的伤害也会跟着敌人伤害倍率走。

## 地图与装饰物

每局开局随机抽一张荒地地图（`Maps/Arena_1.png` / `Arena_2.png`，两张都裁成 1600×900
铺满整个场地），并尽量和上一局换一张；旧版绿色 `Map.png` 已经不再引用。

地上会撒 **8–12 件**装饰物（碎石/石块/枯骨，`Decor/` 下），随机位置、随机大小和朝向，
开局固定一整局；纯装饰，不挡路、不加碰撞。石块/碎石都调小了，不会抢主体和敌人的视觉焦点。

![地图 1](docs/map_1.png)
![地图 2](docs/map_2.png)

想固定看某张图：`--map 1` / `--map 2`；想改数量或概率，看 `scripts/Main.gd` 顶部的
`MAP_PATHS`、`DECOR_PATHS`、`DECOR_WEIGHTS`、`DECOR_MIN/MAX`。

## 角色动画

主角、5 种小怪都改成《土豆兄弟》式「跳步」移动：

- 移动时按速度频率上下弹跳，起跳拉长、落地压扁；
- 影子随跳跃高度缩小、变淡；
- 身体轻微左右摆动，手持武器跟着上下起伏；
- 停下时只保留呼吸缩放，Boss 待机也有缓慢呼吸。

![走路循环](docs/walk.gif)

## 玩法循环

1. **波次**：每波 20–45 秒，击杀小怪掉「废料」，废料既是货币也是经验。
2. **升级**：经验满后暂停，从 3 个属性里选 1 个。
3. **商店**：每波结束自动收集场上废料，进入商店；4 个商品可购买、可刷新，点「下一波」继续。
4. **武器**：最多 6 格；买到同名且同 Tier 的武器会合成更高 Tier（T1–T4）。
5. **最终波**：第 20 波 Boss「废料王」，三阶段，击杀即通关。

## 伤害数字

命中敌人时头顶飘字：

- **普通伤害**：白色数字（24px）
- **暴击伤害**：红色、字号更大（34px），开头有一个放大弹跳
- **拾取金币/废料**：黄色 `+N`

同一位置连续命中会向上叠（最多 3 层），0.85 秒内上飘渐隐；Boss 的伤害数字会在身体周围随机散开，
不会堆成一条竖线。暴击在 `Weapon.roll_hit()` 里判定，飘字实现在
`scripts/ui/DamagePopup.gd`（挂 `Main.tscn`，加入 `damage_popup` 组，敌人/拾取物通过组调用）。

![伤害数字](docs/damage.png)

## 难度与数值（参考 Brotato 危险 0）

- 开局 20 废料 + 固定 **T2 手枪**，前期就能稳定清怪。
- 玩家初始 **120 生命**；敌人血量、接触伤害、移速、刷怪频率整体下调。
- 每只怪掉 2 个废料（8 波后 3 个，14 波后 4 个）；商店价格降低、刷新 2 废料起、热汤回复 40。
- 升级所需经验 `10 + 等级×7`，升级三选一的数值提高（伤害/攻速 +10%、生命 +15 等）。
- 武器基础伤害整体上调，Tier 加成改为 1.0 / 1.4 / 1.85 / 2.4，攻击间隔随 Tier 缩短。
- Boss 血量 **4500**，三阶段招式数值暂不变，靠玩家成长抵消。

想调更简单/更难，直接改 `scripts/Main.gd` 顶部的 `BOSS_HP` 和 `_spawn_enemy()`、`_make_weapon_offer()` 里的数值即可。

## 素材映射

| 素材 | 用在哪 |
| --- | --- |
| `Players/Player_1..5.png` | 5 个可选角色：土豆兄弟/独眼海盗/节俭者/兔子/骑士 |
| `Enemies/Enemy_1..9.png` | 9 种小怪：杂兵、骷髅、角鬼、喇叭、重装、史莱姆、独眼触手、眼魔、角魔 |
| `Enemies/Enemy_5.png` → `Enemy_3.png` → `Enemy_2.png` | Boss 三阶段形态 |
| `Weapons/Icons/*` + `Weapons/Range|Melee/*` | 商店图标、武器槽、角色手持武器 |
| `Projectiles/Projectile_1..5.png`、`Projectile_enemy.png` | 子弹与 Boss 弹幕 |
| `Upgrades/1..13.png` | 商店道具与升级卡图标 |
| `Map.png` + `BG.png` | 旧版绿色场地 + 场地外圈底色（`Map.png` 已不再使用，可删） |
| `Maps/Arena_1.png`、`Arena_2.png` | 两张荒地战场，每局随机一张 |
| `Decor/Rubble.png`、`Stone.png`、`Bones.png` | 场地装饰物：碎石 / 石块 / 枯骨 |
| `shadow.png` | 角色/怪物/Boss/菜单角色的影子 |
| `Gold/gold_1.png`、`gold_2.png` | 废料掉落与 Boss 硬币 |
| `font/Bake Soda.otf` | HUD 拉丁字符/数字，中文回退到系统字体 |
| `audio/Bg Music.mp3` | 战斗背景音乐 |
| `audio/ShotgunFire.wav`、`Punch.mp3`、`EnemyHit.wav`、`UI Pop.mp3` | 射击/近战/受击/UI 音效 |

武器映射：手枪（原易拉罐）、霰弹枪（原玻璃瓶）、战斧（原鱼骨）、长剑（原塑料叉）、法杖（原渔网）、激光枪（原电池）、电锯（原轮胎）、钉锤（原贝壳）。玩法数值不变，只换了表现与显示名。

## 添加怪物素材

**可以，直接把 PNG 丢进 `assets/game/sprites/Enemies/` 就行。** 用 Godot 打开一次项目完成导入后，
启动游戏时会扫描这个目录，把没登记过的 PNG 自动加进刷怪池（默认血量/速度/伤害，按贴图高度
自动缩放，控制台会打印 `[enemy] 自动登记新怪物素材：...`）。想精确调数值，就在
`scripts/Main.gd` 的 `ENEMY_VARIANTS` 里加一条，字段说明和常见问题见
[`docs/ADD_ENEMY.md`](docs/ADD_ENEMY.md)。

`Enemy_6`～`Enemy_9` 就是这样接进来的，并且各自配了手感和数值（参照《土豆兄弟》的取舍）：

![怪物图鉴](docs/enemies.png)

| 怪 | 出现 | 特点 | 跑动动作 |
| --- | --- | --- | --- |
| 史莱姆 | 第 2 波 | 0.55 血 / 1.5 速，脆但快 | 高频小跳、落地压得最扁 |
| 独眼触手 | 第 5 波 | 1.3 血 / 0.95 速，飘着走；**远程红球** | 悬浮 + 大幅摇摆 |
| 眼魔 | 第 8 波 | 2.0 血 / 0.75 速，肉且慢；**远程红球** | 慢速滚动式起跳 |
| 角魔 | 第 11 波 | 3.0 血 / 0.62 速，最硬最疼 | 沉重的大步跳 |

刷怪按 `weight` 权重随机，`min_wave` 控制从第几波解锁，`anim` 控制跑动动作，
`ranged` 打开远程攻击。小怪和 Boss 都只需要一张静态 PNG：弹跳、压扁、影子缩放、受击闪白全是代码做的。
改完数值可以跑 `tests/EnemyDex.tscn` 重新生成上面这张图鉴。

## 刷怪预警与远程怪

![刷怪预警](docs/spawn.png)

- **出生预警**：怪不再凭空出现在边缘。刷怪时先在地上闪一个红色 ×（约 0.5–0.7 秒，越接近出现闪得越急），
  × 结束时来一圈红色冲击环，怪再从 45% 大小弹到正常大小出现。Boss 用同一套（× 更大、1.1 秒）。
  波次结束或玩家死亡会清掉还没落地的 ×，不会在商店界面里突然冒出怪。
- **远程怪**：眼魔和独眼触手会站桩放红色光球——离得太近会后退、太远会靠近，舒服距离内停下，
  蓄力 0.5–0.68 秒（身体泛红 + 收缩红环预警）后朝玩家当前位置发射。光球速度 215–245，
  可以走位躲开；命中玩家扣血，出界或超时消失，波次结束时一起清空。
- 给别的怪加远程：在 `ENEMY_VARIANTS` 条目里加 `ranged` 字段
  （`cooldown / range / speed / prefer / windup / damage_mult`），其它不用改。

## 运行与操作

用 Godot 4.7 打开 `project.godot`，F5（启动进入主菜单）。

- 主菜单：鼠标点按，或 `← →` 选择 + `Enter` 确认；`Esc` 从设置/进度/制作人名单返回。
- 角色选择：`← →` 换角色，`1–5` 换难度，`Enter` 下一步。
- 武器选择：`← →` 或 `1–8` 换开局武器，`Enter` 开始游戏，`Esc` 返回角色页。
- `WASD` / 方向键移动，武器自动索敌开火。
- 鼠标点击商店卡牌、刷新、下一波及升级卡牌。
- 失败或通关后按 `R` 重开、按 `Esc` 或点「返回主菜单」回菜单。
- `F11` 全屏切换（菜单与设置面板里都可）。

## 调试参数

直接进战斗场景（跳过菜单）：

```bash
godot --path . res://scenes/Main.tscn -- --wave 6 --rich --trace
```

- `--wave N`：从第 N 波开始（`--wave 20` 直接打 Boss）。
- `--char N`：用第 N 个角色开局（1–5，对应角色选择里的顺序）。
- `--diff N`：用第 N 档难度开局（1–5）。
- `--map N`：固定用第 N 张地图（1–2），不看随机。
- `--boss`：等同第 20 波。
- `--rich`：初始 +200 废料。
- `--fast`：每波 2.5 秒，快速跑流程。
- `--auto`：自动购买、自动选升级、自动下一波。
- `--xp N`：开局直接获得 N 经验。
- `--invincible`：玩家无敌。
- `--trace`：打印波次、商店、购买、Boss 日志。

## 素材替换与授权

素材已从 `D:\vibing\game\assets` 复制进 `assets/game/`，游戏只引用项目内路径。

- 换角色/怪物/武器/图标时，直接覆盖 `assets/game/sprites/` 下同名文件，保持尺寸即可。
- 加怪物：往 `assets/game/sprites/Enemies/` 丢新 PNG，导入后会自动进刷怪池，详见 [`docs/ADD_ENEMY.md`](docs/ADD_ENEMY.md)。
- 换场地覆盖 `Maps/Arena_1.png` / `Arena_2.png`（1600×900）；换菜单背景放 `assets/game/sprites/MenuBG.png`。
- 换字体覆盖 `font/Bake Soda.otf`；如果字体不含中文，HUD 会自动回退系统字体。
- 素材来源与商用授权请自行确认；代码与玩法逻辑为本项目实现。

## 测试

无头 Boss 冒烟（6 件 T3 武器打完整只 Boss）：

```bash
godot --headless --path . res://tests/Smoke.tscn --quit-after 9000
```

菜单流程冒烟（Menu → 角色/难度 → 武器 → Main → 返回菜单）：

```bash
godot --headless --path . res://tests/Flow.tscn
```

存档冒烟（进度/音量写盘读回，用临时文件，不碰真实存档）：

```bash
godot --headless --path . res://tests/ProfileCheck.tscn
```

渲染截图（战斗、商店、升级、Boss 四张，输出到 `docs/`）：

```bash
godot --path . res://tests/Shot.tscn
```

菜单截图（主菜单、角色选择、设置、进度、制作人名单，输出到 `docs/`）：

```bash
godot --path . res://tests/MenuShot.tscn
```

怪物图鉴截图（输出 `docs/enemies.png`，数值取自 `ENEMY_VARIANTS`）：

```bash
godot --path . res://tests/EnemyDex.tscn
```

地图截图（输出 `docs/map_1.png`、`docs/map_2.png`，带装饰物）：

```bash
godot --path . res://tests/MapShot.tscn
```

伤害数字截图（输出 `docs/damage.png`，白/红/黄三个例子）：

```bash
godot --path . res://tests/DamageShot.tscn
```

刷怪预警截图（输出 `docs/spawn.png`，× 预警 + 蓄力 + 红球）：

```bash
godot --path . res://tests/SpawnShot.tscn
```

走路动画抓帧（输出 `docs/walk_*.png`，可拼成 GIF）：

```bash
godot --path . res://tests/WalkShot.tscn
```

## 结构

```
assets/game/sprites/      角色、敌人、武器、子弹、图标、影子、金币
assets/game/sprites/Maps/ 两张荒地战场（每局随机一张）
assets/game/sprites/Decor/ 碎石/石块/枯骨装饰物
assets/game/audio/        音乐与音效
assets/game/font/         Bake Soda 字体
scenes/Menu.tscn          主菜单 + 角色选择（洞窟背景、标题、角色卡）
scenes/Main.tscn          场地、玩家、HUD、飘字层
scenes/SpawnMark.tscn     刷怪预警（红 × 闪烁）
scenes/EnemyOrb.tscn      远程怪红色光球
scripts/Profile.gd        自动加载：进度存档、音量总线、全屏设置
scripts/data/Characters.gd 5 个角色的初始生命/废料/武器/属性修正
scripts/data/Difficulties.gd 5 档难度的刷怪/伤害/收益倍率
scripts/ui/Menu.gd        主菜单绘制与交互、角色/难度/武器选择、设置/进度/制作人名单面板
scripts/Main.gd           波次、商店、升级、Boss、掉落、音频、怪物素材登记
scripts/Player.gd         移动、属性、血量、无敌帧
scripts/WeaponManager.gd  6 格武器、索敌、同名合成、武器美术映射
scripts/weapons/          8 件武器（Tier 1–4）
scripts/Projectile.gd     通用子弹与素材贴图
scripts/Enemy.gd          小怪共用逻辑、跑动动作、远程攻击
scripts/EnemyOrb.gd       远程红球（飞行/命中/清空）
scripts/fx/SpawnMark.gd   刷怪红 × 预警
scripts/boss/Boss.gd      Boss 三阶段 11 招
scripts/ui/HUD.gd         HUD、商店、升级面板、结算与返回菜单、字体与 UI 音效
scripts/ui/DamagePopup.gd 伤害/金币飘字（白/红/黄）
tests/                    Boss/流程/存档/截图冒烟
docs/ADD_ENEMY.md         往素材库里加怪物的步骤
```
