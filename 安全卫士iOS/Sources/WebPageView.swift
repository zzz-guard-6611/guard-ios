import SwiftUI
import WebKit

struct WebPageView: View {
    @State private var text = "https://www.baidu.com"
    @State private var target: URL? = nil

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                HStack(spacing: 8) {
                    TextField("输入网址", text: $text)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.URL)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                    Button("打开") { load() }
                }
                .padding(12)

                if let url = target {
                    WebView(url: url)
                } else {
                    Spacer()
                    Text("输入网址后点「打开」").foregroundColor(.secondary)
                    Spacer()
                }
            }
            .navigationTitle("网页")
            .navigationBarTitleDisplayMode(.inline)
        }
        .navigationViewStyle(.stack)
    }

    private func load() {
        var s = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.isEmpty { s = "https://www.baidu.com" }
        if !s.lowercased().hasPrefix("http") { s = "https://" + s }
        if let u = URL(string: s) { target = u }
    }
}

struct WebView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        let v = WKWebView()
        v.allowsBackForwardNavigationGestures = true
        v.load(URLRequest(url: url))
        return v
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
