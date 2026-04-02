import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var keepAwakeManager: KeepAwakeManager

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(keepAwakeManager.statusText)
                .font(.title2.weight(.semibold))
                .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: 14) {
                Button("开启永不熄屏") {
                    keepAwakeManager.startKeepingAwake()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .frame(maxWidth: .infinity, minHeight: 52)
                .disabled(keepAwakeManager.isEnabled)

                Button("取消永不熄屏") {
                    keepAwakeManager.stopKeepingAwake()
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .frame(maxWidth: .infinity, minHeight: 52)
                .disabled(!keepAwakeManager.isEnabled)
            }

            if let lastError = keepAwakeManager.lastErrorMessage {
                Text(lastError)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
            }
        }
        .padding(24)
        .frame(width: 430)
        .onAppear {
            keepAwakeManager.refreshStatus()
        }
    }
}
