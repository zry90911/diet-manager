import { BodyData, UserProfile } from '../models/BodyData'

// 食材数据库（简化版）
const FOOD_DATABASE: Food[] = [
  // 优质蛋白
  { name: '清蒸鲈鱼', category: 'protein', calories: 118, protein: 20, carbs: 0, fat: 4, tags: ['高蛋白', '低脂'] },
  { name: '香煎鸡胸肉', category: 'protein', calories: 165, protein: 31, carbs: 0, fat: 3.6, tags: ['高蛋白', '低脂'] },
  { name: '水煮虾', category: 'protein', calories: 85, protein: 18, carbs: 0, fat: 0.5, tags: ['高蛋白', '低脂'] },
  { name: '清蒸鳕鱼', category: 'protein', calories: 82, protein: 18, carbs: 0, fat: 0.7, tags: ['高蛋白', '低脂'] },
  { name: '牛肉片', category: 'protein', calories: 250, protein: 26, carbs: 0, fat: 15, tags: ['高蛋白'] },
  { name: '豆腐', category: 'protein', calories: 76, protein: 8, carbs: 1.9, fat: 4.8, tags: ['植物蛋白', '素食'] },
  { name: '鸡蛋', category: 'protein', calories: 143, protein: 12.6, carbs: 0.7, fat: 9.5, tags: ['高蛋白'] },
  
  // 蔬菜
  { name: '蒜蓉西兰花', category: 'vegetable', calories: 35, protein: 2.8, carbs: 7, fat: 0.4, tags: ['高纤维', '维生素C'] },
  { name: '清炒菠菜', category: 'vegetable', calories: 23, protein: 2.9, carbs: 3.6, fat: 0.4, tags: ['高铁', '维生素K'] },
  { name: '凉拌黄瓜', category: 'vegetable', calories: 16, protein: 0.8, carbs: 3.6, fat: 0.2, tags: ['低卡', '清爽'] },
  { name: '番茄炒蛋', category: 'vegetable', calories: 80, protein: 4, carbs: 6, fat: 5, tags: ['家常'] },
  { name: '白灼菜心', category: 'vegetable', calories: 22, protein: 1.8, carbs: 4, fat: 0.3, tags: ['高纤维'] },
  { name: '凉拌木耳', category: 'vegetable', calories: 27, protein: 0.5, carbs: 6, fat: 0.2, tags: ['高纤维', '低卡'] },
  { name: '蒸南瓜', category: 'vegetable', calories: 26, protein: 1, carbs: 6.5, fat: 0.1, tags: ['低GI'] },
  
  // 主食
  { name: '糙米饭', category: 'staple', calories: 111, protein: 2.6, carbs: 23, fat: 0.9, tags: ['低GI', '高纤维'] },
  { name: '燕麦粥', category: 'staple', calories: 68, protein: 2.4, carbs: 12, fat: 1.4, tags: ['低GI', '高纤维'] },
  { name: '红薯', category: 'staple', calories: 86, protein: 1.6, carbs: 20, fat: 0.1, tags: ['低GI', '高纤维'] },
  { name: '全麦面包', category: 'staple', calories: 247, protein: 13, carbs: 41, fat: 3.4, tags: ['高纤维'] },
  { name: '玉米', category: 'staple', calories: 86, protein: 3.2, carbs: 19, fat: 1.2, tags: ['高纤维'] },
  
  // 汤品
  { name: '番茄蛋花汤', category: 'soup', calories: 30, protein: 2, carbs: 4, fat: 1, tags: ['低卡'] },
  { name: '紫菜蛋花汤', category: 'soup', calories: 25, protein: 3, carbs: 2, fat: 0.5, tags: ['低卡', '补碘'] },
  { name: '冬瓜汤', category: 'soup', calories: 12, protein: 0.4, carbs: 2.6, fat: 0.1, tags: ['低卡', '利尿'] },
  { name: '海带豆腐汤', category: 'soup', calories: 45, protein: 4, carbs: 3, fat: 2, tags: ['低卡'] },
]

interface Food {
  name: string
  category: 'protein' | 'vegetable' | 'staple' | 'soup'
  calories: number
  protein: number
  carbs: number
  fat: number
  tags: string[]
}

export class DietEngine {
  private userProfile: UserProfile
  private latestBodyData: BodyData | null = null

  constructor(userProfile: UserProfile, latestBodyData?: BodyData) {
    this.userProfile = userProfile
    this.latestBodyData = latestBodyData || null
  }

  // 生成今日晚餐菜单
  generateDinnerMenu(): DinnerMenu {
    const targetCalories = this.userProfile.getDinnerCalories()
    const targetProtein = Math.round(targetCalories * 0.3 / 4)  // 30%蛋白质
    const targetCarbs = Math.round(targetCalories * 0.4 / 4)    // 40%碳水
    const targetFat = Math.round(targetCalories * 0.3 / 9)      // 30%脂肪

    // 根据身体数据调整策略
    let strategy = 'balanced'
    if (this.latestBodyData) {
      const bmi = this.latestBodyData.bmi
      const bodyFat = this.latestBodyData.bodyFat
      
      if (bmi >= 24 || bodyFat > (this.userProfile.gender === 'male' ? 20 : 28)) {
        strategy = 'low-fat'  // 减脂模式
      } else if (bmi < 18.5) {
        strategy = 'high-protein'  // 增肌模式
      }
    }

    // 筛选合适的菜品
    const availableFoods = this.filterFoods(FOOD_DATABASE, strategy)
    
    // 组合菜单
    const menu = this.composeMenu(availableFoods, targetCalories, strategy)
    
    return {
      ...menu,
      strategy: strategy,
      targetCalories: targetCalories
    }
  }

  // 根据策略和偏好筛选食材
  private filterFoods(foods: Food[], strategy: string): Food[] {
    return foods.filter(food => {
      // 过滤忌口
      if (this.userProfile.avoidances.some(a => food.name.includes(a))) {
        return false
      }
      
      // 过滤过敏
      if (this.userProfile.allergies.some(a => food.tags.includes(a))) {
        return false
      }

      // 根据策略筛选
      switch(strategy) {
        case 'low-fat':
          return food.fat < 5 || food.tags.includes('低脂')
        case 'high-protein':
          return food.protein > 10 || food.tags.includes('高蛋白')
        default:
          return true
      }
    })
  }

  // 组合菜单
  private composeMenu(foods: Food[], targetCalories: number, strategy: string): MenuResult {
    const proteins = foods.filter(f => f.category === 'protein')
    const vegetables = foods.filter(f => f.category === 'vegetable')
    const staples = foods.filter(f => f.category === 'staple')
    const soups = foods.filter(f => f.category === 'soup')

    // 选择主菜（蛋白质来源）
    const mainDish = this.selectByPreference(proteins)
    
    // 选择配菜（蔬菜）
    const sideDish = this.selectByPreference(vegetables)
    
    // 选择主食
    const staple = this.selectByPreference(staples)
    
    // 选择汤品
    const soup = soups[Math.floor(Math.random() * soups.length)]

    // 计算份量（简化计算）
    const mainAmount = strategy === 'high-protein' ? 200 : 150
    const sideAmount = 200
    const stapleAmount = 100
    const soupAmount = 250

    const totalCalories = Math.round(
      mainDish.calories * mainAmount / 100 +
      sideDish.calories * sideAmount / 100 +
      staple.calories * stapleAmount / 100 +
      soup.calories * soupAmount / 100
    )

    return {
      date: new Date(),
      dishes: [
        { name: mainDish.name, amount: mainAmount, calories: Math.round(mainDish.calories * mainAmount / 100), category: 'main' },
        { name: sideDish.name, amount: sideAmount, calories: Math.round(sideDish.calories * sideAmount / 100), category: 'side' },
        { name: staple.name, amount: stapleAmount, calories: Math.round(staple.calories * stapleAmount / 100), category: 'staple' },
        { name: soup.name, amount: soupAmount, calories: Math.round(soup.calories * soupAmount / 100), category: 'soup' }
      ],
      totalCalories: totalCalories,
      nutrition: {
        protein: Math.round((mainDish.protein * mainAmount + sideDish.protein * sideAmount) / 100),
        carbs: Math.round(staple.carbs * stapleAmount / 100),
        fat: Math.round((mainDish.fat * mainAmount + sideDish.fat * sideAmount) / 100)
      },
      tips: this.generateCookingTips(mainDish, sideDish)
    }
  }

  // 根据偏好选择
  private selectByPreference(foods: Food[]): Food {
    // 优先选择用户偏好的
    const preferred = foods.filter(f => 
      this.userProfile.preferences.some(p => f.tags.includes(p) || f.name.includes(p))
    )
    
    const pool = preferred.length > 0 ? preferred : foods
    return pool[Math.floor(Math.random() * pool.length)]
  }

  // 生成烹饪提示
  private generateCookingTips(mainDish: Food, sideDish: Food): string[] {
    const tips: string[] = []
    
    if (mainDish.name.includes('蒸')) {
      tips.push(`${mainDish.name.split('蒸')[1]}蒸8-10分钟即可，保持鲜嫩`)
    }
    if (mainDish.name.includes('煎')) {
      tips.push('少油煎制，每面2-3分钟')
    }
    if (sideDish.name.includes('清炒') || sideDish.name.includes('蒜蓉')) {
      tips.push('大火快炒，保持蔬菜脆嫩')
    }
    
    tips.push('少油少盐，清淡为主')
    
    return tips
  }

  // 生成微信推送文本
  generateWechatMessage(menu: DinnerMenu, bodyData?: BodyData): string {
    const date = new Date().toLocaleDateString('zh-CN', { month: 'long', day: 'numeric' })
    
    let message = `【今晚菜单 - ${date}】\n\n`
    
    if (bodyData) {
      const weightDiff = bodyData.weight - this.userProfile.weight
      const diffText = weightDiff > 0 ? `+${weightDiff.toFixed(1)}` : weightDiff.toFixed(1)
      const trend = weightDiff <= 0 ? '↓' : '↑'
      
      message += `📊 今日身体数据：\n`
      message += `   体重：${bodyData.weight}kg（较初始 ${diffText}kg）${trend}\n`
      message += `   体脂率：${bodyData.bodyFat}%\n`
      message += `   BMI：${bodyData.bmi}（${bodyData.getBMIEvaluation()}）\n\n`
    }
    
    message += `🍽️ 推荐晚餐（约${menu.totalCalories}kcal）：\n\n`
    
    menu.dishes.forEach(dish => {
      const emoji = dish.category === 'main' ? '🥘' : dish.category === 'side' ? '🥗' : dish.category === 'staple' ? '🍚' : '🥣'
      message += `${emoji} ${dish.name}（${dish.amount}g）\n`
      message += `     └─ 约${dish.calories}kcal\n\n`
    })
    
    message += `📋 营养构成：\n`
    message += `   蛋白质：${menu.nutrition.protein}g | 碳水：${menu.nutrition.carbs}g | 脂肪：${menu.nutrition.fat}g\n\n`
    
    if (menu.tips.length > 0) {
      message += `👨‍🍳 烹饪提示：\n`
      menu.tips.forEach(tip => {
        message += `   • ${tip}\n`
      })
      message += `\n`
    }
    
    message += `—— 来自食养管家 🤖`
    
    return message
  }
}

export interface DinnerMenu {
  date: Date
  dishes: Dish[]
  totalCalories: number
  nutrition: { protein: number, carbs: number, fat: number }
  tips: string[]
  strategy: string
  targetCalories: number
}

interface Dish {
  name: string
  amount: number
  calories: number
  category: 'main' | 'side' | 'staple' | 'soup'
}

interface MenuResult {
  date: Date
  dishes: Dish[]
  totalCalories: number
  nutrition: { protein: number, carbs: number, fat: number }
  tips: string[]
}