# 快速开始指南

## 1. 环境准备

### 安装 DevEco Studio
- 下载地址：https://developer.harmonyos.com/cn/develop/deveco-studio
- 版本要求：3.1.1 Release 或更高版本

### 配置 SDK
1. 打开 DevEco Studio
2. File → Settings → SDK → HarmonyOS
3. 安装 API 9 的 SDK

## 2. 导入项目

1. 打开 DevEco Studio
2. File → Open → 选择 `diet-manager` 文件夹
3. 等待项目同步完成

## 3. 配置华为开发者账号

### 3.1 注册并认证
1. 访问 https://developer.huawei.com/consumer/cn/
2. 注册华为账号并完成实名认证（个人开发者）

### 3.2 创建应用
1. 进入「管理中心」
2. 选择「HarmonyOS」→「创建应用」
3. 填写应用信息：
   - 应用名称：食养管家
   - 包名：`com.yourname.dietmanager`（自定义）
   - 分类：健康运动
4. 记录生成的 **App ID** 和 **Client ID**

### 3.3 申请 Health Service Kit 权限
1. 管理中心 → Health Service Kit → 申请服务
2. 选择刚才创建的应用
3. 勾选权限：
   - ✅ 健康数据 > 体脂数据读权限
   - ✅ 健康数据 > 身高体重数据读权限
4. 填写申请材料（用途说明：个人健康管理应用）
5. 提交审核（1-3 个工作日）

## 4. 配置项目

### 4.1 修改包名
编辑 `entry/src/main/module.json5`：
```json
{
  "app": {
    "bundleName": "你的包名"
  }
}
```

### 4.2 配置 Health Kit（审核通过后）
编辑 `entry/src/main/ets/services/HealthKitService.ts`：
```typescript
private readonly APP_ID = '你的 App ID'
private readonly CLIENT_ID = '你的 Client ID'
```

### 4.3 配置签名（真机调试需要）
1. DevEco Studio → Build → Generate Key and CSR
2. 生成密钥文件（.p12）和证书请求文件（.csr）
3. 在华为开发者联盟上传 CSR 申请调试证书
4. 下载证书并在 DevEco Studio 中配置

## 5. 运行应用

### 5.1 使用模拟器
1. Tools → Device Manager
2. 创建 HarmonyOS 模拟器（Phone）
3. 点击运行按钮（▶️）

### 5.2 使用真机
1. 开启手机开发者模式
2. 连接 USB 并允许调试
3. 点击运行按钮

## 6. 首次使用

### 6.1 设置个人信息
1. 打开应用，进入「设置」页面
2. 填写：年龄、身高、性别、当前体重
3. 设置目标（减脂/维持/增肌）
4. 设置活动水平

### 6.2 配置保姆联系方式
1. 在设置页面找到「保姆联系方式」
2. 输入保姆的微信号或昵称
3. 点击「发送测试消息」验证推送功能

### 6.3 同步体脂数据
1. 确保华为体脂秤已绑定到「华为运动健康」App
2. 确保已开启「华为运动健康服务」开关
3. 在首页点击「同步华为体脂秤数据」
4. 授权应用访问健康数据

### 6.4 生成并推送菜单
1. 查看生成的今日晚餐推荐
2. 点击「发送菜单给保姆」
3. 保姆将收到包含菜品、烹饪提示的微信消息

## 7. 常见问题

### Q: Health Kit 申请审核不通过怎么办？
A: 确保申请材料详细说明应用用途，强调是「个人健康管理」用途，不涉及商业用途。

### Q: 无法获取体脂数据？
A: 检查以下几点：
- 华为运动健康 App 中是否有体脂秤数据
- 是否已开启「华为运动健康服务」开关
- 应用是否已获得用户授权
- 使用的是否是支持的体脂秤型号

### Q: 微信推送失败？
A: 微信推送需要配置 KimiClaw 或 OpenClaw 网关。目前项目预留了接口，需要自行配置网关信息。

### Q: 体重趋势图表不显示？
A: 当前版本使用简化文本展示，完整图表功能需要集成图表组件库。

## 8. 下一步开发

可参考 `README.md` 中的「开发计划」部分，继续完善：
- 完整的 Health Kit SDK 集成
- 图表组件展示体重趋势
- 一周菜单预览
- 更多菜品和食谱

---

**提示**：在 Health Kit 权限审核通过前，应用会使用模拟数据进行演示。