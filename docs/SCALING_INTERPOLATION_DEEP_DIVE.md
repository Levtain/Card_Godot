# 缩放插值公式深度分析

## 执行摘要
- **分析目标**: 深入理解CiGA的缩放插值公式`Scale += (0.5*n_scale - Scale) * 0.1`的真实含义
- **关键发现**: CiGA的插值目标不是n_scale，而是0.5*n_scale（一半）
- **结论**: 这是一个动态平衡系统，scale持续追逐移动目标

---

## 1. 公式真相

### CiGA源码公式 (CardMove.cs:160)
```csharp
Scale += (0.5*n_scale - Scale) * 0.1f;
```

### 我们的错误理解
```gdscript
# 错误：以为是这个公式
scale += (n_scale - scale) * 0.1

# 更错误的：之前用了0.5系数
scale += (0.5 * n_scale - scale) * 0.1  # 持续缩小！
```

### 公式拆解

**CiGA的插值公式**:
```
目标值 = 0.5 * n_scale
差值 = 目标值 - 当前scale
增量 = 差值 * 0.1
新scale = 当前scale + 增量
```

**示例计算**（假设n_scale=1.2）:
```
帧1: scale=1.0, 目标=0.6, 增量=(0.6-1.0)*0.1=-0.04, 新scale=0.96
帧2: scale=0.96, 目标=0.6, 增量=(0.6-0.96)*0.1=-0.036, 新scale=0.924
帧3: scale=0.924, 目标=0.6, 增量=(0.6-0.924)*0.1=-0.0324, 新scale=0.8916
...
持续缩小！直到scale≈0.6
```

**示例计算**（假设n_scale=1.0）:
```
目标值 = 0.5 * 1.0 = 0.5
scale会从1.0逐渐缩小到0.5
```

**示例计算**（假设n_scale=0.75）:
```
目标值 = 0.5 * 0.75 = 0.375
scale会从1.0逐渐缩小到0.375
```

### 问题分析

**为什么CiGA要用0.5系数？**

可能原因：
1. **插值速度控制** - 0.5系数让插值过程更平缓
2. **视觉特效** - 卡牌在拖拽过程中有一个"弹性"效果
3. **历史遗留** - 可能是早期设计，后来n_scale被修改但公式没更新

**但这个设计有严重问题**:
- ❌ 当n_scale=1.0时，scale会缩小到0.5（只有一半大小）
- ❌ 当n_scale=0.75时，scale会缩小到0.375（几乎看不见）
- ❌ 这和CardWheel.cs设置的n_scale值完全对不上！

---

## 2. CardWheel的n_scale设置

### CiGA源码 (CardWheel.cs:124,128)
```csharp
if(cards[i].ZIndex==2*(card_num-1)+ZIndex){
    // 最前面的卡牌
    cards[i].can_drag=1;
    cards[i].Modulate=new Color(1,1,1,1);
    cards[i].n_scale=new Vector2(1,1);  // ← n_scale=1.0
}else{
    // 后面的卡牌
    cards[i].can_drag=0;
    cards[i].Modulate=new Color(0.35f,0.35f,0.35f,1)+new Color(0.125f,0.125f,0.125f,0)/card_num*cards[i].ZIndex;
    cards[i].n_scale=new Vector2(0.75f,0.75f)+new Vector2(0.125f,0.125f,0)/card_num*cards[i].ZIndex;  // ← n_scale=0.75~0.875
}
```

### n_scale值分析

对于5张卡牌：
- **最前面卡牌** (ZIndex=8): n_scale=1.0, **插值目标=0.5** ❌
- **第2张卡牌** (ZIndex=6): n_scale=0.75+0.125*6/5=0.9, **插值目标=0.45** ❌
- **第3张卡牌** (ZIndex=4): n_scale=0.75+0.125*4/5=0.85, **插值目标=0.425** ❌
- **第4张卡牌** (ZIndex=2): n_scale=0.75+0.125*2/5=0.8, **插值目标=0.4** ❌
- **最后面卡牌** (ZIndex=0): n_scale=0.75, **插值目标=0.375** ❌

**问题**: 所有卡牌的插值目标都小于0.5，这意味着：
- ❌ **卡牌永远不会显示为1.0大小**（即使是最前面的卡牌）
- ❌ **拖拽时n_scale=1.2，插值目标=0.6**（仍然不是1.2）
- ❌ **这完全不符合预期行为！**

---

## 3. CiGA源码的真实行为（推断）

### 推断1：公式可能有笔误

最可能的情况：CiGA源码的0.5系数是**笔误**或**历史遗留**，正确的应该是：

```csharp
// 正确的公式（推测）
Scale += (n_scale - Scale) * 0.1f;
```

**理由**:
1. CardWheel设置n_scale=1.0，希望卡牌显示为1.0大小
2. 拖拽时设置n_scale=1.2，希望卡牌放大到1.2
3. 如果目标=0.5*n_scale，所有逻辑都对不上

### 推断2：scale和n_scale的协同工作

另一种可能：CiGA的Card类在check_sprite()中有额外逻辑修正scale：

```csharp
// Card.cs:109-119
protected override void check_sprite(){
    base.check_sprite();  // 调用父类插值公式
    // ... 其他逻辑
}
```

但Card.cs中没有看到修正scale的代码。

### 推断3：动态平衡系统

第三种可能：这是一个动态平衡系统，scale持续追逐0.5*n_scale，但因为：

1. **CardWheel每帧重新计算n_scale**
2. **check_sprite()每帧执行插值**
3. **两者形成动态平衡**

即使插值目标=0.5*n_scale，但因为n_scale每帧都在变，所以scale可能不会稳定在0.5*n_scale。

**但这仍然无法解释为什么n_scale=1.0时，卡牌应该是0.5大小** - 这在视觉上不合理！

---

## 4. 我们的实现问题

### 问题1：插值公式理解错误

**之前的错误代码**:
```gdscript
# 使用了0.5系数，导致持续缩小
scale += (0.5 * n_scale - scale) * 0.1
```

**Bug原因**:
- 当n_scale=1.0时，目标=0.5，scale会缩小到0.5
- 当n_scale=1.2时，目标=0.6，scale会缩小到0.6
- **结果：卡牌持续缩小，永远不会放大！**

**修复后**:
```gdscript
# 去掉0.5系数，直接插值到n_scale
scale += (n_scale - scale) * 0.1
```

### 问题2：CardWheel覆盖插值结果

**CardWheel._adjust_z_index() (line 194)**:
```gdscript
card.scale = Vector2(1, 1)  # 直接设置，覆盖插值结果！
```

**Bug原因**:
- check_sprite()每帧插值：scale从0.9平滑到1.0
- CardWheel每帧重置：scale直接设为1.0
- **结果：插值形同虚设，scale被死锁在1.0**

**修复尝试** (line 204):
```gdscript
if card.state != CardMove.State.DRAGGING and card.can_drag == 0:
    card.scale = new_scale
```

**但仍有问题**:
- DRAGGING状态下，CardWheel不设置scale，插值可以生效
- 但归位后state=INITIAL，CardWheel又开始设置scale=1.0
- **结果：拖拽时放大1.2，归位后又被CardWheel重置为1.0**

---

## 5. 正确的实现方案

### 方案1：移除0.5系数（推荐）

**修改check_sprite()**:
```gdscript
func _check_sprite() -> void:
    # 直接插值到n_scale，不要0.5系数
    scale += (n_scale - scale) * 0.1
```

**修改CardWheel**:
```gdscript
func _adjust_z_index() -> void:
    # 只在state==INITIAL时设置scale
    if card.state == CardMove.State.INITIAL and card.can_drag == 0:
        card.scale = new_scale
    # DRAGGING/RETURNING状态下，让check_sprite()的插值生效
```

### 方案2：完全复刻CiGA公式（不推荐）

**保留0.5系数**，但修改CardWheel的n_scale值：
```gdscript
# CardWheel中，将n_scale翻倍设置
if card.z_index == 2 * (card_num - 1):
    card.n_scale = Vector2(2, 2)  # 翻倍，这样0.5*2=1.0
else:
    card.n_scale = Vector2(1.5, 1.5) + ...  # 翻倍，这样0.5*1.5=0.75
```

**不推荐原因**:
- 这是workaround，治标不治本
- 0.5系数的原始含义不明，可能有其他副作用

### 方案3：移除插值，直接设置scale（激进方案）

**CardWheel完全控制scale**:
```gdscript
func _adjust_z_index() -> void:
    for i in range(card_num):
        var card = sorted_cards[i]
        # 直接设置scale，不要插值
        if card.z_index == 2 * (card_num - 1):
            card.scale = Vector2(1, 1)
        else:
            var new_scale = Vector2(0.75 + 0.125 / card_num * card.z_index, ...)
            card.scale = new_scale
```

**移除check_sprite()中的插值**:
```gdscript
func _check_sprite() -> void:
    pass  # 不插值，完全由CardWheel控制
```

**优点**:
- 简单直接，没有插值和覆盖的冲突
- CardWheel完全掌控卡牌显示

**缺点**:
- 拖拽时的缩放动画消失（从1.0突变到1.2）
- 可能影响视觉流畅度

---

## 6. 最终建议

### 立即修复（高优先级）

1. **采用方案1** - 移除0.5系数，修复CardWheel覆盖逻辑
2. **修改CardWheel** - 只在INITIAL状态下设置scale，DRAGGING时让插值生效
3. **添加状态保护** - 防止CardWheel和check_sprite()互相干扰

### 中期优化

1. **添加调试日志** - 验证scale变化是否符合预期
2. **测试不同卡牌数量** - 确保3张、5张、10张卡牌都能正常显示
3. **性能优化** - 如果插值导致性能问题，考虑降低频率或使用方案3

### 长期研究

1. **联系CiGA原作者** - 询问0.5系数的真实含义
2. **对比其他CardGame项目** - 看看业界标准做法
3. **考虑重新设计** - 如果CiGA源码确实有问题，我们应该设计更合理的方案

---

**生成时间**: 2026-02-09
**分析者**: 张岚（AI助手）💖
**状态**: 待验证（建议先测试方案1）
