import { BodyData, UserProfile } from '../models/BodyData'
import { DataStore } from '../services/DataStore'
import { HealthKitService } from '../services/HealthKitService'

@Entry
@Component
struct BodyDataPage {
  @State bodyDataHistory: BodyData[] = []
  @State weightTrend: { date: string, weight: number }[] = []
  @State userProfile: UserProfile = new UserProfile()
  @State isLoading: boolean = false
  
  private dataStore = DataStore.getInstance()
  private healthKit = HealthKitService.getInstance()

  aboutToAppear() {
    this.loadData()
  }

  loadData() {
    this.userProfile = this.dataStore.getUserProfile()
    this.bodyDataHistory = this.dataStore.getBodyDataHistory()
    this.weightTrend = this.dataStore.getWeightTrend()
  }

  async syncHistoryData() {
    this.isLoading = true
    
    const history = await this.healthKit.getWeightHistory(30)
    
    // 转换为 BodyData 并保存
    history.forEach(data => {
      const bodyData = new BodyData(
        data.weight,
        data.bodyFat,
        this.userProfile.height / 100,
        this.userProfile.age,
        this.userProfile.gender
      )
      // 设置正确的日期
      bodyData.date = data.date
      this.dataStore.saveBodyData(bodyData)
    })
    
    this.loadData()
    this.isLoading = false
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
        
        Text('身体数据')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        
        Blank().width(60)
      }
      .width('100%')
      .padding(16)
      
      Scroll() {
        Column({ space: 16 }) {
          // 关键指标卡片
          this.KeyMetricsCard()
          
          // 体重趋势简图
          this.WeightTrendCard()
          
          // 历史记录
          this.HistoryCard()
          
          // 同步按钮
          Button() {
            Text(this.isLoading ? '同步中...' : '🔄 同步最近30天数据')
              .fontSize(16)
              .fontColor(Color.White)
          }
          .width('100%')
          .height(48)
          .backgroundColor('#2E7D32')
          .borderRadius(24)
          .enabled(!this.isLoading)
          .margin({ top: 8 })
          .onClick(() => this.syncHistoryData())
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
  KeyMetricsCard() {
    Column({ space: 12 }) {
      Text('关键指标')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .width('100%')
      
      Row() {
        // 当前体重
        Column({ space: 4 }) {
          Text(this.bodyDataHistory[0]?.weight.toFixed(1) || '--')
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2E7D32')
          Text('当前体重(kg)')
            .fontSize(12)
            .fontColor('#666')
        }
        .layoutWeight(1)
        
        // 7天变化
        Column({ space: 4 }) {
          Text(this.calculateWeekChange())
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.getChangeColor())
          Text('7天变化(kg)')
            .fontSize(12)
            .fontColor('#666')
        }
        .layoutWeight(1)
        
        // 目标差距
        Column({ space: 4 }) {
          Text(this.calculateGoalDiff())
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1976D2')
          Text('距目标(kg)')
            .fontSize(12)
            .fontColor('#666')
        }
        .layoutWeight(1)
      }
      .width('100%')
      .padding(8)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({ radius: 4, color: '#1f000000', offsetY: 2 })
  }

  @Builder
  WeightTrendCard() {
    Column({ space: 12 }) {
      Text('体重趋势（最近7天）')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .width('100%')
      
      // 简化的趋势显示（用文本和进度条模拟图表）
      Column({ space: 8 }) {
        ForEach(this.weightTrend, (item: { date: string, weight: number }, index: number) => {
          Row() {
            Text(item.date)
              .fontSize(12)
              .fontColor('#666')
              .width(50)
            
            // 进度条
            Row() {
              Row()
                .width(`${this.calculateProgress(item.weight)}%`)
                .height(8)
                .backgroundColor(index === this.weightTrend.length - 1 ? '#2E7D32' : '#81C784')
                .borderRadius(4)
            }
            .width(120)
            .height(8)
            .backgroundColor('#e0e0e0')
            .borderRadius(4)
            
            Text(item.weight.toFixed(1))
              .fontSize(12)
              .fontColor('#333')
              .width(40)
              .textAlign(TextAlign.End)
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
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
  HistoryCard() {
    Column({ space: 12 }) {
      Text('历史记录')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .width('100%')
      
      if (this.bodyDataHistory.length === 0) {
        Text('暂无历史数据')
          .fontSize(14)
          .fontColor('#999')
          .padding(24)
      } else {
        Column({ space: 8 }) {
          ForEach(this.bodyDataHistory.slice(0, 10), (data: BodyData) => {
            Row() {
              Column({ space: 2 }) {
                Text(new Date(data.date).toLocaleDateString('zh-CN'))
                  .fontSize(14)
                  .fontColor('#333')
                Text(data.getBMIEvaluation())
                  .fontSize(12)
                  .fontColor('#999')
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              
              Column({ space: 2 }) {
                Text(`${data.weight.toFixed(1)} kg`)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#2E7D32')
                Text(`体脂 ${data.bodyFat.toFixed(1)}%`)
                  .fontSize(12)
                  .fontColor('#666')
              }
              .alignItems(HorizontalAlign.End)
            }
            .width('100%')
            .padding(12)
            .backgroundColor('#f8f9fa')
            .borderRadius(8)
          })
        }
        .width('100%')
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({ radius: 4, color: '#1f000000', offsetY: 2 })
  }

  // 计算7天变化
  calculateWeekChange(): string {
    if (this.bodyDataHistory.length < 2) return '--'
    
    const latest = this.bodyDataHistory[0].weight
    const weekAgo = this.bodyDataHistory[Math.min(6, this.bodyDataHistory.length - 1)].weight
    const diff = latest - weekAgo
    
    return (diff >= 0 ? '+' : '') + diff.toFixed(1)
  }

  // 获取变化颜色
  getChangeColor(): string {
    const change = parseFloat(this.calculateWeekChange())
    if (isNaN(change)) return '#333'
    if (change < 0) return '#4CAF50'  // 减重=绿色
    if (change > 0) return '#f44336'  // 增重=红色
    return '#333'
  }

  // 计算距目标差距
  calculateGoalDiff(): string {
    // 这里简化处理，假设目标是 BMI 22
    const targetWeight = 22 * (this.userProfile.height / 100) ** 2
    const current = this.bodyDataHistory[0]?.weight || targetWeight
    const diff = current - targetWeight
    
    return (diff >= 0 ? '+' : '') + diff.toFixed(1)
  }

  // 计算进度条百分比
  calculateProgress(weight: number): number {
    const min = Math.min(...this.weightTrend.map(w => w.weight)) - 1
    const max = Math.max(...this.weightTrend.map(w => w.weight)) + 1
    return ((weight - min) / (max - min)) * 100
  }
}