.pragma library

// 1. 把两份源码插进来（函数定义）
Qt.include("zh_CN.js")
Qt.include("en_US.js")

// 2. 立刻调用不同名函数，把对象接住
var zh_CN = getZhLang()   // 来自 zh_CN.js
var en_US = getEnLang()   // 来自 en_US.js

// 3. 默认语言（只服务于「没传语言」的调用，界面上不该依赖它）
var currentLang = "zh_CN"

// 4. 翻译接口
// 缺 key 时返回 key 本身而不是空串或中文兜底：界面里会直接露出
// "fakeApiResponseBody" 这种字符串，一眼能看出漏翻译。以前调用点写成
// I18n.t("x") || "中文"，但 t() 永远返回非空值，那段兜底是死代码，
// 已全部删除；缺 key 由 ctest 的 I18nCoverageTest 在构建期拦截。
//
// 第二个参数不是可选的装饰：QML 只在绑定读到某个属性时才把它记成依赖。
// 调用点写成 I18n.t("x", appSettings.language)，绑定就会订阅语言变化，
// 切换语言时已打开的工具窗口会当场重算文案；少了这个实参，界面会一直停在
// 打开那一刻的语言，只能关掉窗口重开（I18nCoverageTest 会拦下这种写法）。
function t(key, language) {
    return tWithLang(language || currentLang, key)
}

function tWithLang(language, key) {
    switch (normalizeLanguage(language)) {
    case 'en_US': return en_US[key] || key
    default:      return zh_CN[key] || key
    }
}

// 只接受实现过的语言，其余回落到默认，和 C++ 侧 AppSettings::normalizeLanguage 一致。
function normalizeLanguage(lang) {
    return lang === 'en_US' ? 'en_US' : 'zh_CN'
}

// 供不参与绑定的命令式代码使用（状态栏文案、错误提示等），
// 它改的是 currentLang，不会让已经算过的绑定失效。
function setLanguage(lang) { currentLang = normalizeLanguage(lang) }
