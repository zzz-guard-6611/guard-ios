import SwiftUI

struct CheckView: View {
    @ObservedObject private var net = NetMonitor.shared
    @ObservedObject private var bt = BluetoothProbe.shared
    @StateObject private var lat = LatencyTester()
    @State private var storage = "读取中…"
    @State private var uptime = "-"

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("网络")) {
                    HStack {
                        Text("联网状态")
                        Spacer()
                        Text(net.online ? "在线" : "离线")
                            .foregroundColor(net.online ? .green : .red)
                    }
                    HStack {
                        Text("连接方式")
                        Spacer()
                        Text(net.kind).foregroundColor(.secondary)
                    }
                    HStack {
                        Text("访问延迟")
                        Spacer()
                        if lat.testing {
                            Text("测速中…").foregroundColor(.secondary)
                        } else if lat.failed {
                            Text("连不上").foregroundColor(.red)
                        } else if let ms = lat.ms {
                            Text("\(ms) ms").foregroundColor(.green)
                        } else {
                            Text("未测").foregroundColor(.secondary)
                        }
                    }
                    Button("重新测速") { lat.run() }
                }

                Section(header: Text("设备")) {
                    row("机型", DeviceInfo.model)
                    row("系统", DeviceInfo.system)
                    row("屏幕", DeviceInfo.screen)
                    row("存储", storage)
                    row("电池", DeviceInfo.battery)
                    row("已开机", uptime)
                }

                Section(header: Text("蓝牙")) {
                    HStack {
                        Text("蓝牙状态")
                        Spacer()
                        Text(bt.state).foregroundColor(.secondary)
                    }
                    Button("检查蓝牙") { bt.check() }
                }

                Section(header: Text("iOS 不给普通 App 的权限"),
                        footer: Text("这些是苹果的系统边界，不是这一版没做。真要做，只有越狱或企业级 MDM 才有路子。")) {
                    Text("扫描已安装应用：不支持").foregroundColor(.secondary)
                    Text("别的 App 是否在录音：不支持").foregroundColor(.secondary)
                    Text("强行结束别的 App：不支持").foregroundColor(.secondary)
                    Text("悬浮窗常驻后台：不支持").foregroundColor(.secondary)
                }
            }
            .navigationTitle("体检")
            .onAppear {
                if storage == "读取中…" { storage = DeviceInfo.storage() }
                uptime = DeviceInfo.uptime
                if lat.ms == nil && !lat.testing { lat.run() }
            }
        }
        .navigationViewStyle(.stack)
    }

    private func row(_ k: String, _ v: String) -> some View {
        HStack {
            Text(k)
            Spacer()
            Text(v).foregroundColor(.secondary)
        }
    }
}
