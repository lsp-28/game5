# Godot Roguelike Card Campaign Template

这是一个 Godot 4 本地可运行的像素风肉鸽卡牌战役模板。模板目标是复用结构，不绑定具体题材；内置数据是第一套示例主题：“亚历山大东征示范战役”。

## 当前流程

固定示范流程：

普通战斗 -> 事件 -> 商店/整备 -> 精英战 -> Boss 战 -> 战役胜利

玩家失败后可以重新开始。

## 数据驱动位置

- `scripts/data/cards.gd`：卡牌池、初始牌组、奖励池、升级版本生成。
- `scripts/data/enemies.gd`：敌人池、敌人意图、战斗编队。
- `scripts/data/events.gd`：事件池和二选一效果。
- `scripts/data/shop.gd`：商店售卖卡牌与服务。
- `scripts/campaign_manager.gd`：战役节点、跨关资源、胜负推进。
- `scripts/battle_manager.gd`：抽牌、洗牌、行动点、目标、卡牌结算、敌人行动。

换主题时优先改 `scripts/data/` 和 `campaign_manager.gd` 里的战役节点数据，不需要重写 UI 和战斗流程。

## 示例规则

- 每场战斗开始生命值为 100。
- 每回合行动点为 10。
- 每回合抽 7 张牌。
- 初始牌组 12 张：进攻 5、防守 4、补给 2、谋略 1。
- 卡牌池包含约 20 张基础卡，并自动生成升级版本。
- 普通战斗：1 个主将 + 2 个小兵。
- 精英战：1 个精英敌人 + 2 个小兵。
- Boss 战：1 个 Boss。
- 敌人意图只用短句提示，不直接显示具体数值。

## 运行

1. 用 Godot 4 打开本目录。
2. 运行 `scenes/main.tscn`。
3. 点击“开始战役”。

## 自动化生成示例

```powershell
python scripts/run_factory.py "做一个亚历山大东征肉鸽卡牌小游戏" --template roguelike-card
```

指定输出目录：

```powershell
python scripts/run_factory.py "做一个亚历山大东征肉鸽卡牌小游戏" --template roguelike-card --project game5 --output D:\company\game5
```
