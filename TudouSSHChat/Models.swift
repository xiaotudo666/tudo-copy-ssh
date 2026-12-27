import Foundation

enum AuthMethod: String, Codable, CaseIterable { case privateKey = "SSH Private Key", password = "Password" }
enum ConnectionState: String { case disconnected, connecting, connected, error }
enum TurnStatus: String, Codable { case running, success, failed, cancelled }

struct Server: Identifiable, Codable, Equatable {
    var id = UUID()
    var name = "New Server"
    var host = ""
    var port = 22
    var username = ""
    var authMethod: AuthMethod = .privateKey
    var privateKeyPath = ""
}

struct ConversationTurn: Identifiable, Codable, Equatable {
    var id = UUID()
    let command: String
    var output = ""
    var status: TurnStatus = .running
    var date = Date()
}
