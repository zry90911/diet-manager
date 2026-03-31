import { BodyData, UserProfile } from '../models/BodyData'
import { DataStore } from '../services/DataStore'
import { DietEngine, DinnerMenu } from '../services/DietEngine'
import { WechatPushService } from '../services/WechatPush'
import { HealthKitService } from '../services/HealthKitService'

@Entry
@Component
struct Index {
  @State userProfile: UserProfile = new UserProfile()
  @State latestBodyData: BodyData | null = null
  @State todayMenu: DinnerMenu | null = null
  @State isLoading: boolean = false
  @State pushStatus: string = ''
  
  private dataStore = DataStore.getInstance()
  private wechatPush = WechatPushService.getInstance()
  private healthKit = HealthKitService.getInstance()

  aboutToAppear() {
    this.loadData()
  }

  loadData() {
    this.userProfile = this.dataStore.getUserProfile()
    this.latestBodyData = this.dataStore.getLatestBodyData()
    
    // 生成今日菜单
    const engine = new DietEngine(this.userProfile, this.latestBodyData || undefined)
    this.todayMenu = engine.generateDinnerMenu()
  }

  async syncHealthData() {
    this.isLoading = true
    
    // 初始化 Health Kit
    const initialized = await this.healthKit.initialize()
    if (!initialized) {
      this.pushStatus = 'Health Kit 初始化失败'
      this.isLoading = false
      return
    }
    
    // 获取最新体重数据
    const weightData = await this.healthKit.getLatestWeight()
    if (weightData) {
      // 创建 BodyData 对象
      const bodyData = new BodyData(
        weightData.weight,
        weightData.bodyFat,
        this.userProfile.height / 100,  // cm to m
        this.userProfile.age,
        this.userProfile.gender
      )
      
      // 保存数据
      this.dataStore.saveBodyData(bodyData)
      this.latestBodyData = bodyData
      this.userProfile.weight = weightData.weight
      this.dataStore.saveUserProfile(this.userProfile)
      
      // 重新生成菜单
      const engine = new DietEngine(this.userProfile, bodyData)
      this.todayMenu = engine.generateDinnerMenu()
      
      this.pushStatus = '数据同步成功'
    } else {
      this.pushStatus = '未获取到新数据'
    }
    
    this.isLoading = false
  }

  async pushToNanny() {
    if (!this.todayMenu) {
      this.pushStatus = '请先生成菜单'
      return
    }
    
    if (!this.userProfile.nannyWechat) {
      this.pushStatus = '请先在设置中配置保姆微信号'
      return
    }
    
    this.isLoading = true
    this.pushStatus = '正在发送...'
    
    const engine = new DietEngine(this.userProfile, this.latestBodyData || undefined)
    const message = engine.generateWechatMessage(this.todayMenu, this.latestBodyData || undefined)
    
    const success = await this.wechatPush.sendDailyMenu(message, this.userProfile.nannyWechat)
    
    this.pushStatus = success ? '发送成功' : '发送失败'
    this.isLoading = false
  }

  build() {
    Column() {
      // 顶部标题
      Row() {
        Text('食养管家')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2E7D32')
        
        Blank()
        
        Button() {
          Text('设置')
            .fontSize(14)
            .fontColor('#666')
        }
        .backgroundColor('#f5f5f5')
        .onClick(() => {
          // 跳转到设置页
        })
      }
      .width('100%')
      .padding(16)
      
      Scroll() {
        Column({ space: 16 }) {
          // 今日身体数据卡片
          this.BodyDataCard()
          
          // 今日晚餐卡片
          this.TodayMenuCard()
          
          // 操作按钮区
          this.ActionButtons()
          
          // 状态提示
          if (this.pushStatus) {
            Text(this.pushStatus)
              .fontSize(14)
              .fontColor(this.pushStatus.includes('成功') ? '#4CAF50' : '#f44336')
              .margin({ top: 8 })
          }
        }
        .width('100%')
        .padding(16)
      }
      .layoutWeight(1)
      
      // 底部导航
      this.BottomNav()
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f8f9fa')
  }

  @Builder
  BodyDataCard() {
    Column({ space: 12 }) {
      Row() {
        Text('今日身体数据')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
        
        Blank()
        
        Text(this.latestBodyData ? new Date(this.latestBodyData.date).toLocaleDateString('zh-CN') : '未同步')
          .fontSize(12)
          .fontColor('#999')
      }
      .width('100%')
      
      if (this.latestBodyData) {
        Row() {
          // 体重
          Column({ space: 4 }) {
            Text(this.latestBodyData.weight.toFixed(1))
              .fontSize(32)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2E7D32')
            Text('kg')
              .fontSize(12)
              .fontColor('#999')
            Text('体重')
              .fontSize(14)
              .fontColor('#666')
          }
          .layoutWeight(1)
          
          Divider().vertical(true).height(50).color('#e0e0e0')
          
          // 体脂率
          Column({ space: 4 }) {
            Text(this.latestBodyData.bodyFat.toFixed(1) + '%')
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1976D2')
            Text('体脂率')
              .fontSize(14)
              .fontColor('#666')
          }
          .layoutWeight(1)
          
          Divider().vertical(true).height(50).color('#e0e0e0')
          
          // BMI
          Column({ space: 4 }) {
            Text(this.latestBodyData.bmi.toString())
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF9800')
            Text(this.latestBodyData.getBMIEvaluation())
              .fontSize(12)
              .fontColor('#666')
            Text('BMI')
              .fontSize(14)
              .fontColor('#666')
          }
          .layoutWeight(1)
        }
        .width('100%')
        .padding(8)
      } else {
        Column({ space: 8 }) {
          Text('暂无数据')
            .fontSize(16)
            .fontColor('#999')
          Text('点击下方按钮同步华为体脂秤数据')
            .fontSize(12)
            .fontColor('#bbb')
        }
        .padding(24)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({ radius: 4, color: '#1f000000', offsetY: 2 })
  }

  @Builder
  TodayMenuCard() {
    Column({ space: 12 }) {
      Row() {
        Text('今日晚餐推荐')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
        
        Blank()
        
        if (this.todayMenu) {
          Text(`${this.todayMenu.totalCalories} kcal`)
            .fontSize(14)
            .fontColor('#2E7D32')
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .backgroundColor('#E8F5E9')
            .borderRadius(4)
        }
      }
      .width('100%')
      
      if (this.todayMenu) {
        Column({ space: 8 }) {
          ForEach(this.todayMenu.dishes, (dish: { name: string, amount: number, category: string }) => {
            Row() {
              Text(dish.category === 'main' ? '🥘' : dish.category === 'side' ? '🥗' : dish.category === 'staple' ? '🍚' : '🥣')
                .fontSize(20)
                .margin({ right: 8 })
              
              Column({ space: 2 }) {
                Text(dish.name)
                  .fontSize(16)
                  .fontColor('#333')
                Text(`${dish.amount}g`)
                  .fontSize(12)
                  .fontColor('#999')
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
            }
            .width('100%')
            .padding(8)
            .backgroundColor('#f8f9fa')
            .borderRadius(8)
          })
        }
        .width('100%')
        
        // 烹饪提示
        if (this.todayMenu.tips.length > 0) {
          Column({ space: 4 }) {
            Text('💡 烹饪提示')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('#666')
            
            ForEach(this.todayMenu.tips, (tip: string) => {
              Text('• ' + tip)
                .fontSize(12)
                .fontColor('#888')
            })
          }
          .width('100%')
          .padding(8)
          .backgroundColor('#FFF8E1')
          .borderRadius(8)
          .margin({ top: 8 })
        }
      } else {
        Text('点击同步数据生成今日菜单')
          .fontSize(14)
          .fontColor('#999')
          .padding(24)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({ radius: 4, color: '#1f000000', offsetY: 2 })
  }

  @Builder
  ActionButtons() {
    Column({ space: 12 }) {
      // 同步数据按钮
      Button() {
        Row({ space: 8 }) {
          Text(this.isLoading ? '同步中...' : '🔄 同步华为体脂秤数据')
            .fontSize(16)
            .fontColor(Color.White)
        }
      }
      .width('100%')
      .height(48)
      .backgroundColor('#2E7D32')
      .borderRadius(24)
      .enabled(!this.isLoading)
      .onClick(() => this.syncHealthData())
      
      // 推送给保姆按钮
      Button() {
        Row({ space: 8 }) {
          Text('📤 发送菜单给保姆')
            .fontSize(16)
            .fontColor(Color.White)
        }
      }
      .width('100%')
      .height(48)
      .backgroundColor(this.userProfile.nannyWechat ? '#1976D2' : '#ccc')
      .borderRadius(24)
      .enabled(!this.isLoading && !!this.userProfile.nannyWechat && !!this.todayMenu)
      .onClick(() => this.pushToNanny())
      
      if (!this.userProfile.nannyWechat) {
        Text('⚠️ 请先在设置中配置保姆微信号')
          .fontSize(12)
          .fontColor('#f44336')
      }
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 })
  }

  @Builder
  BottomNav() {
    Row() {
      Column({ space: 4 }) {
        Text('🏠')
          .fontSize(24)
        Text('首页')
          .fontSize(12)
          .fontColor('#2E7D32')
      }
      .layoutWeight(1)
      .onClick(() => {
        // 已在首页
      })
      
      Column({ space: 4 }) {
        Text('📊')
          .fontSize(24)
        Text('数据')
          .fontSize(12)
          .fontColor('#999')
      }
      .layoutWeight(1)
      .onClick(() => {
        // 跳转到身体数据页
      })
      
      Column({ space: 4 }) {
        Text('🍽️')
          .fontSize(24)
        Text('饮食')
          .fontSize(12)
          .fontColor('#999')
      }
      .layoutWeight(1)
      .onClick(() => {
        // 跳转到饮食规划页
      })
      
      Column({ space: 4 }) {
        Text('⚙️')
          .fontSize(24)
        Text('设置')
          .fontSize(12)
          .fontColor('#999')
      }
      .layoutWeight(1)
      .onClick(() => {
        // 跳转到设置页
      })
    }
    .width('100%')
    .height(64)
    .backgroundColor(Color.White)
    .shadow({ radius: 8, color: '#1f000000', offsetY: -2 })
  }
}