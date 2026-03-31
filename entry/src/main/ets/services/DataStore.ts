import { BodyData, UserProfile } from '../models/BodyData'

// 本地数据存储服务
export class DataStore {
  private static instance: DataStore
  private readonly BODY_DATA_KEY = 'body_data_history'
  private readonly USER_PROFILE_KEY = 'user_profile'
  private readonly LATEST_BODY_DATA_KEY = 'latest_body_data'

  static getInstance(): DataStore {
    if (!DataStore.instance) {
      DataStore.instance = new DataStore()
    }
    return DataStore.instance
  }

  // 保存身体数据
  saveBodyData(bodyData: BodyData): void {
    try {
      const history = this.getBodyDataHistory()
      history.unshift(bodyData)
      
      // 只保留最近 90 天的数据
      const ninetyDaysAgo = new Date()
      ninetyDaysAgo.setDate(ninetyDaysAgo.getDate() - 90)
      const filtered = history.filter(d => new Date(d.date) > ninetyDaysAgo)
      
      // 使用首选项存储（简化版，实际应用可能需要更复杂的存储方案）
      // 注意：这里使用 AppStorage 作为鸿蒙的本地存储
      AppStorage.setOrCreate(this.BODY_DATA_KEY, JSON.stringify(filtered))
      AppStorage.setOrCreate(this.LATEST_BODY_DATA_KEY, JSON.stringify(bodyData))
    } catch (e) {
      console.error('保存身体数据失败:', e)
    }
  }

  // 获取身体数据历史
  getBodyDataHistory(): BodyData[] {
    try {
      const data = AppStorage.get(this.BODY_DATA_KEY) as string
      if (data) {
        return JSON.parse(data)
      }
    } catch (e) {
      console.error('读取身体数据失败:', e)
    }
    return []
  }

  // 获取最新身体数据
  getLatestBodyData(): BodyData | null {
    try {
      const data = AppStorage.get(this.LATEST_BODY_DATA_KEY) as string
      if (data) {
        const parsed = JSON.parse(data)
        return Object.assign(new BodyData(0, 0, 0, 0, 'male'), parsed)
      }
    } catch (e) {
      console.error('读取最新身体数据失败:', e)
    }
    return null
  }

  // 保存用户配置
  saveUserProfile(profile: UserProfile): void {
    try {
      AppStorage.setOrCreate(this.USER_PROFILE_KEY, JSON.stringify(profile))
    } catch (e) {
      console.error('保存用户配置失败:', e)
    }
  }

  // 获取用户配置
  getUserProfile(): UserProfile {
    try {
      const data = AppStorage.get(this.USER_PROFILE_KEY) as string
      if (data) {
        const parsed = JSON.parse(data)
        return Object.assign(new UserProfile(), parsed)
      }
    } catch (e) {
      console.error('读取用户配置失败:', e)
    }
    return new UserProfile()
  }

  // 获取体重趋势（最近7天）
  getWeightTrend(): { date: string, weight: number }[] {
    const history = this.getBodyDataHistory()
    const last7Days = history.slice(0, 7).reverse()
    
    return last7Days.map(d => ({
      date: new Date(d.date).toLocaleDateString('zh-CN', { month: 'short', day: 'numeric' }),
      weight: d.weight
    }))
  }

  // 清空所有数据（调试用）
  clearAll(): void {
    AppStorage.setOrCreate(this.BODY_DATA_KEY, '[]')
    AppStorage.setOrCreate(this.LATEST_BODY_DATA_KEY, '')
    AppStorage.setOrCreate(this.USER_PROFILE_KEY, JSON.stringify(new UserProfile()))
  }
}