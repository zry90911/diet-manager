/**
 * 微信推送服务
 * 
 * 通过调用 KimiClaw 的 HTTP 接口发送微信消息
 * 
 * 使用方式：
 * 1. 用户在微信端绑定 KimiClaw（通过微信 ClawBot 插件）
 * 2. 获取用户的微信推送 Token
 * 3. 调用此服务发送消息给指定联系人
 */
export class WechatPushService {
  private static instance: WechatPushService
  
  // KimiClaw API 端点（实际使用时需要替换为正确的地址）
  private readonly API_ENDPOINT = 'https://api.kimiclaw.ai/v1/message'
  private readonly GATEWAY_TOKEN = 'YOUR_GATEWAY_TOKEN'  // 从 KimiClaw 设置中获取

  static getInstance(): WechatPushService {
    if (!WechatPushService.instance) {
      WechatPushService.instance = new WechatPushService()
    }
    return WechatPushService.instance
  }

  /**
   * 发送微信消息给保姆
   * 
   * @param content 消息内容
   * @param nannyWechat 保姆微信号/昵称
   * @returns 是否发送成功
   */
  async sendToNanny(content: string, nannyWechat: string): Promise<boolean> {
    try {
      // 方案1: 直接调用 KimiClaw HTTP API（推荐）
      /*
      const response = await fetch(this.API_ENDPOINT, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${this.GATEWAY_TOKEN}`
        },
        body: JSON.stringify({
          channel: 'weixin',
          target: nannyWechat,
          message: content
        })
      })
      
      return response.ok
      */

      // 方案2: 通过 HTTP 调用本地 OpenClaw 网关
      const response = await fetch('http://localhost:3000/api/message', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json'
        },
        body: JSON.stringify({
          action: 'send',
          channel: 'weixin',
          target: nannyWechat,
          message: content
        })
      })

      if (response.ok) {
        console.log('微信消息发送成功')
        return true
      } else {
        console.error('微信消息发送失败:', await response.text())
        return false
      }
    } catch (e) {
      console.error('发送微信消息失败:', e)
      return false
    }
  }

  /**
   * 发送今日菜单给保姆
   */
  async sendDailyMenu(menuText: string, nannyWechat: string): Promise<boolean> {
    if (!nannyWechat) {
      console.error('保姆微信号未设置')
      return false
    }

    return await this.sendToNanny(menuText, nannyWechat)
  }

  /**
   * 测试推送功能
   */
  async testPush(nannyWechat: string): Promise<boolean> {
    const testMessage = `【测试消息】\n\n这是来自食养管家的测试消息。\n如果您收到这条消息，说明推送功能已配置成功。\n\n—— 食养管家`
    
    return await this.sendToNanny(testMessage, nannyWechat)
  }

  /**
   * 检查推送服务是否可用
   */
  async checkAvailability(): Promise<boolean> {
    try {
      // 尝试访问本地 OpenClaw 网关
      const response = await fetch('http://localhost:3000/health', {
        method: 'GET',
        timeout: 5000
      } as RequestInit)
      return response.ok
    } catch (e) {
      console.log('OpenClaw 网关未运行')
      return false
    }
  }
}

/**
 * 备用方案：通过本地 OpenClaw CLI 发送消息
 * 
 * 如果 HTTP API 不可用，可以通过执行命令行发送
 */
export async function sendViaCli(message: string, target: string): Promise<boolean> {
  try {
    // 使用 exec 执行 openclaw 命令
    // import { exec } from 'child_process'
    // const cmd = `openclaw message send --channel weixin --target "${target}" --message "${message}"`
    // await exec(cmd)
    
    console.log('CLI 发送（模拟）:', target, message.substring(0, 50) + '...')
    return true
  } catch (e) {
    console.error('CLI 发送失败:', e)
    return false
  }
}