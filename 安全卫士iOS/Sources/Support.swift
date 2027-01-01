import Foundation
import Network
import UIKit
import CoreBluetooth

// MARK: - 网络状态
final class NetMonitor: ObservableObject {
    static let shared = NetMonitor()
    @Published var online = true
    @Published var kind = "未知"

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "guard.net")

    private init() {
        monitor.pathUpdateHandler = { [weak self] path in
            let on = (path.status == .satisfied)
            var k = "其它"
            if path.usesInterfaceType(.wifi) { k = "Wi-Fi" }
            else if path.usesInterfaceType(.cellular) { k = "蜂窝网络" }
            else if path.usesInterfaceType(.wiredEthernet) { k = "有线" }
            if !on { k = "无连接" }
            DispatchQueue.main.async {
                self?.online = on
                self?.kind = k
            }
        }
        monitor.start(queue: queue)
    }
}

// MARK: - 延迟测速
final class LatencyTester: ObservableObject {
    @Published var ms: Int? = nil
    @Published var testing = false
    @Published var failed = false

    func run() {
        guard !testing else { return }
        testing = true
        ms = nil
        failed = false

        let url = URL(string: "https://www.baidu.com/favicon.ico")!
        var req = URLRequest(url: url)
        req.timeoutInterval = 8
        req.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData

        let t0 = Date()
        URLSession.shared.dataTask(with: req) { [weak self] _, _, err in
            let cost = Int(Date().timeIntervalSince(t0) * 1000)
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.testing = false
                if err != nil { self.failed = true } else { self.ms = cost }
            }
        }.resume()
    }
}

// MARK: - 蓝牙
final class BluetoothProbe: NSObject, ObservableObject, CBCentralManagerDelegate {
    static let shared = BluetoothProbe()
    @Published var state = "未检查"
    private var manager: CBCentralManager?

    func check() {
        if manager == nil {
            manager = CBCentralManager(delegate: self, queue: nil)
        } else {
            centralManagerDidUpdateState(manager!)
        }
    }

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        var s = "未知"
        switch central.state {
        case .poweredOn: s = "已开启"
        case .poweredOff: s = "已关闭"
        case .unauthorized: s = "未授权"
        case .unsupported: s = "不支持"
        default: s = "未知"
        }
        DispatchQueue.main.async { self.state = s }
    }
}

// MARK: - 设备读数
enum DeviceInfo {
    static var model: String {
        let d = UIDevice.current
        return d.model + "（" + d.localizedModel + "）"
    }

    static var system: String {
        let d = UIDevice.current
        return d.systemName + " " + d.systemVersion
    }

    static var screen: String {
        let b = UIScreen.main.bounds
        let scale = UIScreen.main.scale
        return String(format: "%.0f×%.0f @%.0fx", b.width, b.height, scale)
    }

    static var battery: String {
        let d = UIDevice.current
        d.isBatteryMonitoringEnabled = true
        let lv = d.batteryLevel
        if lv < 0 { return "读不到" }
        let pct = Int((lv * 100).rounded())
        var st = "使用中"
        switch d.batteryState {
        case .charging: st = "充电中"
        case .full: st = "已充满"
        case .unplugged: st = "未充电"
        default: st = "未知"
        }
        return "\(pct)% · \(st)"
    }

    static func storage() -> String {
        let url = URL(fileURLWithPath: NSHomeDirectory())
        let keys: Set<URLResourceKey> = [.volumeTotalCapacityKey, .volumeAvailableCapacityForImportantUsageKey]
        guard let v = try? url.resourceValues(forKeys: keys) else { return "读不到" }
        let total = Double(v.volumeTotalCapacity ?? 0) / 1_073_741_824.0
        let free = Double(v.volumeAvailableCapacityForImportantUsage ?? 0) / 1_073_741_824.0
        return String(format: "总 %.1f GB · 可用 %.1f GB", total, free)
    }

    static var uptime: String {
        let s = Int(ProcessInfo.processInfo.systemUptime)
        let d = s / 86400
        let h = (s % 86400) / 3600
        let m = (s % 3600) / 60
        if d > 0 { return "\(d) 天 \(h) 小时" }
        if h > 0 { return "\(h) 小时 \(m) 分钟" }
        return "\(m) 分钟"
    }
}

// MARK: - 本地清单
struct WatchItem: Codable, Identifiable {
    var id = UUID()
    var name: String
    var date: String
}

final class WatchStore: ObservableObject {
    static let shared = WatchStore()
    @Published var items: [WatchItem] = []

    private let key = "guard.watchlist"

    private init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let arr = try? JSONDecoder().decode([WatchItem].self, from: data) {
            items = arr
        }
    }

    func add(_ name: String) {
        let t = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { return }
        let f = DateFormatter()
        f.dateFormat = "MM-dd HH:mm"
        items.insert(WatchItem(name: t, date: "加入于 " + f.string(from: Date())), at: 0)
        persist()
    }

    func remove(at offsets: IndexSet) {
        items.remove(atOffsets: offsets)
        persist()
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
