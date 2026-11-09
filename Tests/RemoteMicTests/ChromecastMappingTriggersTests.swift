import Foundation
import Testing

@testable import RemoteMic

#if SAYALL_CHROMECAST_ENABLED && canImport(SayAllChromecast)
import SayAllChromecast
/// 画布交给宿主的「触发档位」字符串必须与 `ButtonTrigger` 一一对应。
///
/// `ChromecastMappingCanvas` 只按字符串传 trigger（`"singleClick"` / `"doubleClick"` /
/// `"longPress"`），宿主再用 `ButtonTrigger(rawValue:)` 反解。这条链路编译期没有任何约束：
/// 界面多给一档、或者大小写写错，现象都是「点了没反应」，而且只有真机上才看得见。
/// 2026-11-09 的审查里就差点因为「双击只是画了按钮」误判过一次。
@Suite("Chromecast mapping canvas triggers")
struct ChromecastMappingTriggersTests {

    @Test func canvasTriggersMatchButtonTriggerCases() {
        #expect(
            ChromecastMappingCanvas.triggers == ButtonTrigger.allCases.map(\.rawValue),
            "画布的 trigger 表与 ButtonTrigger 不一致"
        )
    }

    @Test func canvasTriggersAreAllResolvable() {
        for trigger in ChromecastMappingCanvas.triggers {
            #expect(ButtonTrigger(rawValue: trigger) != nil, "宿主解不出这个 trigger：\(trigger)")
        }
    }
}
#endif
