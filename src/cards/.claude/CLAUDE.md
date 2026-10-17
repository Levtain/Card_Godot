# Cards模块配置

> **模块地位**: 卡牌系统核心模块
> **最后更新**: 2026-02-09

---

## 地位

1. 实现卡牌数据存储和管理；
2. 处理卡牌拖拽交互逻辑；
3. 管理卡牌轮盘布局和动画。

---

## 成员清单

- **card.gd** - 卡牌数据类（继承CardMove，管理游戏逻辑）
- **card_move.gd** - 卡牌拖拽逻辑（继承Sprite2D，处理交互）
- **card_wheel.gd** - 卡牌轮盘UI（继承Node2D，管理布局）

---

## 复刻来源

所有文件均复刻自CiGA项目（Godot 4.1 + C#）：
- card.gd ← Card.cs
- card_move.gd ← CardMove.cs
- card_wheel.gd ← CardWheel.cs

---

**文档版本**: v1.0
