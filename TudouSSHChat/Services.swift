import Foundation
import AppKit
import Combine

enum AppLanguage: String, CaseIterable, Identifiable {
    case chinese = "zh-Hans"
    case english = "en"
    var id: String { rawValue }
    var label: String { self == .chinese ? "中文" : "English" }
}

enum ClipboardService {
    static func copy(_ text: String) { NSPasteboard.general.clearContents(); NSPasteboard.general.setString(text, forType: .string) }
}

enum LocalCredentialStore {
    private static let url = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("tudo-copy-ssh/passwords.json")
    private static func all() -> [String: String] { guard let data = try? Data(contentsOf: url) else { return [:] }; return (try? JSONDecoder().decode([String: String].self, from: data)) ?? [:] }
    static func save(_ value: String, for key: String) { var values = all(); values[key] = value; try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true); try? JSONEncoder().encode(values).write(to: url, options: .atomic) }
    static func load(_ key: String) -> String? { all()[key] }
    static func delete(_ key: String) { var values = all(); values[key] = nil; try? JSONEncoder().encode(values).write(to: url, options: .atomic) }
}

@MainActor final class SSHSession: ObservableObject {
    @Published var state: ConnectionState = .disconnected
    @Published var errorMessage = ""
    @Published private(set) var diagnosticOutput = ""
    @Published private(set) var shellPrompt = ""
    private var process: Process?
    private var input: FileHandle?
    private var output: FileHandle?
    private var readWorkItem: DispatchWorkItem?
    private var continuation: CheckedContinuation<String, Never>?
    private var buffer = ""
    private var outputObserver: ((String) -> Void)?
    private let marker = "__TUDOU_SSH_DONE_9F3A__"
    private let startMarker = "__TUDOU_SSH_START_4C18__"
    private let readyMarker = "__TUDOU_SSH_READY_7B21__"
    private let promptBegin = "__TUDOU_PROMPT_BEGIN__"
    private let promptEnd = "__TUDOU_PROMPT_END__"
    private var readyContinuation: CheckedContinuation<Bool, Never>?
    private var password: String?

    private func markerPrintf(_ value: String) -> String {
        let escaped = value.utf8.map { "\\x" + String(format: "%02X", $0) }.joined()
        return "printf '\\n\(escaped)\\n'"
    }

    func connect(to server: Server, password: String? = nil) {
        disconnect(); state = .connecting; errorMessage = ""; diagnosticOutput = ""; shellPrompt = ""
        self.password = password
        // Key authentication works directly over pipes. Password authentication needs a local PTY.
        let p = Process()
        // MVP: never block on the first-host-key prompt; the app has no terminal for it.
        var args = ["-tt", "-o", "ConnectTimeout=10", "-o", "StrictHostKeyChecking=accept-new", "-p", "\(server.port)"]
        if server.authMethod == .password { args += ["-o", "PreferredAuthentications=password", "-o", "PubkeyAuthentication=no"] }
        else { args += ["-o", "BatchMode=yes"] }
        if server.authMethod == .privateKey && !server.privateKeyPath.isEmpty { args += ["-i", server.privateKeyPath] }
        args.append("\(server.username)@\(server.host)")
        if server.authMethod == .password { p.executableURL = URL(fileURLWithPath: "/usr/bin/script"); p.arguments = ["-q", "/dev/null", "/usr/bin/ssh"] + args }
        else { p.executableURL = URL(fileURLWithPath: "/usr/bin/ssh"); p.arguments = args }
        let stdin = Pipe(); let stdout = Pipe(); p.standardInput = stdin; p.standardOutput = stdout; p.standardError = stdout
        do { try p.run() } catch { state = .error; errorMessage = error.localizedDescription; return }
        process = p; input = stdin.fileHandleForWriting; output = stdout.fileHandleForReading
        if let output {
            var work: DispatchWorkItem!
            work = DispatchWorkItem { [weak self] in
                
                while true {
                    let data = output.availableData
                    guard !data.isEmpty else { break }
                    DispatchQueue.main.async { [weak self] in self?.handleIncoming(data) }
                }
                DispatchQueue.main.async { [weak self] in self?.handleIncoming(Data()) }
            }
            readWorkItem = work
            DispatchQueue.global(qos: .userInitiated).async(execute: work)
        }
        p.terminationHandler = { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.state == .connecting || self.state == .connected else { return }
                self.state = .error
                self.errorMessage = "SSH process ended before a shell was ready. Check host, port, username, and authentication."
            }
        }
        let prompt = "PS1='\(promptBegin)\\u@\\h:\\w\\$ \(promptEnd)'; PROMPT='\(promptBegin)%n@%m:%~%# \(promptEnd)'; stty -echo -echonl; \(markerPrintf(readyMarker))\n"
        try? input?.write(contentsOf: Data(prompt.utf8))
        Task { @MainActor [weak self] in
            let ready = await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
                if self?.state == .connected { continuation.resume(returning: true) } else { self?.readyContinuation = continuation }
            }
            guard let self, !ready, self.state == .connecting else { return }
            self.state = .error; self.errorMessage = "Unable to start the remote shell. Check host, port, username, and authentication."
        }
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(12))
            guard let self, self.state == .connecting else { return }
            self.readyContinuation?.resume(returning: false); self.readyContinuation = nil
            self.state = .error
            self.errorMessage = "Connection timed out while waiting for the remote shell."
            self.process?.terminate()
        }
    }

    private func handleIncoming(_ data: Data) {
        guard !data.isEmpty else { if state == .connected { state = .error; errorMessage = "Connection lost" }; return }
        let text = String(decoding: data, as: UTF8.self)
        diagnosticOutput += text
        if state == .connecting, let password, text.lowercased().contains("password:") { try? input?.write(contentsOf: Data("\(password)\n".utf8)); self.password = nil }
        buffer += text
        consumePrompt()
        if buffer.contains(readyMarker) {
            buffer = buffer.replacingOccurrences(of: readyMarker, with: "")
            readyContinuation?.resume(returning: true); readyContinuation = nil
            state = .connected
        }
        outputObserver?(visibleOutput())
        checkMarker()
    }
    private func consumePrompt() {
        while let begin = buffer.range(of: promptBegin), let end = buffer.range(of: promptEnd, range: begin.upperBound..<buffer.endIndex) {
            shellPrompt = String(buffer[begin.upperBound..<end.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines)
            buffer.removeSubrange(begin.lowerBound..<end.upperBound)
        }
    }
    private func visibleOutput() -> String {
        let text = buffer.contains(startMarker) ? String(buffer[buffer.range(of: startMarker, options: .backwards)!.upperBound...]) : ""
        return text.replacingOccurrences(of: marker, with: "").replacingOccurrences(of: "\r", with: "")
    }
    private func checkMarker() {
        if buffer.contains(marker), let c = continuation {
            let end = buffer.range(of: marker, options: .backwards)!
            let start = buffer.range(of: startMarker, options: .backwards)!
            let result = String(buffer[start.upperBound..<end.lowerBound])
            buffer = String(buffer[end.upperBound...])
            continuation = nil; c.resume(returning: result.replacingOccurrences(of: "\r", with: "").trimmingCharacters(in: .whitespacesAndNewlines))
        }
    }
    func run(_ command: String, onOutput: ((String) -> Void)? = nil) async -> String {
        guard state == .connected, let input else { return "" }
        buffer = ""
        outputObserver = onOutput
        let safeCommand = command.replacingOccurrences(of: "\u{04}", with: "")
        let payload = "\(markerPrintf(startMarker)); \(safeCommand); \(markerPrintf(marker))\n"
        try? input.write(contentsOf: Data(payload.utf8))
        let result = await withCheckedContinuation { continuation = $0; checkMarker() }
        outputObserver = nil
        return result
    }
    func stop() { try? input?.write(contentsOf: Data([4])) }
    func disconnect() { readWorkItem?.cancel(); process?.terminationHandler = nil; process?.terminate(); process = nil; input = nil; output = nil; password = nil; outputObserver = nil; shellPrompt = ""; readyContinuation?.resume(returning: false); readyContinuation = nil; continuation?.resume(returning: ""); continuation = nil; state = .disconnected }
}

@MainActor final class AppState: ObservableObject {
    @Published var servers: [Server] = []
    @Published var selectedServerID: UUID?
    @Published var turns: [UUID: [ConversationTurn]] = [:]
    @Published var sessions: [UUID: SSHSession] = [:]
    @Published var toast = ""
    @Published var language: AppLanguage
    private var sessionObservers: [UUID: AnyCancellable] = [:]
    private let folderURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("tudo-copy-ssh")
    private var fileURL: URL { folderURL.appendingPathComponent("servers.json") }
    private var turnsURL: URL { folderURL.appendingPathComponent("conversation.json") }
    init() {
        language = AppLanguage(rawValue: UserDefaults.standard.string(forKey: "appLanguageV2") ?? "en") ?? .english
        load()
    }
    func setLanguage(_ value: AppLanguage) { language = value; UserDefaults.standard.set(value.rawValue, forKey: "appLanguageV2") }
    func t(_ chinese: String, _ english: String) -> String { language == .chinese ? chinese : english }
    var selectedServer: Server? { servers.first { $0.id == selectedServerID } }
    func load() { if let data = try? Data(contentsOf: fileURL), let saved = try? JSONDecoder().decode([Server].self, from: data) { servers = saved }; if let data = try? Data(contentsOf: turnsURL), let saved = try? JSONDecoder().decode([UUID: [ConversationTurn]].self, from: data) { turns = saved }; selectedServerID = servers.first?.id }
    func save() { try? FileManager.default.createDirectory(at: folderURL, withIntermediateDirectories: true); try? JSONEncoder().encode(servers).write(to: fileURL); try? JSONEncoder().encode(turns).write(to: turnsURL) }
    func attach(_ session: SSHSession, to serverID: UUID) {
        sessions[serverID] = session
        sessionObservers[serverID]?.cancel()
        sessionObservers[serverID] = session.objectWillChange.sink { [weak self] _ in
            self?.objectWillChange.send()
        }
    }
    func add(_ server: Server) { servers.append(server); selectedServerID = server.id; save() }
    func update(_ server: Server) { if let i = servers.firstIndex(where: { $0.id == server.id }) { servers[i] = server; save() } }
    func remove(_ server: Server) { sessions[server.id]?.disconnect(); sessionObservers[server.id]?.cancel(); sessionObservers[server.id] = nil; sessions[server.id] = nil; servers.removeAll { $0.id == server.id }; turns[server.id] = nil; selectedServerID = servers.first?.id; save() }
    func copyBoth(_ turn: ConversationTurn) { ClipboardService.copy("$ \(turn.command)\n\n\(turn.output)") }
    func copyConversation() { guard let id = selectedServerID else { return }; ClipboardService.copy((turns[id] ?? []).map { "> \($0.command)\n\n\($0.output)" }.joined(separator: "\n\n")) }
    func showToast(_ text: String) { toast = text; Task { try? await Task.sleep(for: .seconds(1.4)); if self.toast == text { self.toast = "" } } }
}
