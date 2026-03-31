# 食养管家 - 智能饮食管理应用

基于鸿蒙系统开发的个人饮食管理应用，通过华为 Health Kit 获取体脂秤数据，智能生成饮食计划，并支持微信推送菜单给保姆。

## 功能特性

### 核心功能
- 📊 **身体数据同步**：通过华为 Health Kit 自动同步华为体脂秤数据
- 🍽️ **智能饮食规划**：根据体重、体脂、BMI 自动生成个性化晚餐菜单
- 📱 **微信消息推送**：一键发送今日菜单给保姆
- 📈 **数据趋势分析**：查看体重变化趋势，追踪健康目标

### 技术特点
- 鸿蒙原生应用（ArkTS + ArkUI）
- 本地数据存储，保护隐私
- 支持离线使用
- 模块化设计，易于扩展

## 项目结构

```
diet-manager/
├── entry/src/main/ets/
│   ├── entryability/       # 应用入口
│   ├── pages/              # 页面
│   │   ├── Index.ets       # 首页-今日概览
│   │   ├── BodyData.ets    # 身体数据页
│   │   ├── DietPlan.ets    # 饮食规划页
│   │   └── Settings.ets    # 设置页
│   ├── components/         # 组件（待扩展）
│   ├── services/           # 服务层
│   │   ├── HealthKitService.ts   # Health Kit 集成
│   │   ├── DataStore.ts          # 本地数据存储
│   │   ├── DietEngine.ts         # 饮食规划引擎
│   │   └── WechatPush.ts         # 微信推送服务
│   └── models/             # 数据模型
│       └── BodyData.ts     # 身体数据、用户配置模型
└── resources/              # 资源文件
```

## 快速开始

### 前置条件

1. **华为开发者账号**
   - 注册地址：https://developer.huawei.com/consumer/cn/
   - 完成个人实名认证
   - 创建鸿蒙应用并获取 App ID

2. **申请 Health Service Kit 权限**
   - 在华为开发者联盟申请 Health Service Kit 服务
   - 勾选权限：
     - `HEALTHKIT_HEIGHTWEIGHT_READ`（体重体脂读取）
     - `HEALTHKIT_HEIGHTWEIGHT_WRITE`（可选）
   - 等待审核通过（通常 1-3 个工作日）

3. **开发环境**
   - DevEco Studio 3.1.1 Release 或更高版本
   - HarmonyOS SDK API 9+

### 配置步骤

#### 1. 修改应用配置

编辑 `entry/src/main/module.json5`：

```json
{
  "app": {
    "bundleName": "你的包名（如 com.yourname.dietmanager）",
    "vendor": "你的名称"
  }
}
```

#### 2. 配置 Health Kit

编辑 `entry/src/main/ets/services/HealthKitService.ts`：

```typescript
// 替换为你的华为应用凭证
private readonly APP_ID = '你的 App ID'
private readonly CLIENT_ID = '你的 Client ID'
private readonly CLIENT_SECRET = '你的 Client Secret'
```

#### 3. 配置微信推送（可选）

编辑 `entry/src/main/ets/services/WechatPush.ts`：

```typescript
// 配置 KimiClaw 网关信息
private readonly GATEWAY_TOKEN = '你的网关 Token'
```

### 运行应用

1. 使用 DevEco Studio 打开项目
2. 连接华为手机或启动模拟器
3. 点击运行按钮（▶️）

### 首次使用

1. **设置个人信息**：进入「设置」页面，填写年龄、身高、性别等
2. **配置保姆联系方式**：输入保姆的微信号或昵称
3. **同步体脂数据**：点击「同步华为体脂秤数据」按钮
4. **生成菜单**：系统自动生成今日晚餐推荐
5. **推送菜单**：点击「发送菜单给保姆」按钮

## 使用说明

### 数据同步

应用通过华为 Health Service Kit 读取华为运动健康 App 中的数据：

```
华为体脂秤 → 华为运动健康 App → Health Kit → 食养管家
```

**注意**：
- 确保体脂秤已绑定到华为运动健康 App
- 确保已开启「华为运动健康服务」开关（运动健康 App → 我的 → 隐私管理）
- 首次使用需要授权应用访问健康数据

### 饮食规划逻辑

应用根据以下因素生成菜单：
- **BMI 评估**：偏瘦/正常/超重/肥胖
- **体脂率**：判断减脂或维持需求
- **每日热量目标**：根据基础代谢 × 活动系数 ± 目标调整
- **个人偏好**：忌口、过敏、口味偏好

晚餐热量分配（默认35%）：
- 蛋白质：30%
- 碳水化合物：40%
- 脂肪：30%

### 微信推送

应用通过以下方式发送微信消息：

1. **KimiClaw HTTP API**：调用云端 KimiClaw 服务发送
2. **本地 OpenClaw 网关**：通过局域网调用本地运行的 OpenClaw

**配置要求**：
- 已绑定微信 ClawBot 插件
- 保姆微信号已添加到联系人

## 开发计划

### 已实现
- [x] 基础页面框架
- [x] 数据模型设计
- [x] 饮食规划引擎
- [x] Health Kit 集成（预留接口）
- [x] 微信推送服务（预留接口）

### 待开发
- [ ] 完整的 Health Kit SDK 集成
- [ ] 体重趋势图表（使用图表组件）
- [ ] 一周菜单预览
- [ ] 食材购买清单生成
- [ ] 更多菜品数据库
- [ ] 定时自动推送功能

## 注意事项

1. **Health Kit 权限**：个人开发者最多支持 100 个用户，如需更多请升级企业开发者
2. **微信推送**：需要配置 KimiClaw 或 OpenClaw 网关才能正常使用
3. **数据安全**：所有数据存储在本地，不会上传到云端

## 技术参考

- [华为 Health Service Kit 开发文档](https://developer.huawei.com/consumer/cn/doc/HMSCore-Guides/health-introduce-0000001053684429)
- [HarmonyOS ArkTS 开发指南](https://developer.harmonyos.com/cn/docs/documentation/doc-guides-V3/arkts-ui-development-0000001438466668-V3)
- [KimiClaw 文档](https://docs.kimiclaw.ai)

## 许可证

MIT License

---

**食养管家** - 你的智能饮食助手 🤖🍽️