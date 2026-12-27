import Foundation
import Darwin

@main struct SSHSessionHarness {
    static func main() {
        let port = Int(ProcessInfo.processInfo.environment["TUDOU_TEST_PORT"] ?? "0") ?? 0
        let key = ProcessInfo.processInfo.environment["TUDOU_TEST_KEY"] ?? ""
        Task { @MainActor in
            let server = Server(name: "test", host: "127.0.0.1", port: port, username: NSUserName(), authMethod: .privateKey, privateKeyPath: key)
            let session = SSHSession(); session.connect(to: server)
            try? await Task.sleep(for: .seconds(2))
            print("HARNESS_STATE=\(session.state.rawValue)")
            print("HARNESS_ERROR=\(session.errorMessage)")
            print("HARNESS_DIAGNOSTIC=\(session.diagnosticOutput.replacingOccurrences(of: "\\n", with: "\\\\n"))")
            let output = await session.run("printf TEST_OUTPUT")
            print("HARNESS_OUTPUT=\(output.replacingOccurrences(of: "\\n", with: "\\\\n"))")
            session.disconnect(); exit(0)
        }
        dispatchMain()
    }
}
