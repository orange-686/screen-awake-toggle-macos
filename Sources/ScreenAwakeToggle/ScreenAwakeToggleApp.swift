import AppKit
import SwiftUI

@main
struct ScreenAwakeToggleApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var keepAwakeManager = KeepAwakeManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(keepAwakeManager)
        }
        .defaultSize(width: 430, height: 220)
        .windowResizability(.contentSize)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidBecomeActive(_ notification: Notification) {
        KeepAwakeManager.shared.refreshStatus()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    func applicationWillTerminate(_ notification: Notification) {
        // 关闭应用时主动终止我们自己拉起的 caffeinate，避免后台残留。
        KeepAwakeManager.shared.cleanupBeforeExit()
    }
}
