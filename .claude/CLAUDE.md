# Card项目配置（出骰之日）

> **项目类型**: 卡牌游戏（命運戰場）
> **状态**: 维护中
> **开发引擎**: Godot 4.6
> **最后更新**: 2026-02-09

---

## 项目特定的协作规范

**继承根目录配置，无额外强化**

**详细协作规范**: [../../../.claude/docs/CLAUDE-COLLABORATION.md](../../../.claude/docs/CLAUDE-COLLABORATION.md)

---

## 项目特定的当前焦点

**P0优先级**:
- 暂无（维护阶段）

**进行中**: 偶发更新，根据需要维护
**详细进度**: [development/active/issues/问题讨论清单.md](development/active/issues/问题讨论清单.md)

---

## 模块清单

Card项目包含以下模块：

### 核心模块
- **scripts/** - GDScript代码
  - **card/** - 卡牌系统（Card、CardMove、CardEvent）
  - **level/** - 关卡系统（LevelManager）
  - **effect/** - 特效系统（EffectManager）
  - **ui/** - UI系统

### 设计模块
- [design/游戏设计文档_v1.0.md](design/游戏设计文档_v1.0.md) - 完整游戏设计
- [design/遗物系统设计.md](design/遗物系统设计.md) - 遗物系统
- [design/角色系统设计.md](design/角色系统设计.md) - 角色系统
- [design/游戏术语表_v1.0.md](design/游戏术语表_v1.0.md) - 术语定义

### 开发模块
- [development/active/issues/问题讨论清单.md](development/active/issues/问题讨论清单.md) - 待讨论问题
- [REPLICATION_GUIDE.md](REPLICATION_GUIDE.md) - 技术复刻方案

---

## 模块间逻辑

```
玩家（ui/player_input）
  ↓ 拖拽
卡牌（card/card）
  ↓ 打出/弃牌
特效系统（effect/effect_manager）
  ↓ 结算
关卡管理器（level/level_manager）
  ↓ 奖励
遗物/角色（relic/character）
```

**依赖关系**：
- 卡牌系统依赖特效系统（效果结算）
- 关卡系统依赖遗物和角色系统（奖励机制）

---

## 文档索引

### 游戏设计文档
- [游戏设计文档](design/游戏设计文档_v1.0.md) - 完整设计
- [遗物系统设计](design/遗物系统设计.md) - 遗物系统
- [角色系统设计](design/角色系统设计.md) - 角色系统
- [游戏术语表](design/游戏术语表_v1.0.md) - 术语定义

### 开发文档
- [问题讨论清单](development/active/issues/问题讨论清单.md) - 待讨论问题
- [技术复刻方案](REPLICATION_GUIDE.md) - 复刻指南

---

## 项目特定的懒加载指令

### 🎮 Card游戏设计场景
- **当讨论Card的遗物系统时** → 查看 [design/遗物系统设计.md](design/遗物系统设计.md)
- **当讨论Card的角色系统时** → 查看 [design/角色系统设计.md](design/角色系统设计.md)
- **当讨论Card的卡牌机制时** → 查看 [design/游戏设计文档_v1.0.md](design/游戏设计文档_v1.0.md)

### 🔧 Card技术实现场景
- **当处理Card的Godot开发时** → 调用 `godot-dev-agent`

### 📋 Card问题讨论场景
- **当讨论Card的待定问题时** → 查看 [development/active/issues/问题讨论清单.md](development/active/issues/问题讨论清单.md)

---

## 更新触发器

**自动触发更新**（项目切换时自动检查）:
- ✅ 新增设计文档 → 更新"文档索引"
- ✅ 新增代码模块 → 更新"模块清单"
- ✅ 问题清单更新 → 更新"项目特定的当前焦点"

**手动触发更新**（用户要求时）:
- ✅ 用户说"更新Card的配置" → 运行完整更新检查

---

**文档版本**: v1.0 | **最后更新**: 2026-02-09
