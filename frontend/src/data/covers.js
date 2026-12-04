// 作品封面图：按项目名匹配对应的 logo 徽章（去掉了标题，避免与卡片项目名重复）
import coverSky from '../assets/cover-sky.png'
import coverTlias from '../assets/cover-tlias.png'
import coverQingye from '../assets/cover-qingye.png'

const coverMap = {
  苍穹外卖: coverSky,
  'Tlias 智能学习辅助系统': coverTlias,
  个人网站: coverQingye,
}

// 根据项目名返回封面图地址，未匹配返回空字符串
export function projectCover(name) {
  return coverMap[name] || ''
}
