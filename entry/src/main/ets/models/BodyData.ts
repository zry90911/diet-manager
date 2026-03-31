// 身体数据模型
export class BodyData {
  id: string
  date: Date
  weight: number        // 体重 kg
  bodyFat: number       // 体脂率 %
  bmi: number
  muscle: number        // 肌肉量 kg（可选）
  water: number         // 水分率 %（可选）
  bone: number          // 骨量 kg（可选）
  basalMetabolism: number  // 基础代谢 kcal

  constructor(weight: number, bodyFat: number, height: number, age: number, gender: 'male' | 'female') {
    this.id = Date.now().toString()
    this.date = new Date()
    this.weight = weight
    this.bodyFat = bodyFat
    this.bmi = this.calculateBMI(weight, height)
    this.basalMetabolism = this.calculateBMR(weight, height, age, gender)
  }

  private calculateBMI(weight: number, height: number): number {
    // height in meters
    return Number((weight / (height * height)).toFixed(1))
  }

  private calculateBMR(weight: number, height: number, age: number, gender: 'male' | 'female'): number {
    // Mifflin-St Jeor formula
    const bmr = gender === 'male'
      ? 10 * weight + 6.25 * height * 100 - 5 * age + 5
      : 10 * weight + 6.25 * height * 100 - 5 * age - 161
    return Math.round(bmr)
  }

  // 获取BMI评价
  getBMIEvaluation(): string {
    if (this.bmi < 18.5) return '偏瘦'
    if (this.bmi < 24) return '正常'
    if (this.bmi < 28) return '超重'
    return '肥胖'
  }

  // 获取体脂评价（简化版，实际应按年龄性别区分）
  getBodyFatEvaluation(gender: 'male' | 'female'): string {
    if (gender === 'male') {
      if (this.bodyFat < 10) return '运动员'
      if (this.bodyFat < 20) return '健康'
      if (this.bodyFat < 25) return '一般'
      return '偏高'
    } else {
      if (this.bodyFat < 18) return '运动员'
      if (this.bodyFat < 28) return '健康'
      if (this.bodyFat < 33) return '一般'
      return '偏高'
    }
  }
}

// 饮食计划模型
export class DietPlan {
  id: string
  date: Date
  targetCalories: number
  meals: Meal[]
  nutrition: Nutrition

  constructor(targetCalories: number) {
    this.id = Date.now().toString()
    this.date = new Date()
    this.targetCalories = targetCalories
    this.meals = []
    this.nutrition = new Nutrition()
  }
}

export class Meal {
  type: 'breakfast' | 'lunch' | 'dinner' | 'snack'
  name: string
  foods: FoodItem[]
  totalCalories: number

  constructor(type: 'breakfast' | 'lunch' | 'dinner' | 'snack') {
    this.type = type
    this.name = ''
    this.foods = []
    this.totalCalories = 0
  }
}

export class FoodItem {
  name: string
  amount: number      // 克
  calories: number    // 每100g热量
  protein: number     // 蛋白质 g/100g
  carbs: number       // 碳水 g/100g
  fat: number         // 脂肪 g/100g

  constructor(name: string, amount: number, calories: number, protein: number, carbs: number, fat: number) {
    this.name = name
    this.amount = amount
    this.calories = calories
    this.protein = protein
    this.carbs = carbs
    this.fat = fat
  }

  getTotalCalories(): number {
    return Math.round(this.calories * this.amount / 100)
  }
}

export class Nutrition {
  calories: number
  protein: number
  carbs: number
  fat: number
  fiber: number

  constructor() {
    this.calories = 0
    this.protein = 0
    this.carbs = 0
    this.fat = 0
    this.fiber = 0
  }
}

// 用户配置
export class UserProfile {
  name: string
  gender: 'male' | 'female'
  age: number
  height: number      // cm
  weight: number      // kg（当前体重）
  activityLevel: number  // 活动系数 1.2-1.9
  goal: 'lose' | 'maintain' | 'gain'
  
  // 保姆联系方式
  nannyWechat: string
  nannyName: string
  
  // 推送设置
  pushTime: string   // HH:mm 格式
  autoPush: boolean
  
  // 饮食偏好
  preferences: string[]
  avoidances: string[]
  allergies: string[]

  constructor() {
    this.name = ''
    this.gender = 'male'
    this.age = 30
    this.height = 170
    this.weight = 70
    this.activityLevel = 1.375
    this.goal = 'maintain'
    this.nannyWechat = ''
    this.nannyName = ''
    this.pushTime = '16:00'
    this.autoPush = true
    this.preferences = []
    this.avoidances = []
    this.allergies = []
  }

  // 计算每日热量目标
  getDailyCalorieTarget(): number {
    const bmr = this.gender === 'male'
      ? 10 * this.weight + 6.25 * this.height - 5 * this.age + 5
      : 10 * this.weight + 6.25 * this.height - 5 * this.age - 161
    
    const tdee = Math.round(bmr * this.activityLevel)
    
    switch(this.goal) {
      case 'lose': return tdee - 500
      case 'gain': return tdee + 300
      default: return tdee
    }
  }

  // 晚餐热量（默认35%）
  getDinnerCalories(): number {
    return Math.round(this.getDailyCalorieTarget() * 0.35)
  }
}