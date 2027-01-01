import SwiftUI

struct WatchListView: View {
    @ObservedObject private var store = WatchStore.shared
    @State private var draft = ""

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("添加")) {
                    HStack {
                        TextField("应用名称", text: $draft)
                        Button("加入") {
                            store.add(draft)
                            draft = ""
                        }
                        .disabled(draft.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }

                Section(header: Text("观察清单"),
                        footer: Text("清单只做记录。iOS 上要真限制某个应用，用 设置 → 屏幕使用时间 → App 限额。")) {
                    if store.items.isEmpty {
                        Text("还没有记录").foregroundColor(.secondary)
                    } else {
                        ForEach(store.items) { item in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.name)
                                Text(item.date)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .onDelete { offsets in
                            store.remove(at: offsets)
                        }
                    }
                }
            }
            .navigationTitle("清单")
        }
        .navigationViewStyle(.stack)
    }
}
