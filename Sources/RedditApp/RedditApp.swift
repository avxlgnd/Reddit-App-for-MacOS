import SwiftUI
import WebKit

// MARK: - Web state

final class WebState: NSObject, ObservableObject, WKUIDelegate {
    let webView: WKWebView

    override init() {
        let config = WKWebViewConfiguration()
        config.mediaTypesRequiringUserActionForPlayback = []
        config.preferences.isElementFullscreenEnabled = true   // Reddit fullscreen button
        config.websiteDataStore = .default()                   // keeps you logged in

        webView = WKWebView(frame: .zero, configuration: config)
        super.init()

        webView.uiDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        webView.customUserAgent =
            "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
        webView.load(URLRequest(url: URL(string: "https://www.reddit.com")!))
    }

    // Open target=_blank links in the same window instead of dropping them.
    func webView(_ webView: WKWebView,
                 createWebViewWith configuration: WKWebViewConfiguration,
                 for navigationAction: WKNavigationAction,
                 windowFeatures: WKWindowFeatures) -> WKWebView? {
        if navigationAction.targetFrame == nil {
            webView.load(navigationAction.request)
        }
        return nil
    }
}

struct WebViewContainer: NSViewRepresentable {
    let webView: WKWebView
    func makeNSView(context: Context) -> WKWebView { webView }
    func updateNSView(_ nsView: WKWebView, context: Context) {}
}

// MARK: - App

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

@main
struct RedditApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var state = WebState()

    var body: some Scene {
        Window("Reddit", id: "main") {
            WebViewContainer(webView: state.webView)
                .frame(minWidth: 900, minHeight: 600)
        }
        .commands {
            CommandMenu("Navigate") {
                Button("Back") { state.webView.goBack() }
                    .keyboardShortcut("[", modifiers: .command)
                Button("Forward") { state.webView.goForward() }
                    .keyboardShortcut("]", modifiers: .command)
                Button("Reload") { state.webView.reload() }
                    .keyboardShortcut("r", modifiers: .command)
                Button("Home") {
                    state.webView.load(URLRequest(url: URL(string: "https://www.reddit.com")!))
                }
                .keyboardShortcut("h", modifiers: [.command, .shift])
            }
        }
    }
}
