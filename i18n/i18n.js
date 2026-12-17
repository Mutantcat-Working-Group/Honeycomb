.pragma library

// 1. 把两份源码插进来（函数定义）
Qt.include("zh_CN.js")
Qt.include("en_US.js")

// 2. 立刻调用不同名函数，把对象接住
var zh_CN = getZhLang()   // 来自 zh_CN.js
var en_US = getEnLang()   // 来自 en_US.js

// 3. 默认语言
var currentLang = "zh_CN"

// 4. 翻译接口
// 缺 key 时返回 key 本身而不是空串或中文兜底：界面里会直接露出
// "fakeApiResponseBody" 这种字符串，一眼能看出漏翻译。以前调用点写成
// I18n.t("x") || "中文"，但 t() 永远返回非空值，那段兜底是死代码，
// 已全部删除；缺 key 由 ctest 的 I18nCoverageTest 在构建期拦截。
function t(key) {
    return tWithLang(currentLang, key)
}

function tWithLang(language, key) {
    switch (language) {
    case 'zh_CN': return zh_CN[key] || key
    case 'en_US': return en_US[key] || key
    default:      return key
    }
}

// 只接受实现过的语言，其余回落到默认，和 C++ 侧 AppSettings::normalizeLanguage 一致。
function normalizeLanguage(lang) {
    return lang === 'en_US' ? 'en_US' : 'zh_CN'
}

function setLanguage(lang) { currentLang = normalizeLanguage(lang) }
