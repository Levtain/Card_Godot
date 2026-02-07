# Card_Godot - Godot项目创建步骤

> **创建日期**: 2026-02-07
> **目标引擎**: Godot 4.6
> **项目模式**: 2D

---

## 📋 第一步：在Godot中创建项目

### 1. 打开Godot 4.6

### 2. 点击"新建项目"

### 3. 设置项目路径
```
路径: d:\open code\projects\Card_Godot\
```

### 4. 渲染器选择
```
选择: Forward+
```

### 5. 项目模式
```
选择: 2D
```

### 6. 点击"创建并编辑"

---

## 🎮 第二步：创建测试场景

### 方案A：快速测试（推荐）

#### 2.1 创建主场景

1. **在编辑器中**：点击"2D场景"按钮（创建Node2D + CanvasLayer）

2. **重命名根节点**：
   - 右键点击根节点 → 重命名 → `Main`

3. **保存场景**：
   - Ctrl+S
   - 路径：`res://src/main.tscn`

#### 2.2 添加测试卡牌

1. **选中Main节点**

2. **添加子节点**：
   - 点击"+"按钮
   - 搜索"Sprite2D"
   - 添加为子节点

3. **重命名**：`TestCard`

4. **附加脚本**：
   - 选中TestCard节点
   - 在右侧"脚本"面板点击"附加"
   - 选择：`res://src/cards/card_move.gd`

5. **调整位置**：
   - 在检查器中设置Position：`(576, 324)`（屏幕中心）
   - 或者直接在2D视图中拖拽

#### 2.3 设置为主场景

1. **项目 → 项目设置**

2. **应用设置 → 运行 → 主场景**

3. **选择**：`src/main.tscn`

4. **关闭设置窗口**

#### 2.4 运行测试

1. **按F5运行**

2. **预期效果**：
   - 看到一个蓝色矩形（100×150像素）
   - 鼠标拖拽矩形，矩形跟随移动
   - 向上拖拽超过85%屏幕高度 → 卡牌缩小消失
   - 向下拖拽低于40%屏幕高度 → 卡牌缩小消失
   - 松手时未达边界 → 矩形返回原位

---

## 🔧 第三步：调试和优化

### 查看输出日志

- **控制台**：编辑器底部
- **预期输出**：
  ```
  Card 0 initialized at position (576, 324)
  Card 0 swiped UP - Gain score
  ```
  或
  ```
  Card 0 swiped DOWN - Use effect
  ```

### 调整参数

选中TestCard节点，在检查器中调整：
- `Upper Y Bound`: 0.85（上边界）
- `Lower Y Bound`: 0.4（下边界）
- `Return Speed`: 5.0（返回速度）
- `Shake R`: 4.0（震动距离）

---

## 📁 项目结构（创建后）

```
d:\open code\projects\Card_Godot\
├── project.godot          ← Godot自动生成
├── src/
│   ├── main.tscn          ← 主场景（手动创建）
│   ├── cards/
│   │   ├── card_move.gd   ← 卡牌拖拽（已创建）
│   │   └── card_wheel.gd  ← 轮式展示（已创建，暂不实现）
│   ├── systems/
│   ├── ui/
│   └── data/
├── .claude/               ← 配置和文档
├── design/                ← 设计文档
├── development/           ← 开发文档
└── README.md
```

---

## ✅ 检查清单

- [ ] Godot项目已创建
- [ ] Main场景已创建
- [ ] TestCard节点已添加
- [ ] card_move.gd脚本已附加
- [ ] 主场景已设置
- [ ] F5运行测试成功
- [ ] 拖拽交互正常
- [ ] 上划/下划判定正常

---

## 🐛 常见问题

### Q: 看不到蓝色矩形？
**A**: 检查Sprite2D的Texture是否正确生成，查看控制台错误

### Q: 拖拽没反应？
**A**: 检查can_drag变量，当前默认为0，需要改为1（或实现CardWheel）

### Q: 卡牌消失但不输出日志？
**A**: 检查use_card()函数是否被调用

---

## 🎯 下一步

CardMove测试通过后：
1. ✅ 实现完整的CardWheel（5张卡轮式）
2. ✅ 整合CardMove和CardWheel
3. ✅ 添加视觉反馈（震动、缩放）
4. ✅ 添加InfoBoard提示

---

**创建完成后告诉奴家，奴家继续帮你完善代码~💗**
