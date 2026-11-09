import Testing

@testable import RemoteMic

#if SAYALL_CHROMECAST_ENABLED && canImport(SayAllChromecast)
import SayAllChromecast

/// 包与宿主的能力位序必须一一对应。
///
/// 这条是从被删掉的 `ChromecastCapabilityContractTests` 里**唯一幸存**的断言：
/// 那个文件整体依赖 `ChromecastRemoteModel`（型号静态声明），随该类型一起删掉了；
/// 但「位序镜像」跟型号无关，仍然有效，而且值得留：
///
/// 位序错一位不会报任何错，只会让宿主把「无触摸面」读成「有触摸面」或把「不宣告 toggle」
/// 读成「宣告 toggle」——症状是界面上凭空多出开关，或者在 HTT 机型上冒出「按一次说话」。
///
/// 想恢复更强的契约（文档 × 包 × 宿主三方一致），得先定清楚现在「声明」从哪来：
/// 能力已经不再是型号静态属性，而是运行时按协商结果算出来的（见 `ChromecastFeature`）。
@Suite("Chromecast capability bit mirror")
struct ChromecastCapabilityMirrorTests {

    @Test func hostMirrorKeepsEveryDeclaredBit() {
        let pairs: [(name: String, package: ChromecastCapabilityFlags, host: ChromecastDeclaredCapabilities)] = [
            ("controlEdges", .controlEdges, .controlEdges),
            ("voiceStream", .voiceStream, .voiceStream),
            ("touchSurface", .touchSurface, .touchSurface),
            ("battery", .battery, .battery),
            ("toggleVoiceGesture", .toggleVoiceGesture, .toggleVoiceGesture),
        ]

        for pair in pairs {
            #expect(pair.package.rawValue == pair.host.rawValue, "位序不一致：\(pair.name)")
        }
    }

    @Test func bitUnionCoversSameBitsOnBothSides() {
        let packageAll: ChromecastCapabilityFlags = [
            .controlEdges, .voiceStream, .touchSurface, .battery, .toggleVoiceGesture,
        ]
        let hostAll: ChromecastDeclaredCapabilities = [
            .controlEdges, .voiceStream, .touchSurface, .battery, .toggleVoiceGesture,
        ]

        #expect(packageAll.rawValue == hostAll.rawValue)
        #expect(packageAll.rawValue == 0x1F, "包这一侧新增了位？同步改宿主镜像与这条断言")
    }
}
#endif
