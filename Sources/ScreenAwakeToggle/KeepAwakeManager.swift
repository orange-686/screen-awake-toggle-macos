import Darwin
import Foundation

@MainActor
final class KeepAwakeManager: ObservableObject {
    static let shared = KeepAwakeManager()

    @Published private(set) var isEnabled = false
    @Published private(set) var lastErrorMessage: String?

    var statusText: String {
        isEnabled ? "当前状态：已开启常亮" : "当前状态：未开启"
    }

    private let fileManager = FileManager.default
    private let pidFileURL: URL
    private var managedProcess: Process?

    private init() {
        let applicationSupportDirectory = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let stateDirectory = applicationSupportDirectory.appendingPathComponent("屏幕常亮开关", isDirectory: true)
        self.pidFileURL = stateDirectory.appendingPathComponent("caffeinate.pid", isDirectory: false)

        do {
            try fileManager.createDirectory(at: stateDirectory, withIntermediateDirectories: true)
        } catch {
            lastErrorMessage = "无法创建状态目录：\(error.localizedDescription)"
        }

        refreshStatus()
    }

    func refreshStatus() {
        lastErrorMessage = nil

        if let pid = locateManagedProcessPID() {
            updateEnabledState(to: true, pid: pid)
        } else {
            clearManagedState(removePIDFile: true)
        }
    }

    func startKeepingAwake() {
        lastErrorMessage = nil

        // 已有受管 caffeinate 进程时直接复用，避免重复启动多个后台进程。
        if let pid = locateManagedProcessPID() {
            updateEnabledState(to: true, pid: pid)
            return
        }

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/caffeinate")
        process.arguments = ["-d", "-i"]

        do {
            try process.run()
            managedProcess = process
            try writePID(process.processIdentifier)
            updateEnabledState(to: true, pid: process.processIdentifier)

            process.terminationHandler = { [weak self] finishedProcess in
                Task { @MainActor in
                    self?.handleManagedProcessTermination(pid: finishedProcess.processIdentifier)
                }
            }
        } catch {
            clearManagedState(removePIDFile: true)
            lastErrorMessage = "启动 caffeinate 失败：\(error.localizedDescription)"
        }
    }

    func stopKeepingAwake() {
        lastErrorMessage = nil

        guard let pid = locateManagedProcessPID() else {
            clearManagedState(removePIDFile: true)
            return
        }

        if !terminateProcess(pid: pid) {
            lastErrorMessage = "结束 caffeinate 失败，请稍后重试。"
            return
        }

        clearManagedState(removePIDFile: true)
    }

    func cleanupBeforeExit() {
        if locateManagedProcessPID() != nil {
            stopKeepingAwake()
        } else {
            clearManagedState(removePIDFile: true)
        }
    }

    private func updateEnabledState(to enabled: Bool, pid: pid_t?) {
        isEnabled = enabled

        // 只有本次启动的进程对象才能直接保存；重新打开 app 时只保留 PID 状态即可。
        if enabled == false || managedProcess?.processIdentifier != pid {
            managedProcess = nil
        }
    }

    private func clearManagedState(removePIDFile: Bool) {
        managedProcess = nil
        isEnabled = false

        guard removePIDFile else {
            return
        }

        try? fileManager.removeItem(at: pidFileURL)
    }

    private func locateManagedProcessPID() -> pid_t? {
        if let process = managedProcess, process.isRunning, validateManagedProcess(pid: process.processIdentifier) {
            return process.processIdentifier
        }

        guard let storedPID = readStoredPID() else {
            return nil
        }

        guard validateManagedProcess(pid: storedPID) else {
            try? fileManager.removeItem(at: pidFileURL)
            return nil
        }

        return storedPID
    }

    private func validateManagedProcess(pid: pid_t) -> Bool {
        guard processExists(pid: pid) else {
            return false
        }

        guard let commandLine = commandLineForProcess(pid: pid) else {
            return false
        }

        let parts = commandLine.split(whereSeparator: \.isWhitespace).map(String.init)

        guard let executable = parts.first, executable == "/usr/bin/caffeinate" else {
            return false
        }

        let arguments = Set(parts.dropFirst())
        return arguments.contains("-d") && arguments.contains("-i")
    }

    private func processExists(pid: pid_t) -> Bool {
        if kill(pid, 0) == 0 {
            return true
        }

        return errno == EPERM
    }

    private func commandLineForProcess(pid: pid_t) -> String? {
        let process = Process()
        let outputPipe = Pipe()

        process.executableURL = URL(fileURLWithPath: "/bin/ps")
        process.arguments = ["-p", String(pid), "-o", "command="]
        process.standardOutput = outputPipe
        process.standardError = Pipe()

        do {
            try process.run()
            process.waitUntilExit()
        } catch {
            return nil
        }

        guard process.terminationStatus == 0 else {
            return nil
        }

        let outputData = outputPipe.fileHandleForReading.readDataToEndOfFile()
        let output = String(decoding: outputData, as: UTF8.self)
            .trimmingCharacters(in: .whitespacesAndNewlines)

        return output.isEmpty ? nil : output
    }

    private func writePID(_ pid: pid_t) throws {
        let contents = Data(String(pid).utf8)
        try contents.write(to: pidFileURL, options: .atomic)
    }

    private func readStoredPID() -> pid_t? {
        guard let contents = try? String(contentsOf: pidFileURL, encoding: .utf8) else {
            return nil
        }

        let trimmed = contents.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let pid = Int32(trimmed), pid > 0 else {
            return nil
        }

        return pid
    }

    private func terminateProcess(pid: pid_t) -> Bool {
        if kill(pid, SIGTERM) != 0 && errno != ESRCH {
            return false
        }

        let deadline = Date().addingTimeInterval(1.0)
        while Date() < deadline {
            if !processExists(pid: pid) {
                return true
            }

            usleep(100_000)
        }

        if kill(pid, SIGKILL) != 0 && errno != ESRCH {
            return false
        }

        return true
    }

    private func handleManagedProcessTermination(pid: pid_t) {
        guard readStoredPID() == pid else {
            return
        }

        clearManagedState(removePIDFile: true)
    }
}
