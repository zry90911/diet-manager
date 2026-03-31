import { DietPlan, Meal, FoodItem, UserProfile } from '../models/BodyData'
import { DataStore } from '../services/DataStore'
import { DietEngine, DinnerMenu } from '../services/DietEngine'

@Entry
@Component
struct DietPlanPage {
  @State userProfile: UserProfile = new UserProfile()
  @State currentMenu: DinnerMenu | null = null
  @State selectedDate: Date = new Date()
  @State isGenerating: boolean = false
  
  private dataStore = DataStore.getInstance()

  aboutToAppear() {
    this.userProfile = this.dataStore.getUserProfile()
    this.generateMenu()
  }

  generateMenu() {
    this.isGenerating = true
    const latestBodyData = this.dataStore.getLatestBodyData()
    const engine = new DietEngine(this.userProfile, latestBodyData || undefined)
    this.currentMenu = engine.generateDinnerMenu()
    this.isGenerating = false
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
        
        Text('饮食规划')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        
        Button() {
          Text('↻ 刷新')
            .fontSize(14)
            .fontColor('#2E7D32')
        }
        .backgroundColor(Color.Transparent)
        .onClick(() => this.generateMenu())
      }
      .width('100%')
      .padding(16)
      
      Scroll() {
        Column({ space: 16 }) {
          // 今日热量概览
          this.CalorieOverviewCard()
          
          // 今日菜单详情
          if (this.currentMenu) {
            this.MenuDetailCard()
          }
          
          // 营养素分析
          if (this.currentMenu) {
            this.NutritionAnalysisCard()
          }
          
          // 本周饮食建议
          this.WeeklyAdviceCard()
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
  CalorieOverviewCard() {
    Column({ space: 12 }) {
      Text('今日热量规划')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .width('100%')
      
      Row() {
        // 早餐
        Column({ space: 4 }) {
          Text('早餐')
            .fontSize(12)
            .fontColor('#666')
          Text(`${Math.round(this.userProfile.getDailyCalorieTarget() * 0.25)}`)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF9800')
          Text('kcal')
            .fontSize(10)
            .fontColor('#999')
        }
        .layoutWeight(1)
        
        Divider().vertical(true).height(40).color('#e0e0e0')
        
        // 午餐
        Column({ space: 4 }) {
          Text('午餐')
            .fontSize(12)
            .fontColor('#666')
          Text(`${Math.round(this.userProfile.getDailyCalorieTarget() * 0.4)}`)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#4CAF50')
          Text('kcal')
            .fontSize(10)
            .fontColor('#999')
        }
        .layoutWeight(1)
        
        Divider().vertical(true).height(40).color('#e0e0e0')
        
        // 晚餐
        Column({ space: 4 }) {
          Text('晚餐')
            .fontSize(12)
            .fontColor('#666')
          Text(`${this.userProfile.getDinnerCalories()}`)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1976D2')
          Text('kcal')
            .fontSize(10)
            .fontColor('#999')
        }
        .layoutWeight(1)
      }
      .width('100%')
      .padding(8)
      
      // 总热量
      Row() {
        Text('每日总目标')
          .fontSize(14)
          .fontColor('#666')
          .layoutWeight(1)
        
        Text(`${this.userProfile.getDailyCalorieTarget()} kcal`)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2E7D32')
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
  MenuDetailCard() {
    Column({ space: 12 }) {
      Row() {
        Text('今日晚餐菜单')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
        
        Blank()
        
        if (this.currentMenu) {
          Text(this.currentMenu.strategy === 'low-fat' ? '减脂模式' : 
               this.currentMenu.strategy === 'high-protein' ? '增肌模式' : '均衡模式')
            .fontSize(12)
            .fontColor('#2E7D32')
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .backgroundColor('#E8F5E9')
            .borderRadius(4)
        }
      }
      .width('100%')
      
      if (this.currentMenu) {
        Column({ space: 12 }) {
          ForEach(this.currentMenu.dishes, (dish: { name: string, amount: number, calories: number, category: string }) => {
            Row() {
              // 菜品类型图标
              Column() {
                Text(dish.category === 'main' ? '🥘' : 
                     dish.category === 'side' ? '🥗' : 
                     dish.category === 'staple' ? '🍚' : '🥣')
                  .fontSize(32)
              }
              .width(50)
              
              // 菜品信息
              Column({ space: 4 }) {
                Text(dish.name)
                  .fontSize(18)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#333')
                
                Row({ space: 8 }) {
                  Text(`${dish.amount}g`)
                    .fontSize(14)
                    .fontColor('#666')
                  
                  Text(`${dish.calories} kcal`)
                    .fontSize(14)
                    .fontColor('#2E7D32')
                }
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
            }
            .width('100%')
            .padding(12)
            .backgroundColor('#f8f9fa')
            .borderRadius(8)
          })
        }
        .width('100%')
        
        // 总热量
        Row() {
          Text('晚餐总热量')
            .fontSize(16)
            .fontColor('#666')
            .layoutWeight(1)
          
          Text(`${this.currentMenu.totalCalories} kcal`)
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2E7D32')
        }
        .width('100%')
        .padding({ top: 12 })
        .border({ width: { top: 1 }, color: '#e0e0e0' })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({ radius: 4, color: '#1f000000', offsetY: 2 })
  }

  @Builder
  NutritionAnalysisCard() {
    Column({ space: 12 }) {
      Text('营养素分析')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .width('100%')
      
      if (this.currentMenu) {
        // 蛋白质
        Column({ space: 4 }) {
          Row() {
            Text('🥩 蛋白质')
              .fontSize(14)
              .fontColor('#333')
              .width(80)
            
            Progress({
              value: this.currentMenu.nutrition.protein,
              total: 40,
              type: ProgressType.Linear
            })
              .width(120)
              .color('#FF9800')
            
            Text(`${this.currentMenu.nutrition.protein}g`)
              .fontSize(14)
              .fontColor('#666')
              .width(50)
              .textAlign(TextAlign.End)
          }
          .width('100%')
          
          Text('建议晚餐摄入 25-40g 蛋白质')
            .fontSize(12)
            .fontColor('#999')
        }
        .width('100%')
        
        // 碳水化合物
        Column({ space: 4 }) {
          Row() {
            Text('🌾 碳水化合物')
              .fontSize(14)
              .fontColor('#333')
              .width(80)
            
            Progress({
              value: this.currentMenu.nutrition.carbs,
              total: 60,
              type: ProgressType.Linear
            })
              .width(120)
              .color('#4CAF50')
            
            Text(`${this.currentMenu.nutrition.carbs}g`)
              .fontSize(14)
              .fontColor('#666')
              .width(50)
              .textAlign(TextAlign.End)
          }
          .width('100%')
          
          Text('建议晚餐摄入 40-60g 碳水')
            .fontSize(12)
            .fontColor('#999')
        }
        .width('100%')
        
        // 脂肪
        Column({ space: 4 }) {
          Row() {
            Text('🫒 脂肪')
              .fontSize(14)
              .fontColor('#333')
              .width(80)
            
            Progress({
              value: this.currentMenu.nutrition.fat,
              total: 20,
              type: ProgressType.Linear
            })
              .width(120)
              .color('#2196F3')
            
            Text(`${this.currentMenu.nutrition.fat}g`)
              .fontSize(14)
              .fontColor('#666')
              .width(50)
              .textAlign(TextAlign.End)
          }
          .width('100%')
          
          Text('建议晚餐摄入 10-20g 脂肪')
            .fontSize(12)
            .fontColor('#999')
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

  @Builder
  WeeklyAdviceCard() {
    Column({ space: 12 }) {
      Text('本周饮食建议')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .width('100%')
      
      Column({ space: 8 }) {
        this.AdviceItem('🥗', '多吃蔬菜', '每餐保证2种以上蔬菜，提供膳食纤维和维生素')
        this.AdviceItem('🐟', '优质蛋白', '优先选择鱼、虾、鸡胸肉等低脂高蛋白食材')
        this.AdviceItem('🍚', '主食控制', '晚餐主食控制在100g以内，优选粗粮')
        this.AdviceItem('💧', '充足水分', '每天饮水1500-2000ml，促进代谢')
        this.AdviceItem('🕐', '进餐时间', '晚餐在18:00-19:00完成，睡前3小时不进食')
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
  AdviceItem(emoji: string, title: string, desc: string) {
    Row({ space: 12 }) {
      Text(emoji)
        .fontSize(24)
      
      Column({ space: 2 }) {
        Text(title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333')
        
        Text(desc)
          .fontSize(12)
          .fontColor('#666')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(8)
    .backgroundColor('#f8f9fa')
    .borderRadius(8)
  }
}