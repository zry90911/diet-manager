import { UserProfile } from '../models/BodyData'
import { DataStore } from '../services/DataStore'
import { WechatPushService } from '../services/WechatPush'

@Entry
@Component
struct SettingsPage {
  @State userProfile: UserProfile = new UserProfile()
  @State testPushStatus: string = ''
  @State isTestingPush: boolean = false
  
  private dataStore = DataStore.getInstance()
  private wechatPush = WechatPushService.getInstance()

  aboutToAppear() {
    this.userProfile = this.dataStore.getUserProfile()
  }

  saveProfile() {
    this.dataStore.saveUserProfile(this.userProfile)
  }

  async testPush() {
    if (!this.userProfile.nannyWechat) {
      this.testPushStatus = '请先输入保姆微信号'
      return
    }
    
    this.isTestingPush = true
    this.testPushStatus = '发送中...'
    
    const success = await this.wechatPush.testPush(this.userProfile.nannyWechat)
    
    this.testPushStatus = success ? '测试消息发送成功' : '发送失败，请检查配置'
    this.isTestingPush = false
  }

  build() {
    Column() {
      // 顶部导航
      Row() {
        Button() {
          Text('← 返回')
            .fontSize(14)
            .fontColor('#666')
        }
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          // 返回首页
        })
        
        Text('设置')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        
        Button() {
          Text('保存')
            .fontSize(14)
            .fontColor('#2E7D32')
        }
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          this.saveProfile()
          // 可以添加保存成功的提示
        })
      }
      .width('100%')
      .padding(16)
      
      Scroll() {
        Column({ space: 16 }) {
          // 个人信息设置
          this.PersonalInfoSection()
          
          // 身体目标设置
          this.BodyGoalSection()
          
          // 保姆联系方式
          this.NannySection()
          
          // 推送设置
          this.PushSettingsSection()
          
          // 饮食偏好
          this.DietPreferenceSection()
          
          // 数据管理
          this.DataManagementSection()
        }
        .width('100%')
        .padding(16)
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f8f9fa')
  }

  @Builder
  PersonalInfoSection() {
    Column({ space: 12 }) {
      Text('个人信息')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .width('100%')
      
      // 姓名
      Row() {
        Text('昵称')
          .fontSize(14)
          .fontColor('#666')
          .width(80)
        
        TextInput({ text: this.userProfile.name })
          .placeholder('输入昵称')
          .fontSize(14)
          .layoutWeight(1)
          .onChange((value) => {
            this.userProfile.name = value
          })
      }
      .width('100%')
      
      // 性别
      Row() {
        Text('性别')
          .fontSize(14)
          .fontColor('#666')
          .width(80)
        
        Row({ space: 16 }) {
          Row({ space: 4 }) {
            Radio({ value: 'male', group: 'gender' })
              .checked(this.userProfile.gender === 'male')
              .onChange((isChecked) => {
                if (isChecked) this.userProfile.gender = 'male'
              })
            Text('男')
              .fontSize(14)
          }
          
          Row({ space: 4 }) {
            Radio({ value: 'female', group: 'gender' })
              .checked(this.userProfile.gender === 'female')
              .onChange((isChecked) => {
                if (isChecked) this.userProfile.gender = 'female'
              })
            Text('女')
              .fontSize(14)
          }
        }
        .layoutWeight(1)
      }
      .width('100%')
      
      // 年龄
      Row() {
        Text('年龄')
          .fontSize(14)
          .fontColor('#666')
          .width(80)
        
        Slider({
          value: this.userProfile.age,
          min: 10,
          max: 100,
          step: 1
        })
          .layoutWeight(1)
          .onChange((value) => {
            this.userProfile.age = Math.round(value)
          })
        
        Text(`${this.userProfile.age}岁`)
          .fontSize(14)
          .width(50)
          .textAlign(TextAlign.End)
      }
      .width('100%')
      
      // 身高
      Row() {
        Text('身高')
          .fontSize(14)
          .fontColor('#666')
          .width(80)
        
        Slider({
          value: this.userProfile.height,
          min: 100,
          max: 220,
          step: 1
        })
          .layoutWeight(1)
          .onChange((value) => {
            this.userProfile.height = Math.round(value)
          })
        
        Text(`${this.userProfile.height}cm`)
          .fontSize(14)
          .width(60)
          .textAlign(TextAlign.End)
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({ radius: 4, color: '#1f000000', offsetY: 2 })
  }

  @Builder
  BodyGoalSection() {
    Column({ space: 12 }) {
      Text('身体目标')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .width('100%')
      
      // 当前体重
      Row() {
        Text('当前体重')
          .fontSize(14)
          .fontColor('#666')
          .width(80)
        
        Slider({
          value: this.userProfile.weight,
          min: 30,
          max: 150,
          step: 0.1
        })
          .layoutWeight(1)
          .onChange((value) => {
            this.userProfile.weight = Math.round(value * 10) / 10
          })
        
        Text(`${this.userProfile.weight}kg`)
          .fontSize(14)
          .width(60)
          .textAlign(TextAlign.End)
      }
      .width('100%')
      
      // 活动水平
      Row() {
        Text('活动水平')
          .fontSize(14)
          .fontColor('#666')
          .width(80)
        
        Select([
          { value: '久坐少动', icon: $r('app.media.icon') },
          { value: '轻度活动', icon: $r('app.media.icon') },
          { value: '中度活动', icon: $r('app.media.icon') },
          { value: '重度活动', icon: $r('app.media.icon') }
        ])
          .selected(this.getActivityIndex())
          .fontSize(14)
          .layoutWeight(1)
          .onSelect((index) => {
            const levels = [1.2, 1.375, 1.55, 1.725]
            this.userProfile.activityLevel = levels[index]
          })
      }
      .width('100%')
      
      // 目标
      Row() {
        Text('目标')
          .fontSize(14)
          .fontColor('#666')
          .width(80)
        
        Row({ space: 8 }) {
          Button('减脂')
            .fontSize(12)
            .fontColor(this.userProfile.goal === 'lose' ? Color.White : '#666')
            .backgroundColor(this.userProfile.goal === 'lose' ? '#2E7D32' : '#f0f0f0')
            .onClick(() => this.userProfile.goal = 'lose')
          
          Button('维持')
            .fontSize(12)
            .fontColor(this.userProfile.goal === 'maintain' ? Color.White : '#666')
            .backgroundColor(this.userProfile.goal === 'maintain' ? '#1976D2' : '#f0f0f0')
            .onClick(() => this.userProfile.goal = 'maintain')
          
          Button('增肌')
            .fontSize(12)
            .fontColor(this.userProfile.goal === 'gain' ? Color.White : '#666')
            .backgroundColor(this.userProfile.goal === 'gain' ? '#FF9800' : '#f0f0f0')
            .onClick(() => this.userProfile.goal = 'gain')
        }
        .layoutWeight(1)
      }
      .width('100%')
      
      // 每日热量目标
      Row() {
        Text('每日目标')
          .fontSize(14)
          .fontColor('#666')
          .width(80)
        
        Text(`${this.userProfile.getDailyCalorieTarget()} kcal`)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#2E7D32')
          .layoutWeight(1)
      }
      .width('100%')
      .padding({ top: 8 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({ radius: 4, color: '#1f000000', offsetY: 2 })
  }

  @Builder
  NannySection() {
    Column({ space: 12 }) {
      Text('保姆联系方式')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .width('100%')
      
      // 保姆姓名
      Row() {
        Text('称呼')
          .fontSize(14)
          .fontColor('#666')
          .width(80)
        
        TextInput({ text: this.userProfile.nannyName })
          .placeholder('例如：王阿姨')
          .fontSize(14)
          .layoutWeight(1)
          .onChange((value) => {
            this.userProfile.nannyName = value
          })
      }
      .width('100%')
      
      // 微信号
      Row() {
        Text('微信号')
          .fontSize(14)
          .fontColor('#666')
          .width(80)
        
        TextInput({ text: this.userProfile.nannyWechat })
          .placeholder('保姆的微信号或昵称')
          .fontSize(14)
          .layoutWeight(1)
          .onChange((value) => {
            this.userProfile.nannyWechat = value
          })
      }
      .width('100%')
      
      // 测试推送按钮
      Button() {
        Text(this.isTestingPush ? '发送中...' : '发送测试消息')
          .fontSize(14)
          .fontColor(Color.White)
      }
      .width('100%')
      .height(40)
      .backgroundColor('#1976D2')
      .borderRadius(20)
      .enabled(!this.isTestingPush)
      .margin({ top: 8 })
      .onClick(() => this.testPush())
      
      if (this.testPushStatus) {
        Text(this.testPushStatus)
          .fontSize(12)
          .fontColor(this.testPushStatus.includes('成功') ? '#4CAF50' : '#f44336')
          .margin({ top: 4 })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({ radius: 4, color: '#1f000000', offsetY: 2 })
  }

  @Builder
  PushSettingsSection() {
    Column({ space: 12 }) {
      Text('推送设置')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .width('100%')
      
      Row() {
        Text('自动推送')
          .fontSize(14)
          .fontColor('#666')
          .layoutWeight(1)
        
        Toggle({ type: ToggleType.Switch, isOn: this.userProfile.autoPush })
          .onChange((isOn) => {
            this.userProfile.autoPush = isOn
          })
      }
      .width('100%')
      
      Row() {
        Text('推送时间')
          .fontSize(14)
          .fontColor('#666')
          .width(80)
        
        TextInput({ text: this.userProfile.pushTime })
          .placeholder('HH:mm')
          .fontSize(14)
          .layoutWeight(1)
          .onChange((value) => {
            this.userProfile.pushTime = value
          })
        
        Text('（默认16:00）')
          .fontSize(12)
          .fontColor('#999')
          .width(80)
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({ radius: 4, color: '#1f000000', offsetY: 2 })
  }

  @Builder
  DietPreferenceSection() {
    Column({ space: 12 }) {
      Text('饮食偏好')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .width('100%')
      
      // 口味偏好
      Row() {
        Text('口味偏好')
          .fontSize(14)
          .fontColor('#666')
          .width(80)
        
        TextInput({ text: this.userProfile.preferences.join(', ') })
          .placeholder('例如：清淡, 高蛋白, 海鲜')
          .fontSize(14)
          .layoutWeight(1)
          .onChange((value) => {
            this.userProfile.preferences = value.split(',').map(s => s.trim()).filter(s => s)
          })
      }
      .width('100%')
      
      // 忌口
      Row() {
        Text('忌口')
          .fontSize(14)
          .fontColor('#666')
          .width(80)
        
        TextInput({ text: this.userProfile.avoidances.join(', ') })
          .placeholder('例如：辛辣, 油炸')
          .fontSize(14)
          .layoutWeight(1)
          .onChange((value) => {
            this.userProfile.avoidances = value.split(',').map(s => s.trim()).filter(s => s)
          })
      }
      .width('100%')
      
      // 过敏
      Row() {
        Text('过敏')
          .fontSize(14)
          .fontColor('#666')
          .width(80)
        
        TextInput({ text: this.userProfile.allergies.join(', ') })
          .placeholder('例如：花生, 海鲜')
          .fontSize(14)
          .layoutWeight(1)
          .onChange((value) => {
            this.userProfile.allergies = value.split(',').map(s => s.trim()).filter(s => s)
          })
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({ radius: 4, color: '#1f000000', offsetY: 2 })
  }

  @Builder
  DataManagementSection() {
    Column({ space: 12 }) {
      Text('数据管理')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .width('100%')
      
      Button('清除所有数据')
        .width('100%')
        .height(40)
        .fontColor('#f44336')
        .backgroundColor('#ffebee')
        .borderRadius(20)
        .onClick(() => {
          // 可以添加确认对话框
          this.dataStore.clearAll()
          this.userProfile = new UserProfile()
        })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({ radius: 4, color: '#1f000000', offsetY: 2 })
  }

  getActivityIndex(): number {
    const levels = [1.2, 1.375, 1.55, 1.725]
    return levels.indexOf(this.userProfile.activityLevel) || 1
  }
}