// 测试用探针：只声明绑定，不含界面。
// 关键点是 I18n.t 的第二个实参——QML 只有读到可观察属性才会把这条绑定
// 登记成依赖，少了它，切换语言后这里不会重算。
import QtQml
import "../i18n/i18n.js" as I18n

QtObject {
    id: probe

    property string label: I18n.t("appTitle", appSettings.language)
    property string navLabel: I18n.t("navEncode", appSettings.language)
}
