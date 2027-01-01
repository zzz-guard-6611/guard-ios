import SwiftUI
import UIKit

private let GROUP_NO = "1139961145"
private let QUESTION = "我这个杀毒是用哪 AI"
private let ANSWER = "豆包"

struct AboutView: View {
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("交流群")) {
                    HStack {
                        Text("QQ 群号")
                        Spacer()
                        Text(GROUP_NO).font(.system(size: 20, weight: .bold, design: .rounded))
                    }
                    Button {
                        UIPasteboard.general.string = GROUP_NO
                    } label: {
                        Label("复制群号", systemImage: "doc.on.doc")
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("进群要回答问题，别答错").font(.subheadline).bold()
                        Text("问题：" + QUESTION).font(.footnote)
                        Text("答案：" + ANSWER).font(.headline).foregroundColor(.green)
                        Text("答别的会被当成机器人，不放行。").font(.caption).foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                    Text("欢迎各大方进群讨论").font(.subheadline).bold()
                }

                Section(header: Text("版本")) {
                    HStack {
                        Text("安全卫士 iOS")
                        Spacer()
                        Text("6.1 (87)").foregroundColor(.secondary)
                    }
                    HStack {
                        Text("形态")
                        Spacer()
                        Text("原生 SwiftUI").foregroundColor(.secondary)
                    }
                }

                Section(header: Text("这一版能做什么")) {
                    Text("联网状态与连接方式")
                    Text("联网延迟实测")
                    Text("机型 / 系统 / 屏幕 / 存储 / 电池 / 开机时长")
                    Text("蓝牙开关状态")
                    Text("内置网页浏览")
                    Text("本地观察清单")
                }

                Section(header: Text("做不到的（苹果限制）"),
                        footer: Text("想在 iPhone 上拿到安卓那套能力（扫应用、读聊天、听录音、悬浮球、强停），只有越狱或企业 MDM 两种极端路子，普通 App 一律不行。")) {
                    Text("扫描已安装应用").foregroundColor(.secondary)
                    Text("读别的 App 聊天内容").foregroundColor(.secondary)
                    Text("麦克风占用提醒").foregroundColor(.secondary)
                    Text("悬浮窗 / 后台常驻").foregroundColor(.secondary)
                    Text("防卸载、强停别的应用").foregroundColor(.secondary)
                }

                Section(header: Text("安装方式")) {
                    Text("工程用 GitHub Actions 或 Mac 上的 Xcode 打包成未签名 IPA，"
                         + "再在 Windows 上用 Sideloadly 填自己的 Apple ID 签名安装，7 天一续。")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("关于")
        }
        .navigationViewStyle(.stack)
    }
}
