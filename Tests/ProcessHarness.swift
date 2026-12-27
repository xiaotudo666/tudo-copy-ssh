import Foundation

@main struct ProcessHarness {
    static func main() throws {
        let port = ProcessInfo.processInfo.environment["TUDOU_TEST_PORT"] ?? "0"
        let key = ProcessInfo.processInfo.environment["TUDOU_TEST_KEY"] ?? ""
        let p = Process(); p.executableURL = URL(fileURLWithPath: "/usr/bin/ssh")
        p.arguments = ["-tt", "-o", "BatchMode=yes", "-o", "StrictHostKeyChecking=accept-new", "-o", "ConnectTimeout=3", "-i", key, "-p", port, "\(NSUserName())@127.0.0.1"]
        let stdin = Pipe(); let logURL = URL(fileURLWithPath: "/private/tmp/tudou-process-output.log"); FileManager.default.createFile(atPath: logURL.path, contents: nil); let log = try FileHandle(forWritingTo: logURL); p.standardInput = stdin; p.standardOutput = log; p.standardError = log
        try p.run()
        try stdin.fileHandleForWriting.write(contentsOf: Data("printf '\\nRAW_READY\\n'\\n".utf8))
        Thread.sleep(forTimeInterval: 3)
        p.terminate()
        try? log.close(); let data = try Data(contentsOf: logURL)
        print("RAW=\(String(decoding: data, as: UTF8.self).replacingOccurrences(of: "\\n", with: "\\\\n"))")
    }
}
